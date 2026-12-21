#!/usr/bin/env bash
# Print the task board from docs/tasks/*.md frontmatter. No LLM needed.
set -euo pipefail
usage() { echo "Usage: scripts/tasks.sh [--status todo|doing|done|blocked] [--ready] [--next-id] [--graph]"
  echo "  --graph    print a Mermaid dependency graph (paste into any .md, GitHub renders it)"
  echo "  --ready    todo tasks whose blocked-by tasks are all done"
  echo "  --next-id  print the next free task number"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; DIR="$ROOT/docs/tasks"
FILTER=""; READY=0; NEXT=0; GRAPH=0
while [ $# -gt 0 ]; do case "$1" in
  --status) FILTER="$2"; shift 2 ;; --ready) READY=1; shift ;; --next-id) NEXT=1; shift ;; --graph) GRAPH=1; shift ;;
  -h|--help) usage; exit 0 ;; *) usage; exit 2 ;; esac; done

fm() { awk -v k="$2" 'NR==1&&$0=="---"{f=1;next} f&&$0=="---"{exit} f&&index($0,k":")==1{sub("^"k":[ ]*","");print;exit}' "$1"; }
files() { find "$DIR" -maxdepth 1 -name '[0-9][0-9][0-9][0-9]-*.md' ! -name '0000-*' 2>/dev/null | LC_ALL=C sort; }

if [ "$NEXT" = 1 ]; then
  last="$(files | tail -1 | xargs -I{} basename {} | cut -c1-4)"; printf '%04d\n' $((10#${last:-0} + 1)); exit 0
fi

if [ "$GRAPH" = 1 ]; then
  echo "graph TD"
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    id="$(basename "$f" | cut -c1-4)"; st="$(fm "$f" status)"; title="$(fm "$f" title | tr -d '"[]')"
    echo "  T${id}[\"$id $title\"]:::$st"
    IFS=',' read -ra deps <<< "$(fm "$f" blocked-by | tr -d ' ')"
    for d in "${deps[@]+"${deps[@]}"}"; do [ -n "$d" ] && echo "  T$d --> T$id"; done
  done < <(files)
  echo "  classDef done fill:#d4edda,stroke:#28a745"
  echo "  classDef doing fill:#fff3cd,stroke:#ffc107"
  echo "  classDef blocked fill:#f8d7da,stroke:#dc3545"
  echo "  classDef todo fill:#e2e3e5,stroke:#6c757d"
  exit 0
fi

status_of() { local f; f="$(find "$DIR" -maxdepth 1 -name "$1-*.md" | head -1)"; [ -n "$f" ] && fm "$f" status || echo missing; }

printf '%-5s %-8s %-4s %-17s %-12s %s\n' ID STATUS SIZE AGENT BLOCKED-BY TITLE
while IFS= read -r f; do
  [ -n "$f" ] || continue
  id="$(basename "$f" | cut -c1-4)"; st="$(fm "$f" status)"; by="$(fm "$f" blocked-by | tr -d ' ')"
  [ -n "$FILTER" ] && [ "$st" != "$FILTER" ] && continue
  if [ "$READY" = 1 ]; then
    [ "$st" = todo ] || continue; ok=1
    IFS=',' read -ra deps <<< "$by"
    for d in "${deps[@]+"${deps[@]}"}"; do [ -z "$d" ] && continue; if [ "$(status_of "$d")" != "done" ]; then ok=0; fi; done
    [ "$ok" = 1 ] || continue
  fi
  printf '%-5s %-8s %-4s %-17s %-12s %s\n' "$id" "$st" "$(fm "$f" size)" "$(fm "$f" agent)" "${by:--}" "$(fm "$f" title)"
done < <(files)
