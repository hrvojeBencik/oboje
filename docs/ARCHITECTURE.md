# Architecture

> Filled by `/kickoff` on 2026-12-19, kept current by the orchestrator after L/XL work.
> Code map with folder tree: `README.md` → *Architecture map*.

## Modules
| Module | Path | Responsibility |
|---|---|---|
| Features | `lib/features/<name>/{domain,data,presentation}` | One Clean Architecture slice each: lists, finance, calendar, pairing, auth, profile, session, home, settings, plus, push, widgets, shortcuts, attachments, onboarding, splash, store_demo |
| Local DB | `lib/core/db` | Drift (SQLite) tables, DAOs, converters; the only store the UI reads and writes |
| Sync | `lib/core/sync` | Outbox drain, Realtime channels, 60 s poll, attachment upload |
| Plus | `lib/core/plus` | RevenueCat client, `PlusAccess`, `PlusFeature` gates |
| Analytics | `lib/core/analytics` | Pulse events (`AnalyticsEvent`), session analytics |
| Platform glue | `lib/core/{notifications,links,share,haptics,prefs}` | Local notifications, `oboje://` deep links, share, haptics, preferences |
| App shell | `lib/core/{di,router,theme,l10n,config}` | get_it/injectable, auto_route, design tokens, 8 ARB languages, `AppConfig` from `--dart-define` |
| Shared UI | `lib/shared/widgets` | `App*` component library |
| Native | `ios/`, `android/` | WidgetKit / Glance widgets, App Intents, shortcuts, push entitlements |
| Backend | `supabase/migrations`, `supabase/functions` | Postgres schema + RLS + RPCs; Edge Functions `notify-partner`, `plus-sync`, `revenuecat-webhook`, `apple-auth`, `purge-spaces` |
| Site | `site/`, `wrangler.jsonc` | oboje.app (Cloudflare Worker `oboje-site`): landing, privacy, terms, support |
| Admin dashboard | Separate private repo `oboje-admin` (`admin.oboje.app`) | Private Cloudflare Worker behind Cloudflare Access; reads stats and runs limited admin actions via `service_role`-only `admin_*` RPCs |
| Store tooling | `tool/`, `store/` | Store builds, screenshots, listing text, review account |

## Diagram
```mermaid
flowchart LR
  user([Partner A / B]) --> ui[Presentation: Cubits + screens]
  ui --> repo[Domain use cases + repositories]
  repo --> drift[(Drift SQLite)]
  repo --> outbox[(Outbox)]
  outbox --> sync[SyncEngine]
  sync -->|upsert / update / soft delete| sb[(Supabase Postgres + RLS)]
  sb -->|Realtime + 60 s poll| sync
  sync --> drift
  repo --> storage[(Supabase Storage)]
  sb -->|triggers → push_outbox| notify[notify-partner]
  cron[pg_cron] --> notify
  cron --> purge[purge-spaces]
  notify --> fcm[FCM] --> user
  ui --> rc[RevenueCat SDK]
  rc -->|webhook| rcw[revenuecat-webhook] --> sb
  ui --> plussync[plus-sync] --> sb
  ui --> widgets[Home widgets / Siri / shortcuts]
  ui --> pulse[MightyS Pulse]
  ui --> sentry[Sentry]
```

## Data flow
1. Every write lands in Drift first, then an outbox row (`upsert`, `update` with changed columns only, or soft `delete`).
2. `SyncEngine` drains the outbox to Supabase with backoff; RLS limits every row to the members of its partnership.
3. Changes from the partner arrive via Realtime (one channel per table, auto-reconnect) and a 60 s poll; both write into Drift, and the UI updates from Drift streams.
4. Partner activity: Postgres triggers write `push_outbox`; `pg_cron` calls `notify-partner` every minute, which coalesces bursts into one digest per partner and sends through FCM, respecting prefs and quiet hours.
5. Plus: RevenueCat webhook (and `plus-sync` on demand) sets `partnerships.plus_until`; both partners read it, so one subscription unlocks both phones.
6. Disconnect archives the partnership; spaces with no account left are purged 30 days later by `purge-spaces`.

## External dependencies
- Supabase (Postgres, Auth with Apple/Google/email, Realtime, Storage, Edge Functions, pg_cron).
- Firebase Cloud Messaging (push only; project `oboje-app`).
- RevenueCat (subscriptions, App Store + Play).
- Sentry (crashes; project `oboje`).
- MightyS Pulse (product analytics).
- Cloudflare Workers (site `oboje-site`, private admin dashboard `oboje-admin` behind Cloudflare Access).
- App Store Connect, Google Play Console.
