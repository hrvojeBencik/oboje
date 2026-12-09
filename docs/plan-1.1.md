# Oboje 1.1 plan

Written 2026-12-09, while 1.0.0 (build 13) waits for App Review and is live on Google Play.

Working mode: Claude Opus plans, orchestrates and reviews; Gemini Neon (through the `agy` CLI) implements each item in its own git worktree and branch. Opus reviews every diff, runs analyze and tests, merges, applies migrations and deploys functions.

## Branches

| Branch | Purpose |
|---|---|
| `release/1.0.1` | Patch for the calendar date bugs only (1.0.1+14). Submit once 1.0.0 is approved. |
| `release/1.1.0` | Integration branch for 1.1.0+15: the patch plus everything below. |
| `fix/*`, `feat/*` | One per item, merged into the release branches after review. |

## Scope

| # | Item | Branch | Notes |
|---|---|---|---|
| 1 | **Calendar date bugs**: a picked date saved as another day; "Tomorrow" shown for an event two days away (24-hour blocks instead of calendar days) | `fix/calendar-dates` | Also goes to 1.0.1 |
| 2 | **Monthly spending limit** on Money, with "left this month" while adding an expense | `feat/monthly-budget` | Free. `partnerships.monthly_budget_cents`, RPC `set_partnership_monthly_budget` |
| 3 | **What's new** sheet after each update, and a list in Settings | `feat/whats-new` | Notes live in code per version |
| 4 | **Calendar widgets**: small "Next date", medium/large "Upcoming" | `feat/calendar-widgets` | Plus, like the other widgets |
| 5 | **Smart scan**: receipt photo → total + date on a new expense, photo kept; list photo → items added to that list, photo discarded | `feat/smart-scan` | On-device text recognition (Apple Vision, ML Kit). Plus |
| 6 | **Weekly check-in**: Sunday card and notification, a short look back and ahead | `feat/weekly-checkin` | Local only |
| 7 | **Warmth**: one-tap thank-you with partner push, monthly recap, goal celebrations for both partners | `feat/warmth` | New synced table `thanks`, notify-partner kind `thanks` |
| 8 | **Partner keeps the shared space** when the other deletes their account | `fix/keep-space-on-delete` | Carried over from 1.0 |

Deferred to a later release: integrations (two-way calendar sync, voice assistants adding list items).
Not planned: AI chatbot, relationship coaching, bank sync.

## Decisions

- Scanning runs on the device: no AI provider key exists, it costs nothing per use, works offline, and photos don't leave the phone except receipts, which go to the existing private photo storage. A cloud model can be added later behind the same `TextRecognizer` interface if accuracy on handwriting is not good enough.
- Scanning is an Oboje Plus feature (receipt photos were already Plus). The monthly limit is free.
- The calendar bug fix ships twice: alone as 1.0.1 and inside 1.1.0.
- Success metric for 1.1: weekly active couples (both partners active in the same week), compared a month before and after release.

## Order

1. Wave 1 in parallel: items 1–4.
2. Merge 1 → `release/1.0.1` and `release/1.1.0`; merge 2–4 → `release/1.1.0`.
3. Wave 2 in parallel on top of the merged branch: items 5–8 (6 needs 2's budget data).
4. Apply migrations, deploy notify-partner, bump versions, full analyze and test run, owner tests on devices.
