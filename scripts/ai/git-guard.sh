#!/usr/bin/env bash
# Claude Code PreToolUse hook: block destructive git commands. Reads the hook JSON on stdin.
# Exit 2 = block (stderr goes back to the agent). Override: the human runs the command themselves.
set -euo pipefail
input="$(cat)"
if command -v jq >/dev/null 2>&1; then cmd="$(printf '%s' "$input" | jq -r '.tool_input.command // empty')"; else cmd="$input"; fi
[ -n "$cmd" ] || exit 0
deny='git[[:space:]]+(push[^|;&]*(--force|-f([[:space:]]|$)|--mirror|--delete)|reset[[:space:]]+--hard|clean[[:space:]]+-[a-zA-Z]*f|branch[[:space:]]+-D|checkout[[:space:]]+--[[:space:]]+\.|restore[[:space:]]+\.|stash[[:space:]]+(drop|clear)|filter-branch|update-ref[[:space:]]+-d|reflog[[:space:]]+expire)'
if grep -Eq "$deny" <<< "$cmd"; then
  echo "git-guard: blocked destructive git command: $cmd" >&2
  echo "Ask the human to run it themselves if it is really needed." >&2
  exit 2
fi
exit 0
