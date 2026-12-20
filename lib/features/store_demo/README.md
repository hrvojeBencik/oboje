# Store demo mode

An offline, pre-seeded start-up for App Store and Play screenshots. Nothing
else in the app depends on this folder; the only hook is the first lines of
`main()` in `lib/main.dart`.

## Switches (all `--dart-define`, compile-time `const`)

| Define | Meaning |
|---|---|
| `STORE_DEMO=true` | Start in demo mode. Default `false`: the compiler drops the whole branch and this folder from normal and release builds, so it cannot be reached. |
| `STORE_DEMO_SCREEN=<name>` | Open this screen after a 2 s settle delay: `home`, `list`, `shopping`, `money`, `overview`, `expense`, `calendar`, `goal`, `recurring` (subscriptions and bills), `templates` (the new-list sheet with the trip template picked), `paywall`. Empty: the Home tab. |
| `STORE_DEMO_PLUS=true` | The demo couple has Oboje Plus for a year, so the Plus features open instead of the paywall. Default `false`. |
| `FORCE_LOCALE=<code>` | Language, honoured only in demo mode. Empty: the device language. The seeded names follow the same choice. |

## How it isolates itself

- `store_demo_di.dart` builds the dependency graph with the `test`
  environment: an in-memory Drift database, `FakeRemoteStore`, and the fake
  auth, profile and partnership repositories. `Supabase.initialize` is never
  called and no `SupabaseClient` is ever created, so there is no network
  traffic and no real user data is read or written.
- One-time hints, peeks and the onboarding are off (`StoreDemoHintStore`).
- Sentry, notifications, quick actions, deep links and the home-screen
  widgets are not started.

## Content

`store_demo_seeder.dart` writes through the normal DAOs, relative to today:
Ana (signed in) and Luka (partner), EUR; three lists (Groceries, Home
renovation with a 4.000 budget, Trip to Rome); two months of expenses in six
categories with a settle-up last month and a balance of "Luka owes you 42,80";
two funds (Rome trip, 62 % of 1.500; New sofa); four events (Dinner with
parents, Rome pinned, Anniversary yearly, Gym weekly); and Luka's activity
from the last hours. English and Croatian names.

`store_demo_screen.dart` maps a screen name to its route stack;
`store_demo_launcher.dart` waits for the session and opens it.

Capture script and usage: `tool/store_screenshots.sh`, `store/README.md`.
