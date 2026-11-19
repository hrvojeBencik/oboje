#!/bin/bash
# Builds the signed store builds. Bump the build number in pubspec.yaml
# (version: x.y.z+N) before every upload; both stores reject a repeated N.
#
#   tool/build_store.sh android          signed AAB for Play
#   tool/build_store.sh ios              archive + IPA
#   tool/build_store.sh ios --upload     archive and upload to App Store Connect
#
# Needs env/dev.json, android/key.properties (see key.properties.example)
# and Xcode signed in to team W8S6KJRW8C.
#
# Sentry: with a Sentry auth token (SENTRY_AUTH_TOKEN in the environment, or
# stored once in the macOS keychain as service "oboje-sentry-auth-token", see
# store/README.md), release builds are obfuscated and their symbols
# (build/debug-info, build/app/obfuscation.map.json) are uploaded with
# sentry_dart_plugin (config in pubspec.yaml). Without a token the build is
# not obfuscated, so crash reports stay readable without an upload. Never put
# the token in the repo.
set -euo pipefail
cd "$(dirname "$0")/.."
ENV_FILE="${ENV_FILE:-env/dev.json}"
if [ -z "${SENTRY_AUTH_TOKEN:-}" ]; then
  SENTRY_AUTH_TOKEN="$(security find-generic-password -a oboje \
    -s oboje-sentry-auth-token -w 2>/dev/null || true)"
fi
export SENTRY_AUTH_TOKEN
if [ -n "$SENTRY_AUTH_TOKEN" ]; then
  OBFUSCATE=(--obfuscate --split-debug-info=build/debug-info
    --extra-gen-snapshot-options=--save-obfuscation-map=build/app/obfuscation.map.json)
else
  echo "Note: no Sentry auth token; building without obfuscation (readable traces, no symbol upload)."
  OBFUSCATE=()
fi

# Oboje Plus gates are on in store builds. PLUS_ENFORCED=false makes a tester
# build where every Plus feature is free; never ship one to production.
PLUS_DEFINE=(--dart-define=PLUS_ENFORCED="${PLUS_ENFORCED:-true}")

# RevenueCat: true uses the Test Store key (simulated purchases). Set
# Store builds use the real App Store / Play keys (RC_TEST_STORE=false): RevenueCat
# may reject its Test Store key in release builds. Debug runs use the Test Store.
PLUS_DEFINE+=(--dart-define=RC_TEST_STORE="${RC_TEST_STORE:-false}")

# Same release/dist the SDK computes at runtime: <bundle id>@<version>+<build>.
VERSION_LINE="$(grep -m1 '^version:' pubspec.yaml | awk '{print $2}')"
export SENTRY_RELEASE="dev.hrvojebencik.oboje@${VERSION_LINE}"
export SENTRY_DIST="${VERSION_LINE#*+}"

upload_symbols() {
  if [ -n "${SENTRY_AUTH_TOKEN:-}" ]; then
    dart run sentry_dart_plugin
  else
    : # unobfuscated build, nothing to upload
  fi
}
case "${1:-}" in
  android)
    flutter build appbundle --release "${PLUS_DEFINE[@]}" ${OBFUSCATE[@]+"${OBFUSCATE[@]}"} --dart-define-from-file="$ENV_FILE"
    jarsigner -verify build/app/outputs/bundle/release/app-release.aab | tail -1
    upload_symbols
    ;;
  ios)
    OPTS_DIR="$(mktemp -d)"
    write_opts() {
      cat > "$OPTS_DIR/$1.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>method</key><string>app-store-connect</string>
  <key>destination</key><string>$1</string>
  <key>teamID</key><string>W8S6KJRW8C</string>
  <key>signingStyle</key><string>automatic</string>
  <key>uploadSymbols</key><true/>
  <key>manageAppVersionAndBuildNumber</key><false/>
</dict>
</plist>
PLIST
    }
    write_opts export
    # Flutter builds the archive and an IPA; uploading is a separate export
    # from the same archive (flutter build ipa crashes after an upload
    # export because it expects build/ios/ipa to exist).
    flutter build ipa --release "${PLUS_DEFINE[@]}" ${OBFUSCATE[@]+"${OBFUSCATE[@]}"} --dart-define-from-file="$ENV_FILE" \
      --export-options-plist="$OPTS_DIR/export.plist"
    if [ "${2:-}" = "--upload" ]; then
      write_opts upload
      xcodebuild -exportArchive -archivePath build/ios/archive/Runner.xcarchive \
        -exportOptionsPlist "$OPTS_DIR/upload.plist" -exportPath "$OPTS_DIR/upload" \
        -allowProvisioningUpdates 2>&1 | grep -E "Upload succeeded|EXPORT|error:"
    fi
    upload_symbols
    ;;
  *) echo "usage: tool/build_store.sh android | ios [--upload]"; exit 1 ;;
esac
