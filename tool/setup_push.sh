#!/bin/bash
# One-time server setup for partner push notifications.
#
#   tool/setup_push.sh path/to/firebase-service-account.json
#
# 1. Stores the Firebase service account (FCM_SERVICE_ACCOUNT) and a fresh
#    random cron secret (PUSH_CRON_SECRET) as Supabase Edge Function secrets.
# 2. Prints one SQL statement to paste into the Supabase dashboard's SQL
#    editor; it schedules notify-partner every minute with that secret.
#
# Needs the Supabase CLI linked to the project (it is, from the repo root).
# The service-account file and the printed SQL are secrets: do not commit
# them or paste them into chats. The notify-partner function is already
# deployed (supabase functions deploy notify-partner --no-verify-jwt --use-api).
set -euo pipefail
cd "$(dirname "$0")/.."

KEY_FILE="${1:-}"
if [ -z "$KEY_FILE" ] || [ ! -f "$KEY_FILE" ]; then
  echo "usage: tool/setup_push.sh path/to/firebase-service-account.json" >&2
  exit 1
fi

REF="$(cat supabase/.temp/project-ref)"
CRON_SECRET="$(openssl rand -hex 32)"

supabase secrets set \
  FCM_SERVICE_ACCOUNT="$(cat "$KEY_FILE")" \
  PUSH_CRON_SECRET="$CRON_SECRET"

cat <<SQL

Paste this into Supabase → SQL Editor and run it once:

select public.schedule_notify_partner(
  'https://${REF}.supabase.co/functions/v1/notify-partner',
  '${CRON_SECRET}'
);

SQL
