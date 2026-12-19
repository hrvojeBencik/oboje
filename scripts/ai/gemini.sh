#!/usr/bin/env bash
# Ask Gemini (agy or Gemini CLI), headless and read-only, to act as a researcher or reviewer.
# The role prompt comes from .agents/agents/<role>.md, so Gemini follows the same rules and report format.
# Exit: 0 ok · 1 error · 2 usage · 3 Gemini unavailable (caller falls back to the Claude worker).
set -euo pipefail

usage() { cat <<'EOF'
Usage: scripts/ai/gemini.sh <researcher|reviewer> [--diff <base>] [--model <id>] [--light] [--dry-run] "<brief>"
  --diff <base>  append `git diff <base>` to the prompt (reviewer)
  --light        use GEMINI_LIGHT instead of GEMINI_STANDARD
  --model <id>   override the model
  --dry-run      print the command and prompt size, don't call Gemini
EOF
}
ROLE="${1:-}"; [ -n "$ROLE" ] || { usage; exit 2; }; shift
case "$ROLE" in researcher|reviewer) ;; -h|--help) usage; exit 0 ;; *) usage; exit 2 ;; esac
DIFF=""; MODEL=""; LIGHT=0; DRY=0; BRIEF=""
while [ $# -gt 0 ]; do case "$1" in
  --diff) DIFF="$2"; shift 2 ;; --model) MODEL="$2"; shift 2 ;; --light) LIGHT=1; shift ;;
  --dry-run) DRY=1; shift ;; -h|--help) usage; exit 0 ;; *) BRIEF="$BRIEF${BRIEF:+ }$1"; shift ;;
esac; done
[ -n "$BRIEF" ] || { usage; exit 2; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"; cd "$ROOT"
# shellcheck disable=SC1091
. .agents/config.env
if [ -z "$MODEL" ]; then
  if [ "$LIGHT" = 1 ]; then MODEL="${GEMINI_LIGHT:-gemini-3-flash-preview}"; else MODEL="${GEMINI_STANDARD:-gemini-3-pro-preview}"; fi
fi

ROLE_FILE=".agents/agents/$ROLE.md"
[ -f "$ROLE_FILE" ] || { echo "gemini.sh: missing $ROLE_FILE" >&2; exit 1; }

PROMPT_FILE="$(mktemp)"; OUT="$(mktemp)"; trap 'rm -f "$PROMPT_FILE" "$OUT"' EXIT
{
  awk 'NR==1&&$0=="---"{f=1;next} f==1&&$0=="---"{f=2;next} f!=1{print}' "$ROLE_FILE"
  echo
  echo "## Mode"
  echo "You are called by the orchestrator from a script. You are READ-ONLY: never edit, write or run commands that change anything."
  echo "Project rules: AGENTS.md. Terms: docs/GLOSSARY.md. Answer in English with the standard report only."
  echo
  echo "## Brief"
  echo "$BRIEF"
  if [ -n "$DIFF" ]; then
    echo; echo "## Diff (git diff $DIFF)"; echo '```diff'; git diff "$DIFF"; echo '```'
  fi
} > "$PROMPT_FILE"

# Backend: agy (Antigravity CLI, Gemini Neon) when installed or GEMINI_BACKEND=agy, else Gemini CLI.
BACKEND="${GEMINI_BACKEND:-}"
if [ -z "$BACKEND" ]; then
  if command -v agy >/dev/null 2>&1; then BACKEND=agy; else BACKEND=gemini; fi
fi
if [ "$BACKEND" = agy ]; then
  # --mode plan = read-only. The prompt goes as an argument (agy -p has no stdin text input).
  CMD=(agy --model "$MODEL" --mode plan --output-format json -p)
else
  CMD=(gemini -m "$MODEL" --approval-mode plan --output-format json -p "Follow the role, mode and brief given on stdin.")
fi
if [ "$DRY" = 1 ]; then
  echo "would run ($BACKEND): ${CMD[*]} <prompt, $(wc -c < "$PROMPT_FILE" | tr -d ' ') bytes>"; exit 0
fi
command -v "$BACKEND" >/dev/null 2>&1 || { echo "gemini.sh: $BACKEND CLI not installed" >&2; exit 3; }

set +e
if [ "$BACKEND" = agy ]; then
  "${CMD[@]}" "$(cat "$PROMPT_FILE")" > "$OUT" 2>"$OUT.err"; code=$?
else
  "${CMD[@]}" < "$PROMPT_FILE" > "$OUT" 2>"$OUT.err"; code=$?
fi
set -e
# agy exits 3 on quota (429); keep 3 = unavailable for the caller.
if [ "$code" = 3 ]; then echo "gemini.sh: Gemini unavailable (quota). $(head -c 300 "$OUT.err")" >&2; rm -f "$OUT.err"; exit 3; fi
if [ "$code" != 0 ]; then
  if grep -qiE 'auth|login|credential|api key|quota|429' "$OUT" "$OUT.err" 2>/dev/null; then
    echo "gemini.sh: Gemini unavailable (auth/quota). $(head -c 300 "$OUT.err")" >&2; rm -f "$OUT.err"; exit 3
  fi
  echo "gemini.sh: $BACKEND exited $code. $(head -c 500 "$OUT.err")" >&2; rm -f "$OUT.err"; exit 1
fi
rm -f "$OUT.err"

# Log the call to metrics (tokens from Gemini's stats when present).
if command -v jq >/dev/null 2>&1; then
  tok="$(jq -r '([.stats.models[]?.tokens.total? // empty | numbers] | add) // .usage.total_tokens? // .usage.totalTokens? // empty' "$OUT" 2>/dev/null || true)"
  "$ROOT/scripts/ai/log-task.sh" --task "gemini-$ROLE" --size XS --agent "gemini-$ROLE" --model "$MODEL" \
    ${tok:+--tokens "$tok"} --note "$(printf '%s' "$BRIEF" | head -c 80)" 2>/dev/null || true
fi

# Print only the answer, not the JSON envelope.
if command -v jq >/dev/null 2>&1; then
  jq -r '.response // .error.message // empty' "$OUT"
elif command -v python3 >/dev/null 2>&1; then
  python3 -I -c 'import json,sys; d=json.load(open(sys.argv[1])); print(d.get("response") or (d.get("error") or {}).get("message",""))' "$OUT"
else
  cat "$OUT"
fi
