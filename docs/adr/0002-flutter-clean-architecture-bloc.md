# 0002. Flutter with Clean Architecture slices and BLoC

- Status: accepted (recorded at kickoff; in use since 2026-09-10)
- Date: 2026-12-19

## Context
One owner ships to iOS and Android at once, with native widgets and shortcuts. The code must stay navigable for AI workers that read one feature at a time.

## Decision
Flutter. Each feature is a `domain` / `data` / `presentation` slice; state in BLoC/Cubit; DI with get_it + injectable; navigation with auto_route; entities and states with freezed. Size limits: screens ≤ 80 lines, other widgets ≤ 100, `build()` ≤ 50.

## Options considered
- Two native apps — double the work for one owner.
- React Native — no team experience; Flutter skills already in use.
- Riverpod / Provider — BLoC was already the house style and is easy to test with `bloc_test`.

## Consequences
Code generation (`build_runner`, `gen-l10n`) is part of every build. Native parts (widgets, App Intents) still live in `ios/` and `android/`. Reversing means a rewrite.
