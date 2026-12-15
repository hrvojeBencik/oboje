# Edge Functions

## notify-partner (partner push notifications)

How it works:

1. SQL triggers on `list_items`, `transactions` and `events`
   (`migrations/20260925000100_push.sql`) write one row per relevant change
   to `push_outbox`: list item added or checked off, expense logged,
   settle-up, event added or moved. The actor is never the recipient, and
   nothing is queued without an active partnership. No database webhook and
   no `pg_net` call per write is involved, so a user's own write can never
   be slowed down or broken by push.
2. `pg_cron` calls this function once a minute through `pg_net`.
3. The function groups pending rows per (recipient, actor, kind, list). A
   group is sent when nothing new arrived for 2 minutes (burst over), or
   when its oldest change is 10 minutes old (very long burst). One group is
   one notification, for example "Ana added 4 items to Groceries".
4. Per group it applies the partner's `notification_prefs` (master switch,
   per type) and quiet hours in the partner's time zone. During quiet hours
   rows are held and go out, still coalesced, after they end; rows older
   than 24 hours are dropped.
5. Text is English or Croatian by each device token's `locale`, using first
   names only. The payload carries an `oboje://` link (`list?id=`,
   `expenses`, `settle`, `calendar[?event=]`) that the app routes on tap.
6. Sends through FCM HTTP v1 (project `oboje-app`) with the service account
   in `FCM_SERVICE_ACCOUNT`. Tokens FCM reports as `UNREGISTERED` are
   deleted. Rows are claimed before sending (no double sends), and released
   for a retry when FCM fails transiently.

Time zone: the app cannot read its IANA zone name without an extra
dependency, so it stores its UTC offset (`+02:00`) in
`notification_prefs.tz`, refreshed on every start. The function accepts
both forms. Around a daylight-saving switch quiet hours can be an hour off
until the partner opens the app.

### Deploy (owner)

1. Apply the migration (`supabase db push`). It also replaces
   `delete_account()` so tokens, prefs and outbox rows are erased with the
   account.
2. Firebase console, Project settings, Cloud Messaging: upload the APNs
   authentication key (.p8, with key id and team id `W8S6KJRW8C`) for the
   iOS app. Android needs nothing extra.
3. Firebase console, Project settings, Service accounts: generate a new
   private key (JSON). Then set the secrets:

   ```sh
   supabase secrets set FCM_SERVICE_ACCOUNT="$(cat path/to/key.json)"
   supabase secrets set PUSH_CRON_SECRET="$(openssl rand -hex 32)"
   ```

   Keep the `PUSH_CRON_SECRET` value, step 5 needs it. Delete the key file
   afterwards.
4. Deploy. The function checks `PUSH_CRON_SECRET` itself, so the platform
   JWT check is off:

   ```sh
   supabase functions deploy notify-partner --no-verify-jwt
   ```

5. Schedule it once, in the SQL editor (needs the `pg_cron` and `pg_net`
   extensions, which the migration tries to enable; otherwise enable them
   under Database, Extensions):

   ```sql
   select public.schedule_notify_partner(
     'https://<project-ref>.supabase.co/functions/v1/notify-partner',
     '<the PUSH_CRON_SECRET value>');
   ```

   Running it again replaces the job. To stop push: `select cron.unschedule('notify-partner');`.

### Test

Pure logic (batching, quiet hours, text) has unit tests:

```sh
cd supabase/functions/notify-partner && deno test
```

Manual run: `curl -X POST -H "Authorization: Bearer $PUSH_CRON_SECRET" https://<project-ref>.supabase.co/functions/v1/notify-partner`
returns counts (`sent`, `dropped`, `held`, `removedTokens`, `errors`).

## apple-auth (revoke Sign in with Apple on account deletion)

App Store guideline 5.1.1(v) requires revoking the Apple token when an
account is deleted. Verify JWT stays ON: the caller is the signed-in user.

- `POST {action: "store", authorizationCode}`: the app sends the
  authorization code from the native Apple sign-in. The function signs a
  client secret (ES256 JWT: `kid` = key id, `iss` = team id, `sub` = client
  id, `aud` = `https://appleid.apple.com`, 5 minute lifetime) with the `.p8`,
  exchanges the code at `/auth/token`, and upserts the refresh token into
  `apple_tokens` (service role only, RLS without policies).
- `POST {action: "revoke"}`: revokes the stored refresh token at
  `/auth/revoke` and deletes the row. Returns ok when there is no row.

The migration `20260927000100_apple_tokens.sql` creates the table and
replaces `delete_account()` so it also deletes the row.

Deploy (owner):

1. `supabase db push`
2. Apple Developer, Keys: create a key with Sign in with Apple enabled for
   the app id, download the `.p8` (once) and note its key id.
3. `tool/setup_apple_revoke.sh path/to/AuthKey_XXXX.p8 KEY_ID` sets
   `APPLE_SIWA_KEY`, `APPLE_SIWA_KEY_ID`, `APPLE_TEAM_ID` and
   `APPLE_CLIENT_ID`.
4. `supabase functions deploy apple-auth`

Users who signed in with Apple before this shipped have no stored token
until their next Apple sign-in; their deletion simply skips the revoke.

Test: `cd supabase/functions/apple-auth && deno test`.

## revenuecat-webhook (Oboje Plus entitlement)

RevenueCat posts every subscription event here and the function writes
`partnerships.plus_until` / `plus_source` (migration `20260926000100_plus.sql`)
with the service role, so no new migration is needed. The `updated_at`
bump syncs the change to both phones.

- Auth: `Authorization: Bearer <RC_WEBHOOK_SECRET>` (compared in constant
  time). Deployed with `--no-verify-jwt`.
- Partnership: the `partnership_id` subscriber attribute the app sets
  (checked to be an active partnership), else the buyer's active partnership
  through `app_user_id` (the Supabase user id).
- Idempotent: a redelivered event that changes nothing does not touch the
  row. Returns 200 for events it ignores or cannot place (RevenueCat would
  retry otherwise), 500 only on a database error. Logs only the event type
  and outcome, never ids or attributes.

| Event | Effect |
|---|---|
| INITIAL_PURCHASE, RENEWAL, PRODUCT_CHANGE, UNCANCELLATION, NON_RENEWING_PURCHASE, SUBSCRIPTION_EXTENDED | `plus_until = expiration_at_ms` |
| CANCELLATION | same: Plus runs to the expiration (a refund sets it to now) |
| EXPIRATION | `plus_until` and `plus_source` set to null (skipped if a later renewal already moved the date) |
| BILLING_ISSUE | ignored: grace period keeps the current `plus_until` |
| TRANSFER, TEST, anything else | acknowledged, no change |

`plus_source` from `event.store`: APP_STORE, MAC_APP_STORE: `app_store`;
PLAY_STORE: `play_store`; TEST_STORE, PROMOTIONAL: `promo`. Other stores are
ignored.

Deploy (owner):

1. Pick a secret and set it:

   ```sh
   supabase secrets set RC_WEBHOOK_SECRET="$(openssl rand -hex 32)"
   ```

2. `supabase functions deploy revenuecat-webhook --no-verify-jwt`
3. RevenueCat, Project settings, Integrations, Webhooks, add:
   URL `https://<ref>.supabase.co/functions/v1/revenuecat-webhook`,
   Authorization header value `Bearer <the RC_WEBHOOK_SECRET value>`,
   all events, production and sandbox.
4. Press "Send test event": the function answers 200 (`ignored: test`).

Test: `cd supabase/functions/revenuecat-webhook && deno test`.

Promo grants: set `plus_source = 'promo'` and a `plus_until` by hand.

## plus-sync (Plus for the partner after pairing or a restore)

The webhook only hears store events. Pairing again after buying, the
partner opening the app and a restore send none, so a new partnership's
`plus_until` stayed empty (issue #2). The app calls `plus-sync` whenever it
joins a partnership (also at every launch) and after a restore. The function
asks RevenueCat (API v2, `active_entitlements`) for both partners and moves
`plus_until` forward to the later end. It never clears Plus; expiry and
refunds stay with the webhook. A failed lookup counts as "nothing found".

### Deploy (owner)

1. RevenueCat, Project settings, API keys: a v2 secret key with
   **Customer information: Read only** and everything else at No access.
2. Set the secrets (the project id is in the dashboard URL after
   `/projects/`):

   ```sh
   supabase secrets set REVENUECAT_SECRET_KEY=sk_...
   supabase secrets set REVENUECAT_PROJECT_ID=...
   ```

3. Deploy with the platform JWT check on (the default):

   ```sh
   supabase functions deploy plus-sync
   ```

Without the secrets it answers 503 and the app carries on unchanged.

## purge-spaces (erase abandoned spaces)

The privacy policy promises that a space with no account left (someone used
Oboje alone and deleted their account, or both partners deleted theirs) has
its data and photos erased within 30 days.

How it works:

1. `delete_account()` archives the user's spaces (`partnerships.status =
   'archived'`, `archived_at` set). The member uuids stay in the row but no
   longer exist in `auth.users`.
2. Once a day (03:17 UTC, `pg_cron` + `pg_net`) this function calls
   `orphaned_space_ids()`: archived for more than 30 days, no member left in
   `auth.users`, nobody has it as `profiles.current_partnership_id`. Spaces
   archived by a disconnect or "start fresh" still have living members and
   are never touched. At most 50 spaces per run.
3. For each space it removes the files listed in `attachments.storage_path`
   from the private `attachments` bucket (Storage API, 500 paths per call;
   SQL cannot delete `storage.objects`), then calls `purge_space(id)`, which
   re-checks the orphan condition, deletes all rows of the space and finally
   the partnership. If a file removal or the purge fails, the space is
   skipped and retried the next day (the rows with the paths are only
   deleted after the files). The response is `{"purged": n, "failed": n}`.

Files in the bucket that have no `attachments` row (for example an upload
that never got its row) are not found by this and stay.

### Deploy (owner)

1. Apply the migration (`supabase db push`,
   `20261130000100_purge_orphaned_spaces.sql`).
2. Deploy. It uses the same `PUSH_CRON_SECRET` as notify-partner:

   ```sh
   supabase functions deploy purge-spaces --no-verify-jwt
   ```

3. Schedule it once, in the SQL editor:

   ```sql
   select public.schedule_purge_spaces(
     'https://<project-ref>.supabase.co/functions/v1/purge-spaces',
     '<same value as PUSH_CRON_SECRET>');
   ```

Tests: `deno test functions/purge-spaces`.

## go (one bio link per social network)

`https://<project>.supabase.co/functions/v1/go/instagram` (also `tiktok`,
`youtube`; `?c=<token>` for a second link on one network). Android goes to
the Play Store with `referrer=utm_source=<network>&utm_medium=bio&...`,
which the app reads on first launch (`InstallAttribution`) and sends to
Pulse as `install.attributed`; afterwards `session.resolved`, pairing and
Plus signals carry `installSource`. iOS and desktop go to the App Store
campaign link (`ct=<network>`), reported in App Store Connect under App
Analytics, Sources, Campaigns. Stores nothing, logs nothing.

### Deploy (owner)

1. App Store Connect, App Analytics, Acquisition, Campaigns, "Generate a
   Campaign Link": copy the `pt` value from the generated link, then
   `supabase secrets set APPSTORE_PROVIDER_TOKEN=<pt>`. Without it the
   links still work, but App Store Connect cannot split installs by `ct`.
2. `supabase functions deploy go --no-verify-jwt`

### Test

`deno test supabase/functions/go/logic_test.ts`
