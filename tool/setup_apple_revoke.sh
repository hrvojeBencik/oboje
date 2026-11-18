#!/bin/bash
# One-time server setup for revoking Sign in with Apple on account deletion.
#
#   tool/setup_apple_revoke.sh path/to/AuthKey_XXXXXXXXXX.p8 KEY_ID
#
# Stores the Sign in with Apple key (APPLE_SIWA_KEY), its key id, the team
# id and the client id (bundle id) as Supabase Edge Function secrets, then
# prints the next step. The key is never echoed. Create the key in Apple
# Developer, Certificates, Identifiers & Profiles, Keys, with "Sign in with
# Apple" enabled for the app id. Do not commit the .p8.
set -euo pipefail
cd "$(dirname "$0")/.."

KEY_FILE="${1:-}"
KEY_ID="${2:-}"
if [ -z "$KEY_FILE" ] || [ ! -f "$KEY_FILE" ] || [ -z "$KEY_ID" ]; then
  echo "usage: tool/setup_apple_revoke.sh path/to/AuthKey_XXXX.p8 KEY_ID" >&2
  exit 1
fi

supabase secrets set \
  APPLE_SIWA_KEY="$(cat "$KEY_FILE")" \
  APPLE_SIWA_KEY_ID="$KEY_ID" \
  APPLE_TEAM_ID="W8S6KJRW8C" \
  APPLE_CLIENT_ID="dev.hrvojebencik.oboje" >/dev/null

echo "Secrets set. Next: supabase functions deploy apple-auth"
echo "(and apply the migration first: supabase db push)"
