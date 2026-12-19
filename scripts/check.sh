#!/usr/bin/env bash
# The checks CI runs (.github/workflows/ci.yml, job `test`): format, analyze, unit/widget tests.
# Run before every commit that touches Dart. Integration tests (real Supabase) are excluded.
set -euo pipefail
usage() { echo "Usage: scripts/check.sh [--codegen] [--fix]
  --codegen  run scripts/codegen.sh first
  --fix      apply dart format instead of failing on it"; }
CODEGEN=0; FIX=0
for a in "$@"; do case "$a" in
  --codegen) CODEGEN=1 ;; --fix) FIX=1 ;; -h|--help) usage; exit 0 ;; *) usage; exit 2 ;;
esac; done
cd "$(dirname "${BASH_SOURCE[0]}")/.."
[ "$CODEGEN" = 1 ] && scripts/codegen.sh
if [ "$FIX" = 1 ]; then dart format lib test; else dart format --output=none --set-exit-if-changed lib test; fi
flutter analyze
flutter test --exclude-tags integration --timeout 60s
