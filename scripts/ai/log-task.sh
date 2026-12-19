#!/usr/bin/env bash
# Append one finished task to docs/metrics/tasks.csv. Deterministic, no LLM.
set -euo pipefail
usage() { cat <<'U'
Usage: scripts/ai/log-task.sh --task <id|label> --size XS|S|M|L|XL --agent <name> [--model <m>]
                              [--minutes N] [--tokens N] [--result ok|redo|blocked] [--note "<text>"]
Example: scripts/ai/log-task.sh --task 0007 --size M --agent developer --model sonnet --minutes 25 --result ok
U
}
TASK=""; SIZE=""; AGENT=""; MODEL=""; MIN=""; TOK=""; RES="ok"; NOTE=""
while [ $# -gt 0 ]; do case "$1" in
  --task) TASK="$2"; shift 2 ;; --size) SIZE="$2"; shift 2 ;; --agent) AGENT="$2"; shift 2 ;;
  --model) MODEL="$2"; shift 2 ;; --minutes) MIN="$2"; shift 2 ;; --tokens) TOK="$2"; shift 2 ;;
  --result) RES="$2"; shift 2 ;; --note) NOTE="$2"; shift 2 ;; -h|--help) usage; exit 0 ;; *) usage; exit 2 ;;
esac; done
[ -n "$TASK" ] && [ -n "$SIZE" ] && [ -n "$AGENT" ] || { usage; exit 2; }
case "$SIZE" in XS|S|M|L|XL) ;; *) echo "log-task: size must be XS|S|M|L|XL" >&2; exit 2 ;; esac
case "$RES" in ok|redo|blocked) ;; *) echo "log-task: result must be ok|redo|blocked" >&2; exit 2 ;; esac
for n in "$MIN" "$TOK"; do [ -z "$n" ] || [[ "$n" =~ ^[0-9]+$ ]] || { echo "log-task: minutes/tokens must be integers" >&2; exit 2; }; done
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"; CSV="$ROOT/docs/metrics/tasks.csv"
[ -f "$CSV" ] || { mkdir -p "$(dirname "$CSV")"; echo "date,task,size,agent,model,minutes,tokens,result,note" > "$CSV"; }
clean() { printf '%s' "$1" | tr ',\n' '; '; }
echo "$(date +%Y-%m-%d),$(clean "$TASK"),$SIZE,$(clean "$AGENT"),$(clean "$MODEL"),$MIN,$TOK,$RES,$(clean "$NOTE")" >> "$CSV"
