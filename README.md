# Twogether

A local-first Flutter app for couples to share lists, finances, and a calendar, built with Clean Architecture, flutter_bloc, drift, and auto_route.

## Getting started

```bash
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
flutter run --dart-define-from-file=env/dev.json
```

## Layout

`lib/core` holds theme, DI, routing, the drift database, and the sync engine; `lib/shared/widgets` holds the reusable `App*` component library; `lib/features/<name>` holds one Clean Architecture slice (domain/data/presentation) per feature (home, lists, finance, calendar, splash); tests mirror this layout under `test/`.

See the full design and architecture spec at [`../docs/superpowers/specs/2026-09-10-twogether-v1-design.md`](../docs/superpowers/specs/2026-09-10-twogether-v1-design.md).

`flutter test` skips `test/integration/supabase_remote_store_test.dart` (it hits the real Supabase project); run it explicitly with `flutter test test/integration/supabase_remote_store_test.dart --dart-define-from-file=env/dev.json --dart-define=SUPABASE_TEST_EMAIL=... --dart-define=SUPABASE_TEST_PASSWORD=...` for a test account that already has an active partnership.
