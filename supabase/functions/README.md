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

## TODO: revenuecat-webhook (Oboje Plus entitlement)

Not built yet. The client only reads `partnerships.plus_until` and
`partnerships.plus_source` (migration `20260926000100_plus.sql`); nothing in
the app writes them. The webhook should:

1. Verify RevenueCat's `Authorization` header against a shared secret.
2. Map the event's `app_user_id` to a partnership. Identify the buyer with
   their Supabase user id, then look up their current active partnership.
3. On INITIAL_PURCHASE, RENEWAL, PRODUCT_CHANGE, UNCANCELLATION: set
   `plus_until = expiration_at_ms` and `plus_source` (`app_store` for
   APP_STORE, `play_store` for PLAY_STORE). On EXPIRATION: leave `plus_until`
   in the past. Use the service role (bypasses RLS).
4. Bump `updated_at` so the row syncs to both partners through the existing
   `partnerships` realtime stream / pull (the app applies remote rows
   last-write-wins on `updated_at`).
5. Promo grants: set `plus_source = 'promo'` and a `plus_until` by hand.
