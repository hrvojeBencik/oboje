#!/bin/bash
# Captures the App Store screenshots from the offline store demo mode
# (lib/features/store_demo/README.md) on a booted iOS simulator.
#
#   tool/store_screenshots.sh <simulator-udid> [--locale <code>] [--screen name]
#
# Without --locale every supported language is captured (read from
# lib/core/l10n/app_<code>.arb), with --locale <code> just that one;
# without --screen all of
# home list shopping money overview expense calendar goal. Each capture is a
# fresh debug build with STORE_DEMO=true (the screen and the language are
# compile-time defines), installed, launched, left to settle and saved to
#   store/screens/<locale>/<NN>-<screen>.png
# Boot the simulator first (xcrun simctl boot <udid>; open -a Simulator) and
# find its UDID with `xcrun simctl list devices booted`.
#
# Environment:
#   SETTLE   seconds to wait after launch before the screenshot (default 10)
#   ENV_FILE dart-define file for the build (default env/dev.example.json;
#            the demo reads none of its values, so no secrets are needed)
set -euo pipefail
cd "$(dirname "$0")/.."

BUNDLE_ID="dev.hrvojebencik.oboje"
APP="build/ios/iphonesimulator/Runner.app"
SETTLE="${SETTLE:-10}"
ENV_FILE="${ENV_FILE:-env/dev.example.json}"
ALL_SCREENS=(home list shopping money overview expense calendar goal recurring templates)
# Captured only when asked with --screen, outside the numbered set:
# paywall is the App Store subscription review screenshot.
EXTRA_SCREENS=(paywall)
# Every app_<code>.arb is a supported language (the template is app_en.arb).
ALL_LOCALES=()
for arb in lib/core/l10n/app_*.arb; do
  code="${arb##*/app_}"
  ALL_LOCALES+=("${code%.arb}")
done

usage() {
  echo "usage: tool/store_screenshots.sh <simulator-udid> [--locale <code>] [--screen name]" >&2
  exit 2
}

[ $# -ge 1 ] || usage
UDID="$1"
shift
LOCALES=("${ALL_LOCALES[@]}")
SCREENS=("${ALL_SCREENS[@]}")
while [ $# -gt 0 ]; do
  case "$1" in
    --locale)
      [ $# -ge 2 ] || usage
      LOCALES=("$2")
      shift 2
      ;;
    --screen)
      [ $# -ge 2 ] || usage
      SCREENS=("$2")
      shift 2
      ;;
    *) usage ;;
  esac
done

contains() {
  local needle="$1"
  shift
  local item
  for item in "$@"; do
    [ "$item" = "$needle" ] && return 0
  done
  return 1
}

for locale in "${LOCALES[@]}"; do
  contains "$locale" "${ALL_LOCALES[@]}" || { echo "Unknown locale: $locale" >&2; usage; }
done
for screen in "${SCREENS[@]}"; do
  contains "$screen" "${ALL_SCREENS[@]}" "${EXTRA_SCREENS[@]}" || { echo "Unknown screen: $screen" >&2; usage; }
done

if ! xcrun simctl list devices booted | grep -q "$UDID"; then
  echo "Simulator $UDID is not booted." >&2
  exit 1
fi

# The App Store's clean status bar, restored on exit.
xcrun simctl status_bar "$UDID" override --time 9:41 --dataNetwork wifi \
  --wifiBars 3 --cellularBars 4 --batteryState charged --batteryLevel 100
# Store screenshots are the light theme; the simulator's own setting is
# put back afterwards.
APPEARANCE="$(xcrun simctl ui "$UDID" appearance 2>/dev/null || echo light)"
xcrun simctl ui "$UDID" appearance light
trap 'xcrun simctl status_bar "$UDID" clear || true; xcrun simctl ui "$UDID" appearance "$APPEARANCE" || true' EXIT

for locale in "${LOCALES[@]}"; do
  mkdir -p "store/screens/$locale"
  for screen in "${SCREENS[@]}"; do
    # Number by the screen's place in the full list, so a single --screen
    # run keeps the same file name as a full run.
    index=0
    for s in "${ALL_SCREENS[@]}"; do
      index=$((index + 1))
      [ "$s" = "$screen" ] && break
    done
    out="$(printf 'store/screens/%s/%02d-%s.png' "$locale" "$index" "$screen")"
    if contains "$screen" "${EXTRA_SCREENS[@]}"; then
      out="store/screens/$locale/review-$screen.png"
    fi

    echo "==> $locale / $screen"
    flutter build ios --simulator --debug \
      --dart-define-from-file="$ENV_FILE" \
      --dart-define=STORE_DEMO=true \
      --dart-define=FORCE_LOCALE="$locale" \
      --dart-define=STORE_DEMO_SCREEN="$screen"

    xcrun simctl terminate "$UDID" "$BUNDLE_ID" >/dev/null 2>&1 || true
    xcrun simctl install "$UDID" "$APP"
    xcrun simctl launch "$UDID" "$BUNDLE_ID"
    sleep "$SETTLE"
    # simctl may create a file but not overwrite an existing one.
    rm -f "$out"
    xcrun simctl io "$UDID" screenshot "$out"
    xcrun simctl terminate "$UDID" "$BUNDLE_ID" >/dev/null 2>&1 || true
    echo "    saved $out"
  done
done
