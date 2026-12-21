#!/usr/bin/env bash
# Run both code generators: gen-l10n (ARB -> AppLocalizations) and build_runner
# (freezed, injectable, drift, json_serializable, auto_route).
set -euo pipefail
case "${1:-}" in -h|--help) echo "Usage: scripts/codegen.sh [--watch]"; exit 0 ;; esac
cd "$(dirname "${BASH_SOURCE[0]}")/.."
flutter gen-l10n
if [ "${1:-}" = "--watch" ]; then
  dart run build_runner watch --delete-conflicting-outputs
else
  dart run build_runner build --delete-conflicting-outputs
fi
