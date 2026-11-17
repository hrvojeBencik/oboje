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
# Release builds are obfuscated; the symbols land in build/debug-info and
# build/app/obfuscation.map.json. When SENTRY_AUTH_TOKEN is set, they are
# uploaded to Sentry after a successful build (sentry_dart_plugin, config in
# pubspec.yaml). Keep the token in the environment, never in the repo.
set -euo pipefail
cd "$(dirname "$0")/.."
ENV_FILE="${ENV_FILE:-env/dev.json}"
OBFUSCATE=(--obfuscate --split-debug-info=build/debug-info
  --extra-gen-snapshot-options=--save-obfuscation-map=build/app/obfuscation.map.json)

# Same release/dist the SDK computes at runtime: <bundle id>@<version>+<build>.
VERSION_LINE="$(grep -m1 '^version:' pubspec.yaml | awk '{print $2}')"
export SENTRY_RELEASE="dev.hrvojebencik.oboje@${VERSION_LINE}"
export SENTRY_DIST="${VERSION_LINE#*+}"

upload_symbols() {
  if [ -n "${SENTRY_AUTH_TOKEN:-}" ]; then
    dart run sentry_dart_plugin
  else
    echo "Note: SENTRY_AUTH_TOKEN not set, skipping Sentry debug symbol upload."
  fi
}
case "${1:-}" in
  android)
    flutter build appbundle --release "${OBFUSCATE[@]}" --dart-define-from-file="$ENV_FILE"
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
    flutter build ipa --release "${OBFUSCATE[@]}" --dart-define-from-file="$ENV_FILE" \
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
