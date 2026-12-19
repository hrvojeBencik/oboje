#!/usr/bin/env bash
# Regenerate tool-specific AI files from .agents/ (the source of truth).
#   .agents/agents/*.md  -> .claude/agents/*.md, .gemini/agents/*.md (model_tier -> model, tools -> tool names)
#   .agents/skills/*     -> .claude/skills/*, .gemini/skills/*      (symlinks)
#   config.env           -> .claude/settings.json (model, env, script permissions)
#                           .gemini/settings.json (model, AGENTS.md as context file)
# Codex and other Agent-Skills tools read .agents/skills and AGENTS.md directly.
set -euo pipefail

usage() { echo "Usage: scripts/ai/sync.sh [--dry-run] [--check]"; echo "  --check  exit 1 if generated files are out of date (for CI)"; }
DRY=0; CHECK=0
for a in "$@"; do case "$a" in
  --dry-run) DRY=1 ;; --check) CHECK=1; DRY=1 ;; -h|--help) usage; exit 0 ;; *) usage; exit 2 ;;
esac; done

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"
[ -f .agents/config.env ] || { echo "missing .agents/config.env" >&2; exit 1; }
# shellcheck disable=SC1091
. .agents/config.env
: "${ORCHESTRATOR_MODEL:=opus}" "${MODEL_STANDARD:=sonnet}" "${MODEL_LIGHT:=haiku}"
: "${GEMINI_ORCHESTRATOR:=gemini-3-pro-preview}" "${GEMINI_STANDARD:=gemini-3-pro-preview}" "${GEMINI_LIGHT:=gemini-3-flash-preview}"

STALE=0
TMP="$(mktemp)"; trap 'rm -f "$TMP"' EXIT
say() { echo "sync: $*"; }

write_if_changed() { # path tmpfile (not a pipe: STALE must survive in this shell)
  local path="$1" tmp="$2"
  if [ -f "$path" ] && cmp -s "$tmp" "$path"; then return 0; fi
  STALE=1
  if [ "$DRY" = 1 ]; then say "would write $path"; else mkdir -p "$(dirname "$path")"; cp "$tmp" "$path"; say "wrote $path"; fi
}

fm() { # file key -> value of single-line frontmatter key
  awk -v k="$2" 'NR==1&&$0=="---"{f=1;next} f&&$0=="---"{exit} f{ if (index($0,k":")==1){ sub("^"k":[ ]*",""); print; exit } }' "$1"
}
body() { awk 'NR==1&&$0=="---"{f=1;next} f==1&&$0=="---"{f=2;next} f!=1{print}' "$1"; }

claude_tools() {
  local out="" t
  IFS=',' read -ra arr <<< "$1"
  for t in "${arr[@]}"; do t="$(echo "$t" | tr -d ' ')"; case "$t" in
    read) out="$out, Read" ;; search) out="$out, Grep, Glob" ;; edit) out="$out, Edit" ;;
    write) out="$out, Write" ;; bash) out="$out, Bash" ;; web) out="$out, WebSearch, WebFetch" ;;
    "") ;; *) echo "sync: unknown tool '$t' in $2" >&2; exit 1 ;;
  esac; done
  echo "${out#, }"
}

gemini_tools() {
  local t
  IFS=',' read -ra arr <<< "$1"
  for t in "${arr[@]}"; do t="$(echo "$t" | tr -d ' ')"; case "$t" in
    read) printf '  - read_file\n  - read_many_files\n  - list_directory\n' ;; search) printf '  - glob\n  - grep_search\n' ;;
    edit) echo "  - replace" ;; write) echo "  - write_file" ;; bash) echo "  - run_shell_command" ;;
    web) printf '  - google_web_search\n  - web_fetch\n' ;; "") ;; *) echo "sync: unknown tool '$t' in $2" >&2; exit 1 ;;
  esac; done
}

# 1. agents
mkdir -p .claude/agents 2>/dev/null || true
for f in .agents/agents/*.md; do
  base="$(basename "$f")"; [ "$base" = "_TEMPLATE.md" ] && continue
  name="$(fm "$f" name)"; desc="$(fm "$f" description)"; tier="$(fm "$f" model_tier)"; tools="$(fm "$f" tools)"
  [ -n "$name" ] && [ -n "$desc" ] || { echo "sync: $f needs name and description" >&2; exit 1; }
  case "$tier" in standard) model="$MODEL_STANDARD" ;; light) model="$MODEL_LIGHT" ;; *) echo "sync: $f model_tier must be standard|light" >&2; exit 1 ;; esac
  {
    echo "---"; echo "name: $name"; echo "description: $desc"; echo "model: $model"
    [ -n "$tools" ] && echo "tools: $(claude_tools "$tools" "$f")"
    echo "---"; echo "<!-- GENERATED from .agents/agents/$base by scripts/ai/sync.sh. Edit the source. -->"
    body "$f"
  } > "$TMP"; write_if_changed ".claude/agents/$base" "$TMP"
  case "$tier" in standard) gmodel="$GEMINI_STANDARD" ;; light) gmodel="$GEMINI_LIGHT" ;; esac
  {
    echo "---"; echo "name: $name"; echo "description: $desc"; echo "kind: local"; echo "model: $gmodel"
    if [ -n "$tools" ]; then echo "tools:"; gemini_tools "$tools" "$f"; fi
    echo "---"; echo "<!-- GENERATED from .agents/agents/$base by scripts/ai/sync.sh. Edit the source. -->"
    body "$f"
  } > "$TMP"; write_if_changed ".gemini/agents/$base" "$TMP"
done
# remove generated agents whose source is gone
for g in .claude/agents/*.md .gemini/agents/*.md; do
  [ -e "$g" ] || continue
  grep -q "GENERATED from .agents/agents/" "$g" || continue
  [ -f ".agents/agents/$(basename "$g")" ] && continue
  STALE=1; if [ "$DRY" = 1 ]; then say "would remove $g"; else rm -f "$g"; say "removed $g"; fi
done

# 2. skills (symlinks)
if [ -d .agents/skills ]; then
  for s in .agents/skills/*/; do
    [ -d "$s" ] || continue
    n="$(basename "$s")"; target="../../.agents/skills/$n"
    for tooldir in .claude .gemini; do
      link="$tooldir/skills/$n"
      if [ -L "$link" ] && [ "$(readlink "$link")" = "$target" ]; then continue; fi
      if [ -e "$link" ] && [ ! -L "$link" ]; then say "skip $link (real dir exists, not managed)"; continue; fi
      STALE=1; if [ "$DRY" = 1 ]; then say "would link $link"; else mkdir -p "$tooldir/skills"; ln -sfn "$target" "$link"; say "linked $link"; fi
    done
  done
fi

# 3. settings. Merge with jq (keeps the human's own keys); without jq only create missing files.
# shellcheck disable=SC2016
HOOK='"$CLAUDE_PROJECT_DIR"/scripts/ai/git-guard.sh'
CLAUDE_FILTER='
  .model = $m
  | .env = ((.env // {}) + {"DO_NOT_TRACK": "1"})
  | .permissions.allow = (((.permissions.allow // []) + [
      "Bash(scripts/ai/gemini.sh:*)", "Bash(scripts/ai/log-task.sh:*)", "Bash(scripts/ai/report.sh:*)",
      "Bash(scripts/ai/sync.sh:*)", "Bash(scripts/tasks.sh:*)"]) | unique)
  | .hooks.PreToolUse = (((.hooks.PreToolUse // []) | map(select(([.hooks[]?.command] | index($h)) | not)))
      + [{"matcher": "Bash", "hooks": [{"type": "command", "command": $h}]}])'
GEMINI_FILTER='.model.name = $g | .context.fileName = (((.context.fileName // []) + ["AGENTS.md"]) | unique)'
merge_settings() { # path filter
  local path="$1" filter="$2"
  if command -v jq >/dev/null 2>&1; then
    { if [ -f "$path" ]; then cat "$path"; else echo '{}'; fi; } \
      | jq --arg m "$ORCHESTRATOR_MODEL" --arg g "$GEMINI_ORCHESTRATOR" --arg h "$HOOK" "$filter" > "$TMP"
    write_if_changed "$path" "$TMP"
  else
    STALE=1; say "jq not installed: can't write $path (brew install jq, then rerun)"
  fi
}
merge_settings .claude/settings.json "$CLAUDE_FILTER"
merge_settings .gemini/settings.json "$GEMINI_FILTER"

if [ "$CHECK" = 1 ] && [ "$STALE" = 1 ]; then echo "sync: out of date, run scripts/ai/sync.sh" >&2; exit 1; fi
[ "$STALE" = 0 ] && say "up to date"
exit 0
