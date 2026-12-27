# Oboje

**Productivity for two: shared lists, money and calendar.** One app for two people, kept in sync on both phones and
fully usable offline. Flutter for iOS and Android, Supabase backend, 8 languages.

[oboje.app](https://oboje.app/) · launching on the App Store and Google Play

<p>
  <img src="store/screens/en/01-home.png" width="160" alt="Home">
  <img src="store/screens/en/04-money.png" width="160" alt="Shared expenses">
  <img src="store/screens/en/02-list.png" width="160" alt="Shared list">
  <img src="store/screens/en/07-calendar.png" width="160" alt="Shared calendar">
  <img src="store/screens/en/08-goal.png" width="160" alt="Savings goal">
</p>

## What it does

- **Lists**: simple and detailed lists with photos, templates, a full-screen shopping mode, and who ticked what.
  Marking a detailed item as bought can log the expense in one tap, so a renovation plan and its budget stay together.
- **Money**: shared expenses with categories, savings goals, recurring payments and subscriptions, and a monthly
  spending overview.
- **Calendar**: a shared agenda with pinned countdowns and reminders.
- **Together**: pairing by code, partner push notifications ("Ana added 4 items to Groceries"), an iOS home screen
  widget, and Oboje Plus, one subscription that covers both partners.

## Engineering highlights

- **About 75k lines of Dart in 558 files, 209 test files.** CI runs code generation, a format check,
  `flutter analyze` and the full test suite on every push.
- **Local-first sync.** The UI only ever reads and writes a local Drift (SQLite) database. See below.
- **Postgres with row-level security on every table.** 22 SQL migrations in `supabase/migrations/` define the
  schema, the RLS policies (a user can only reach rows of their own partnership) and the Postgres functions.
- **Five Deno edge functions with unit tests**: Sign in with Apple token handling, the RevenueCat webhook,
  Plus re-sync after re-pairing, cleanup of orphaned data, and partner push notifications.
- **Push without slowing writes.** Database triggers queue changes in a `push_outbox` table; `pg_cron` runs a
  function every minute that groups bursts into one notification, respects each partner's preferences and quiet
  hours in their time zone, and sends through FCM. Details in [`supabase/functions/README.md`](supabase/functions/README.md).
- **Clean Architecture per feature** with BLoC/Cubit, `get_it` + `injectable`, `auto_route` and `freezed`,
  plus a shared `App*` component library and design tokens.

## How sync works

```
 UI ──reads/writes──▶ Drift (SQLite) ──outbox row──▶ SyncEngine ──▶ Supabase (Postgres + RLS)
  ▲                         ▲                                            │
  └──── streams ────────────┴──── applyRemote ◀── Realtime channel ◀─────┤
                                              ◀── 60 s pull (safety net) ┘
```

1. Every write lands in Drift first, together with an outbox row, so the UI updates instantly and works offline.
2. `SyncEngine` ([`lib/core/sync/`](lib/core/sync/)) drains the outbox to Supabase with exponential backoff.
   Rows that keep failing or that the server rejects are dead-lettered instead of blocking the queue.
3. Remote changes arrive through one Realtime channel per table, managed by `RealtimeChannelManager` with
   automatic reconnect.
4. A pull every 60 seconds, filtered by `updated_at`, heals anything the socket missed during a reconnect. It
   costs one no-op query per table when nothing changed.
5. Conflicts resolve last-write-wins on a server-stamped `updated_at`, which a database trigger sets.

The remote side sits behind a `RemoteStore` interface with an in-memory fake, so the engine and every feature
are tested without a network.

## Requirements

- Flutter 3.47.x (CI pins `3.47.2`) with a matching Dart SDK (`^3.13.2`, see `pubspec.yaml`)
- Supabase CLI (for migrations against your own project)
- iOS: Xcode + CocoaPods. Android: Android Studio / SDK.

## Setup

1. Install packages:
   ```bash
   flutter pub get
   ```
2. Create your local env file from the example and fill in real values:
   ```bash
   cp env/dev.example.json env/dev.json
   ```
   `env/dev.json` holds `SUPABASE_URL`, `SUPABASE_ANON_KEY`, and the Google
   OAuth client ids (`GOOGLE_WEB_CLIENT_ID`, `GOOGLE_IOS_CLIENT_ID`); see
   `lib/core/config/app_config.dart` for how each key is read. This file is
   git-ignored; never commit it.
3. Link and migrate your Supabase project:
   ```bash
   supabase link --project-ref <your-project-ref>
   supabase db push
   ```
   This applies everything in `supabase/migrations/` (schema, RLS, Postgres
   functions, and later fixes) to your project.
4. In the Supabase dashboard:
   - **Authentication → Providers**: enable Google and Apple, and turn
     **Confirm email** on for the email/password provider.
   - **Authentication → URL Configuration**: add the redirect URL
     `oboje://login-callback/` (also declared in `AppConfig.oauthRedirect`).
   - Configure the Google and Apple provider credentials from their
     respective developer consoles (Google Cloud Console OAuth client,
     Sign in with Apple) — this is a manual, per-project step.

## Run

```bash
flutter run --dart-define-from-file=env/dev.json
```

The app asserts `AppConfig.isConfigured` on startup and will fail fast if
run without `--dart-define-from-file`.

## Test

```bash
flutter test --exclude-tags integration --timeout 60s
```

`test/integration/` contains a test tagged `integration` that runs against
a **real** Supabase project (not a local emulator) using a pre-existing
test account with an active partnership. It's excluded from the default
run; execute it explicitly when you need it:

```bash
flutter test test/integration --dart-define-from-file=env/dev.json \
  --dart-define=SUPABASE_TEST_EMAIL=... \
  --dart-define=SUPABASE_TEST_PASSWORD=...
```

CI (`.github/workflows/ci.yml`) runs `pub get`, `gen-l10n`, `build_runner`,
`dart format --set-exit-if-changed`, `flutter analyze`, and
`flutter test --exclude-tags integration` against a placeholder
`env/dev.json` it writes itself.

## Code generation

Two generators must be re-run after touching their inputs:

```bash
flutter gen-l10n                                          # lib/core/l10n/*.arb -> AppLocalizations
dart run build_runner build --delete-conflicting-outputs  # freezed, injectable, drift, json_serializable
```

Run both before `flutter run`/`flutter test` on a fresh checkout.

## Architecture map

```
lib/
├── core/               # cross-feature infrastructure
│   ├── config/         # AppConfig (--dart-define values)
│   ├── db/              # Drift database, tables, DAOs
│   ├── di/              # get_it + injectable wiring
│   ├── events/           # in-app event bus (e.g. ItemPurchased)
│   ├── l10n/             # ARB source files
│   ├── notifications/    # flutter_local_notifications gateway + tap routing
│   ├── router/           # auto_route configuration
│   ├── session/          # cross-feature session helpers
│   ├── sync/             # outbox, SyncEngine, RealtimeChannelManager, remote stores
│   ├── testing/          # fakes shared across feature tests (Environment.test)
│   ├── theme/            # AppColors / AppSizes / AppTextStyles tokens
│   └── util/
├── shared/widgets/      # reusable `App*` component library
└── features/            # one Clean Architecture slice each (domain/data/presentation):
    ├── auth/             # sign in (Apple, Google, email/password)
    ├── pairing/          # connection-code pairing, disconnect/archive
    ├── profile/          # display name, avatar
    ├── session/          # SessionCubit: bootstraps auth + partnership state
    ├── lists/            # simple/complex lists, items, images
    ├── attachments/      # image capture/upload for list items
    ├── finance/          # expenses, categories, savings goals (funds), recurring rules, spending overview
    ├── calendar/         # agenda, pinned countdowns
    ├── home/             # dashboard combining the above
    ├── plus/             # Oboje Plus paywall (RevenueCat), shared by both partners
    ├── push/             # FCM token registration, notification preferences
    ├── widgets/          # home screen widget data (iOS WidgetKit target in ios/ObojeWidgets)
    ├── shortcuts/        # app shortcuts
    └── settings/         # partner/account management
```

Each feature follows domain (entities, repository interfaces, use cases) →
data (Drift-backed repository implementations) → presentation (Cubits +
`@RoutePage()` screens + widgets), mirrored under `test/features/<name>`.

## Release builds

```bash
flutter build ipa --export-method app-store --dart-define-from-file=env/prod.json
flutter build appbundle --dart-define-from-file=env/prod.json
```

Copy `env/prod.example.json` to `env/prod.json` (git-ignored, same shape as
`dev.json`) and fill in production Supabase/OAuth values plus `SENTRY_DSN`
if error reporting is enabled for the build. Android release signing reads
`android/key.properties` when present (see that file's example/comments in
`android/app/build.gradle.kts`) and falls back to the debug signing config
otherwise — fine for internal testing, not for a store submission.

## Conventions

- Clean Architecture per feature + BLoC/Cubit for state, `get_it` +
  `injectable` for DI, `auto_route` for navigation, `freezed` for entities
  and states, Drift for local persistence.
- Size limits enforced by review: screens (`@RoutePage()`) ≤ 80 lines,
  other widgets ≤ 100 lines, any single `build()` ≤ 50 lines.
- No `Colors.*` outside the theme files — use `AppColors`/`AppSizes`/`AppTextStyles`.
- Every user-facing string goes through `AppLocalizations` (ARB files), no
  hardcoded copy.
- Never call `.watch().first` on a Drift stream (drops updates after the
  first emission); tests use `tester.runAsync` around real DB writes and
  dispose the widget tree.
- Tests for `core/testing` fakes and `Environment.test` give BLoC/widget
  tests fast, deterministic doubles for auth, partnership, profile,
  notifications, photo picking, and attachment storage instead of hitting
  Supabase.

## Known limitations

- Disconnecting a partnership archives its data (read-only, per the spec),
  but the app does not yet offer a screen to browse an archived
  partnership's lists/finance/calendar — only a caption on the Pairing
  screen noting that the data is preserved.
- Calendar reminders use `flutter_local_notifications`; exact-time delivery
  is not guaranteed on Android depending on OS battery optimizations.
- Automated end-to-end/integration testing has only been exercised on iOS
  Simulator pairs, not physical devices or Android.

## Troubleshooting

- **App asserts on startup / blank config**: you forgot
  `--dart-define-from-file=env/dev.json` (or the file doesn't exist yet —
  see Setup).
- **Realtime updates don't appear on the other device**: check the table
  is present in the `supabase_realtime` publication (see
  `supabase/migrations/20260911000400_profiles_realtime.sql` for an example
  fix) and that RLS allows the read.
- **Sign-in redirect fails**: confirm `oboje://login-callback/` is
  registered both in the Supabase dashboard and in the iOS/Android URL
  scheme configuration.

## License

Copyright 2026 Hrvoje Bencik. All rights reserved. The source is public to show how the app is built;
it is not licensed for reuse.
