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

## Outcome (2026-12-10)

All eight items are merged into `release/1.1.0` (1.1.0+15). Item 1 is also on `release/1.0.1` (1.0.1+14). Neither is merged into `main` or submitted to a store.

**Who built what.** Gemini Neon built most of it. When its quota ran out, Claude Sonnet did item 8 and the first parts of items 5, 6 and 7. Opus reviewed, merged and fixed. Gemini then reviewed the merged branch; its findings were fixed in `fix/review-money-scan`, `fix/review-calendar` (Gemini, finished by Opus) and directly on the release branch (Opus).

**Live on production Supabase**

| What | Contents |
|---|---|
| `20261210000100_monthly_budget` | monthly limit column and RPC |
| `20261212000100_keep_space_on_account_delete` | the remaining partner keeps the space |
| `20261212000150_join_kept_space` | a new partner never inherits the former partner's payments |
| `20261212000200_thanks` | `thanks` table, its push, all-day format rule |
| `20261212000300_review_fixes` | the same inheritance rule when a kept space is brought along, stricter `thanks` updates, all-day rule in both directions |
| `notify-partner` version 9 | push for thank-yous |

The site (`site/`) with the new privacy and delete-account texts was published on 2026-12-10.

**Analytics.** Every 1.1 feature sends Pulse events (added after review, `feat/analytics-1.1`): `scan.*`, `budget.monthly_*`, `checkin.*`, `thanks.sent`, `recap.*`, `goal.celebrated`, `widgets.installed`; Plus purchase events carry `feature`. Names and props: `lib/core/analytics/analytics_event.dart`.

**Local database.** Drift schema 8 → 11: monthly limit (9), thanks (10), all-day dates stored at 12:00 UTC so they don't move with the phone's time zone (11).

**Accepted limitations**

- All-day events edited by a 1.0 client in UTC+12 or further east can land a day off.
- ML Kit has no Cyrillic model: on Android, Serbian Cyrillic receipts are read through look-alike letters.
- The "left this month" preview counts a backdated repeating expense once.

**Plus features (added 2026-12-11).** Phone calendar sync, money tools and the receipt archive: plan, review notes and outcome in `docs/plan-1.1-plus.md`. Drift schema 12.

**Before the release**

1. Owner tests on real devices: camera scans of real receipts, widgets, notifications, Plus gating, and the three Plus features (see the "Not verified" list in `docs/plan-1.1-plus.md`).
2. Play Data safety: tick the Analytics purpose for "Device or other IDs".
3. Fill in the EU representative in the privacy policy.
