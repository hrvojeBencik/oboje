#!/usr/bin/env bash
# Build docs/metrics/REPORT.md (tables + Mermaid charts) from docs/metrics/tasks.csv. No LLM.
set -euo pipefail
usage() { echo "Usage: scripts/ai/report.sh [--stdout] [--usage]"
  echo "  --stdout  print instead of writing docs/metrics/REPORT.md"
  echo "  --usage   append Claude Code + Gemini CLI token usage from ccusage (npx, needs network)"; }
OUT_STDOUT=0; USAGE=0
for a in "$@"; do case "$a" in --stdout) OUT_STDOUT=1 ;; --usage) USAGE=1 ;; -h|--help) usage; exit 0 ;; *) usage; exit 2 ;; esac; done
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"; CSV="$ROOT/docs/metrics/tasks.csv"
[ -f "$CSV" ] || { echo "report: no $CSV yet (log tasks with scripts/ai/log-task.sh)" >&2; exit 1; }

agg() { # column-index -> "key count tokens minutes redo" lines
  awk -F, -v c="$1" 'NR>1{k=$c; if(k=="")k="-"; n[k]++; t[k]+=$7; m[k]+=$6; if($8=="redo")r[k]++}
    END{for(k in n) printf "%s %d %d %d %d\n", k, n[k], t[k], m[k], r[k]+0}' "$CSV" | LC_ALL=C sort
}
total="$(awk -F, 'NR>1' "$CSV" | wc -l | tr -d ' ')"
first="$(awk -F, 'NR==2{print $1}' "$CSV")"
render() {
  echo "# Metrics report"
  echo
  echo "Generated $(date +%Y-%m-%d) by \`scripts/ai/report.sh\` from \`tasks.csv\`. $total tasks since ${first:-n/a}."
  echo
  echo "## Tasks by size"
  echo
  echo '```mermaid'; echo 'pie showData'; echo '  title Tasks by size'
  agg 3 | while read -r k n _ _ _; do echo "  \"$k\" : $n"; done
  echo '```'
  echo
  echo "| Size | Tasks | Avg minutes | Redo rate |"; echo "|---|---|---|---|"
  agg 3 | while read -r k n _ m r; do echo "| $k | $n | $(( n ? m / n : 0 )) | $(( n ? 100 * r / n : 0 ))% |"; done
  echo
  echo "## Tokens by agent"
  echo
  labels="$(agg 4 | awk '{printf "%s\"%s\"", (NR>1?", ":""), $1}')"
  values="$(agg 4 | awk '{printf "%s%d", (NR>1?", ":""), $3}')"
  echo '```mermaid'; echo 'xychart-beta'; echo '  title "Tokens by agent"'
  echo "  x-axis [$labels]"; echo '  y-axis "tokens"'; echo "  bar [$values]"; echo '```'
  echo
  echo "| Agent | Tasks | Tokens | Minutes | Redo |"; echo "|---|---|---|---|---|"
  agg 4 | while read -r k n t m r; do echo "| $k | $n | $t | $m | $r |"; done
  echo
  echo "## Tasks per day"
  echo
  days="$(agg 1)"
  echo '```mermaid'; echo 'xychart-beta'; echo '  title "Tasks per day"'
  echo "  x-axis [$(echo "$days" | awk '{printf "%s\"%s\"", (NR>1?", ":""), substr($1,6)}')]"
  echo '  y-axis "tasks"'; echo "  line [$(echo "$days" | awk '{printf "%s%d", (NR>1?", ":""), $2}')]"; echo '```'
  if [ "$USAGE" = 1 ]; then
    echo; echo "## Token usage (ccusage, all projects on this machine)"; echo
    echo '```'; npx -y ccusage@latest daily --by-agent --since "${first:-$(date +%Y-%m-%d)}" 2>&1 || echo "ccusage unavailable"; echo '```'
  fi
}
if [ "$OUT_STDOUT" = 1 ]; then render; else render > "$ROOT/docs/metrics/REPORT.md"; echo "report: wrote docs/metrics/REPORT.md"; fi
