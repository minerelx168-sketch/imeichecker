#!/usr/bin/env bash
#
# Guard-against-empty hook wrapper.
#
# For context-injecting hooks (UserPromptSubmit, SessionStart), whatever this
# script prints to stdout is added to the conversation as a text block. If that
# text is empty, the Anthropic API rejects the whole request with:
#   API Error: 400 messages: text content blocks must be non-empty
#
# This wrapper runs your context logic in build_context() and only emits output
# when it is non-empty (whitespace-only counts as empty). Otherwise it exits 0
# silently, so an empty block can never reach the API.
#
# Registered in .claude/settings.json for UserPromptSubmit and SessionStart.

set -euo pipefail

# Hook input (session_id, hook_event_name, cwd, ...) arrives as JSON on stdin.
# Parse it here if your logic needs it; safe to ignore.
input="$(cat 2>/dev/null || true)"
: "${input:=}"

# --- put your context logic here -----------------------------------------
# Print anything you want injected into the conversation. Returning nothing
# (or only whitespace) is fine — the guard below drops it safely.
build_context() {
  : # default: produce no context
}
# -------------------------------------------------------------------------

context="$(build_context 2>/dev/null || true)"

# Whitespace-only is treated as empty.
if [ -z "${context//[[:space:]]/}" ]; then
  exit 0
fi

printf '%s\n' "$context"
exit 0
