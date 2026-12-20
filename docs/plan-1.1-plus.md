# Oboje 1.1 — three Plus anchors

Written 2026-12-11 (night run). Goes into `release/1.1.0` (still 1.1.0+15). The owner asked for a big 1.1: two-way phone calendar sync, deeper money tools and a receipt archive with warranty reminders, all Plus, with a premium feel, Pulse events and tests for everything. Price stays the same.

Working mode: Opus plans, reviews and merges; Gemini Neon implements (agy CLI); Claude subagents take over where Gemini's quota runs out.

## 0. Foundation (Opus, directly on `release/1.1.0`, before the packages)

Shared pieces every package needs, done once so the three branches don't collide.

**Drift schema 11 → 12**

| Change | Table | Synced |
|---|---|---|
| `monthly_budget_minor` int nullable, > 0 | `categories` | yes |
| `warranty_until` date nullable (date-only like `occurred_on`: local midnight in Drift, `yyyy-MM-dd` on the wire) | `transactions` | yes |
| new table `phone_calendar_links` | local only | no |

`phone_calendar_links`: `event_id` (PK, Oboje event), `partnership_id`, `calendar_id` (phone calendar), `device_event_id` (the phone's event id; the series id for repeating events), `oboje_fp` (fingerprint of the Oboje fields last written or read), `device_fp` (fingerprint of the phone fields last written or read), `synced_at`.

`RemoteJson` maps the two synced columns (`warranty_until` as `yyyy-MM-dd`, like `occurred_on`). Old 1.0 clients ignore the new keys and only ever send changed columns, so they never clear them.

**Supabase migration** `20261213000100_plus_anchors.sql` (additive, applied to production by Opus):

- `categories.monthly_budget_minor bigint null check (> 0)`
- `transactions.warranty_until date null`
- Functions that copy or rewrite rows (solo spaces, keep space, join kept space) only update `paid_by`/`user1_share_bps` in place, never copy columns, so nothing else changes. Checked.

**Plus**: new `PlusFeature.receipts` (archive + warranties). Category budgets use `PlusFeature.budgets`, trends and export live inside the overview (`PlusFeature.overview`), calendar sync uses `PlusFeature.phoneCalendars`. Paywall benefit texts:

| Feature | New text (en) |
|---|---|
| budgets | List and category budgets |
| overview | Spending overview, trends and CSV export |
| phoneCalendars | Two-way sync with your phone's calendar |
| receipts (new) | Receipt archive and warranty reminders |

**Notification ids.** `ReminderScheduler` cancels every pending notification except check-in ids. New file `core/notifications/notification_ids.dart`: ids `>= 0x7f000000` are reserved for non-event notifications (check-in stays at `0x7ffffe00`; warranty `0x7f000000 + n`, n < 16; budget alerts `0x7f001000 + hash & 0xfff`). Event reminder ids fold into `< 0x7f000000`, and the reminder pass cancels only those.

**Analytics names** for all three packages are added to `analytics_event.dart` in the foundation commit, so each branch only calls them.

## 1. Money (`feat/money-tools`)

### Category budgets

- Categories screen: each expense category row shows its budget and a thin progress bar for this month (spent / budget, colour turns warning at 80 %, over at 100 %). Tapping "Set budget" (row menu) opens a sheet like the monthly limit sheet: amount field, Save, Remove. Plus-gated (`budgets`) with the Plus mark.
- Money tab: under the monthly limit card, a "Category budgets" card shows up to three categories closest to (or over) their limit with progress bars; "See all" opens Categories. Hidden when no category has a budget or Plus is off.
- Add expense: when the chosen category has a budget, the budget preview line also says "Groceries: €120 left this month" (or "€30 over").
- Spend counts expenses of that category in the calendar month (the same rule as the monthly limit: the couple's whole amount, not the shares).
- Alerts at 80 % and 100 %: `CategoryBudgetWatcher` (started with the session, like `HomeWidgetSyncService`) watches this month's spend per budgeted category on every device. When a category is at or over a threshold and this device has not alerted for it this month (`HintStore.claim('cat_budget_<id>_<yyyy-MM>_<80|100>')`), it shows a local notification ("Groceries: 80 % of this month's budget used"). Both partners get it because both devices watch the synced data. The device that sets or lowers a budget claims thresholds that are already crossed, silently (no alert for something the user just did). Only with Plus; a device switch "Budget alerts" in Settings → Notifications (default on). Tap opens Money.

### Trends

On the spending overview screen, a "Trends" section below the donut: bar chart of total spend per month for the last 6 months (toggle 6 / 12), the current month highlighted, a dashed average line, and a caption "€X more than your 6-month average" (or less). Category chips (All + the top 5 categories by spend in the range) filter the bars to one category. Tapping a bar moves the overview to that month. Custom painter (no chart package), bars animate in. Data from a new `WatchMonthlyTotalsUseCase` (one query grouped by month, not one per month).

### CSV export

Overview app bar: share icon → sheet "Export expenses": This month / Last 3 months / This year / Everything, then the system share sheet with `oboje-expenses-<from>-<to>.csv`.

- Columns (localized headers): date (ISO), type, category, title/note, amount (decimal with a dot, no thousands separator), currency, paid by (names), split (e.g. 50/50), fund, receipt (yes/no), warranty until.
- UTF-8 with BOM, comma separator, RFC 4180 quoting; `=`, `+`, `-`, `@` at the start of text cells are prefixed with `'` (CSV injection).
- Built in a pure `CsvExporter` (unit-tested), file in the temp dir, shared with `share_plus`, deleted afterwards.

### Events

`budget.category_set {action: set|changed|cleared}`, `budget.category_alert {threshold: 80|100}`, `trends.viewed {range: 6|12}` (once per overview open), `trends.filtered`, `trends.month_tapped`, `export.started {range}`, `export.finished {range, rows: 0|1-10|11-100|101+, outcome: shared|cancelled|failed}`.

## 2. Receipt archive and warranties (`feat/receipts`)

### Archive

- Entry: a receipt icon with the Plus mark in the Money header (next to the overview icon), and "Receipts" in the overview app bar.
- `ReceiptsScreen`: a "Warranties" strip at the top (expiring within 60 days first, then a "All warranties (n)" row), then every receipt photo (attachments with `parent_type = transaction`, both parent and photo not deleted) as a grid of thumbnails grouped by month (sticky month headers). Filter chips: category (All + used categories) and a month picker. Each tile shows the amount and the date under the photo.
- Tapping a photo opens the existing full-screen photo viewer with a bottom bar: title, amount, date, category, "Open expense" (opens the edit sheet).
- Empty state explains that photos added to expenses or scanned receipts land here.
- Photos not yet downloaded show the existing loading placeholder; offline works with what is cached.

### Warranty

- Add/edit expense sheet: a "Warranty" chip in the chip row (expenses only, Plus mark). Picker: 1 year, 2 years, 3 years (from the expense date), Pick a date, Remove. The chip then reads "Warranty until 12 Dec 2028".
- Reminder: every device schedules a local notification at 09:00 local, 30 days before `warranty_until` (if that moment is past but the date is still ahead, 7 days before; if that is past too, none). The 16 soonest are kept scheduled (iOS allows 64 pending in total). Body: "Warranty for <title> ends on <date>". Tap opens the receipts screen on that expense (`oboje://receipts?transaction=<id>`). Only with Plus.
- `WarrantyReminderScheduler` re-plans when transactions, Plus or the language change, like `WeeklyCheckinScheduler`.
- "All warranties" screen/sheet: active ones sorted by end date, with days left; expired ones greyed at the bottom.

### Events

`receipts.opened {source: money|overview|notification}`, `receipts.filtered {by: category|month}`, `receipts.photo_opened`, `receipts.expense_opened`, `warranty.set {preset: 1y|2y|3y|custom}`, `warranty.cleared`, `warranty.reminder_opened`.

## 3. Phone calendar sync (`feat/calendar-sync`)

Through the calendars on the phone (EventKit / CalendarContract via `device_calendar_plus` 0.12.0): the phone's own accounts carry the events to Google or iCloud. No server, no Google sign-in.

### Settings and first run

Settings → Phone calendars (Plus) gets a second part, "Add Oboje events to my calendar":

1. Switch on → a short sheet explains it: shared events (and your own "just me" events) are added to a calendar you pick; changes go both ways; your partner chooses for their own phone. Continue asks for full calendar access if needed.
2. Calendar picker: writable calendars grouped by account, plus "New calendar 'Oboje'" first. Default: iOS → new Oboje calendar (iCloud, else local); Android → the primary Google calendar if there is one, else new Oboje calendar ("this phone only" caption, since Android local calendars don't reach Google).
3. A row under the switch: "Calendar: Oboje · 14 events · synced 2 min ago", tap to change. Changing the calendar moves the events (delete from the old one, create in the new).
4. Switch off → the events Oboje added are removed from the phone calendar (and a calendar Oboje created is deleted).

Device preference (`DeviceCalendarPrefs` gets `exportEnabled`, `exportCalendarId`, `exportCalendarCreatedByApp`), never synced.

### Push (Oboje → phone)

`PhoneCalendarSyncService` (features/calendar/data), started with the session like `HomeWidgetSyncService`:

- Runs while export is on, Plus is active and calendar access is granted. When Plus lapses it pauses (events stay as they are); signing out, leaving the partnership or switching space removes them.
- Watches the events table for the current partnership. Exported: every non-deleted event except "just me" events of the partner (theirs stay on their phone only), whose last occurrence ends after now − 30 days (repeating ones while the series runs).
- Debounced 2 s. For each exported event: no link → `createEvent` (title, start, end, all-day, location, recurrence rule, `url: oboje://calendar?event=<id>`, description "Oboje", no reminders — Oboje already reminds); link and Oboje fingerprint changed → update. A one-off event uses `updateEvent`; a repeating one (or a change of its repeat rule) is deleted and created again. Deleted or no longer exported → `deleteEvent` / `deleteRecurring(allEvents)` and the link goes.
- Times: timed events use the local instants; an event without an end gets start + 1 h; all-day events pass the local calendar days (end exclusive), from the entity (12:00 UTC storage decoded).
- Repeat mapping: daily → daily; weekly → weekly; everyTwoWeeks → weekly interval 2; monthly → monthly by date; yearly → yearly by date; `repeat_until` → UNTIL.

### Pull (phone → Oboje)

On app start, on resume, after enabling and when the Calendar tab opens (at most every 60 s):

- For each link: `getEvent(device_event_id)` (the series master for repeating events).
- Three-way compare: L = fingerprint at last sync, O = Oboje now, D = phone now.
  - O ≠ L, D = L → push O.
  - D ≠ L, O = L → apply D's changed fields to Oboje through the normal update use case (so it syncs to the partner), then store the new fingerprints.
  - Both changed → **Oboje wins** (it is the shared truth; the partner may have made the change) and is pushed.
- Repeating events: only series-level title, location and time-of-day changes are pulled. Edits or deletions of a single occurrence in the phone are left alone in the phone (Oboje has no per-occurrence exceptions) and are not overwritten unless the Oboje event changes.
- Fields pulled: title, start, end, all-day, location. Never repeat rule, reminder, category, pin or "just me".
- A "just me" event of the partner is never exported, so never pulled. Pulling never changes an event this user may not edit (the same rule as the UI).
- **Deletion in the phone** deletes the Oboje event (for both partners) only when: the target calendar still exists and is readable, the event is gone (`getEvent` null), and fewer than max(3, 20 %) of the linked events vanished in the same pull. Otherwise sync pauses with a notice in Settings ("Oboje events disappeared from <calendar>. Turn sync on again to restore them.") and nothing is deleted in Oboje.
- Missing calendar (deleted in the phone) or lost permission → pause with a notice, never delete.

### Reinstalls and duplicates

On enabling, Oboje scans the target calendar (2 years back and ahead) for events whose `url` starts with `oboje://calendar?event=` and rebuilds the links from them, so a reinstall never duplicates. Events in the Oboje agenda read from phone calendars skip any phone event that is an Oboje export (by that url or a link), so nothing shows twice.

### Permissions and texts

iOS usage strings and Android manifest comment now say Oboje can also add shared events to the calendar the user picks. The privacy policy says the same.

### Events

`phone_calendar.export_toggled {on}`, `phone_calendar.target_chosen {kind: new|existing, account: icloud|google|local|exchange|other}`, `phone_calendar.pushed {created, updated, deleted}` (buckets 0|1-5|6-20|21+, only when something changed, at most once per hour per device), `phone_calendar.pulled {edits, deletes}` (when > 0), `phone_calendar.paused {reason: calendar_missing|mass_delete|permission}`, `phone_calendar.error {stage: create|update|delete|read}`.

### Accepted limitations

- Phone edits reach Oboje when Oboje next runs (no background sync).
- A monthly event on the 29th–31st: Oboje and the phone may skip short months differently.
- If both partners export into the same shared Google calendar, it shows each event twice.

## 4. Release texts (Opus)

- What's new 1.1.0: three new entries first (calendar sync, money tools, receipt archive), then the existing seven. All 8 languages.
- Paywall benefit list: new texts above; `receipts` row added; order phoneCalendars, scan, overview, budgets, receipts, photos, goals, widgets.
- `store/listing/*`: What's New in 1.1 (≤ 500 characters, all 8 languages) and the description lines for the three features.
- `site/privacy`: phone calendar now also writes to the chosen calendar; CSV export is created on the phone and shared only by the user. Site is not published.

## 5. Tests (every package)

- Unit: fingerprints, three-way merge, mass-delete guard, repeat mapping, all-day/timezone mapping (also under `TZ=America/New_York` and `Pacific/Auckland`), CSV exporter (quoting, injection, BOM, decimals), warranty reminder planning (30/7 day rule, 16 soonest, Plus off), category budget watcher thresholds and silent claims, monthly totals query.
- Cubit/widget: settings flow, picker, receipts grid and filters, warranty chip and picker, category budget sheet, trends chart interactions, export sheet.
- Analytics: each event with `Analytics.debugRecorder`.
- Fakes: `FakeDeviceCalendarSource` grows write methods and an in-memory phone calendar.

## Order

1. Foundation on `release/1.1.0` (Opus), migration applied.
2. Neon reviews this plan; fixes folded in.
3. Packages 1 and 2 by Gemini in parallel worktrees; package 3 by a Claude subagent (the riskiest, needs the most care) in its own worktree.
4. Opus reviews each diff, merges, resolves ARB/generated conflicts, regenerates code.
5. Release texts, Neon read-only review of the merged branch, fixes, full checks, simulator walkthrough.

## Review notes (Gemini Neon, 2026-12-11) — these override the sections above

Neon reviewed the plan against the code and the plugin's native sources and found 12 issues. Decisions:

**Calendar sync**

1. **Marker that survives sync.** Android stores `url` in `CUSTOM_APP_URI`, which Google does not sync, and CalDAV/Exchange may drop custom URLs. Every exported event also carries a marker as the last line of its description: `Oboje · oboje://calendar?event=<id>`. Reinstall relinking and agenda de-duplication match on `url` **or** the marker (or a link row by series id, comparing `eventId`, not `instanceId`). Pull keeps the marker line when the user edits the description. Add the `calendar` host to the `oboje` intent-filter in `AndroidManifest.xml` (next to `login-callback`) so tapping the link in a phone calendar opens Oboje.
2. **Cleanup order.** `SessionCubit` wipes the database (`_db.clearAll()`, `clearPartnershipData()`) before it emits signed-out, so the links would be gone before the service reacts. `SessionCubit` calls `PhoneCalendarSyncService.removeAll()` (awaited, time-limited, errors swallowed) before both wipes, like it stops `ReminderScheduler`; `clearPartnershipData()` also clears `phone_calendar_links`.
3. **Deletion in the phone** applies to Oboje only when all hold: the event has not ended yet (a past event that disappears, e.g. pruned by iOS "sync 1 month back", only drops its link); the target calendar still exists; the event is not found by its id **nor** by its marker/url anywhere in the target calendar (iOS can change ids when an event moves); on Android the event is not just moved to another calendar; and fewer than max(3, 20 %) of links vanished in this pull. Each applied deletion shows an in-app snackbar on the next visible frame: "“Dinner” was deleted in your phone calendar · Undo" (Undo restores the event for both partners and re-creates the phone copy). Turning export off deletes a calendar Oboje created only if it is empty after removing Oboje's events.
4. **One queue.** Push and pull run on one serial queue (like `ReminderScheduler._enqueue`), and links are written in the same step as the change, so a pull never triggers a push of the same change. Fingerprints are normalised: timed times as UTC whole seconds, all-day as `yyyy-MM-dd` start + exclusive end, location `''` = `null`, title trimmed, `endsAt ?? start + 1 h` for timed events on the Oboje side. On pull, Oboje's `endsAt` changes only if the phone's end changed relative to the last fingerprint; an all-day exclusive end converts back to the inclusive last day (`null` for a one-day event).
5. **Repeating events.** Series edits use `updateRecurring(..., EventSpan.allEvents)`; recreate only when an event switches between one-off and repeating (or the rule changes in a way `updateRecurring` can't express). `UNTIL`: timed series `UntilEnd(DateTime(y, m, d, 23, 59, 59).toUtc())`, all-day `UntilEnd(DateTime.utc(y, m, d))`. Choose `deleteEvent` vs `deleteRecurring` by `isRecurring`; a recurring master with status `canceled` counts as deleted. Because iOS `getEvent(seriesId)` returns the first occurrence (which may be a detached exception), **repeating events are one-way for edits** (Oboje → phone); from the phone only deleting the whole series comes back (with the same guards).
6. **Plugin model.** `DeviceCalendarInfo` gets `readOnly`, `isPrimary`, `accountType`; `DeviceEvent` gets `eventId`, `url`, `description`. `writeOnly` permission maps to "needs full access" and can be upgraded with `requestPermissions(level: full)`. `createCalendar` failures (`calendarUnavailable`, `readOnly`, iCloud+ custom domains) fall back to the picker with an explanation.
7. **Pull writes** go through `EventsRepository` directly (not the use cases), so they don't send `event.updated`/`event.deleted`, but they keep the same edit rights check.
8. **Discoverability.** The export target calendar is hidden from the read-calendars checklist. A paused sync shows a dismissible banner on the Calendar tab as well as in Settings; the status row has "Sync now".

**Money**

9. **Trends grouping** in Dart, not SQL (`occurred_on` is local midnight; SQL `strftime` would move the 1st of the month into the previous month in UTC+ zones). One range query, grouped by `(year, month)` of the decoded date. Exclude settlements and system categories, like `computeSpendingOverview`.
10. **Budget alerts.** Add `show()` to `NotificationGateway` (and the local and fake gateways), with its own Android channel ("Budgets"). On the watcher's first emission, and whenever a category budget is added or lowered (on any device), thresholds already crossed are claimed silently. When one change crosses both, only the 100 % alert shows (80 % is claimed too). The watcher never asks for permission; the category budget sheet and the Settings switch do. The Settings switch sits outside the push-only part of the notifications section. Notification ids use a stable FNV hash (done in the foundation).
11. **CSV.** Amounts with `currencyDigits(currency)` decimals; the guard also covers `\t`, `\r` and leading spaces; no split column; settlements and system categories excluded; the sheet says "Export transactions" (expenses, income and fund moves, with a type column). Files go to `<temp>/exports/` and are pruned on the next export or app start, not deleted right after the share sheet returns (Android reads them later).
12. **UI wiring.** Category rows open an action sheet (Rename, Set budget, Delete). The overview shows Trends even when the selected month has no spending. The monthly limit sheet links to category budgets. The add-expense preview stays one line: the category's budget when it has one, otherwise the monthly limit.

**Receipts**

13. **Entry** in the Money screen's title actions (next to scan and add), not in the month row; "Receipts" also in the overview's header.
14. **Viewer.** Extract a public `AttachmentViewer` (optional bottom bar, delete optional) from `attachment_thumb.dart`; the grid memoises file futures per attachment so scrolling doesn't start a download storm.
15. **Search.** A search field on the archive filters by note and category name, locally.
16. **Warranty tap.** Payload `oboje://receipts?transaction=<id>&from=warranty`; `NotificationTapRouter` sends `warranty.reminder_opened`. An expense with a warranty but no photo opens its edit sheet (and is listed under Warranties).
17. **Lifecycle.** `WarrantyReminderScheduler` cancels its ids on sign-out, partnership clear and Plus lapse, re-plans on resume (`LifecycleSync.addResumeHook`) and on language change (`main.dart`).

**Accepted**

- A joiner's solo category budget is not carried into the partner's space when matching categories merge (the joiner sets it again).

**Extra events** (added to `analytics_event.dart`): `budget.alerts_toggled {on}`, `trends.range_changed {range}`, `receipts.searched` (once per visit), `phone_calendar.resumed`, `phone_calendar.delete_undone`.

## Outcome (2026-12-11)

All three Plus features are on `release/1.1.0`, version still 1.1.0+15. The price is unchanged.

| Package | Built by | Reviewed by |
|---|---|---|
| Foundation: schema 12, migration `20261213000100_plus_anchors` (applied to production), Plus list, notification id blocks, events, What's new | Opus | Neon (plan critique) |
| Money tools: category budgets and alerts, trends, CSV export | Gemini Neon; extra tests by Claude Sonnet | Opus |
| Receipt archive and warranties | Gemini Neon | Opus |
| Phone calendar sync, both phases | Claude Opus agent (Neon's weekly quota was low) | Opus |
| Store texts and privacy policy | Claude Sonnet | Opus |
| Fixes for Neon's 29-finding review of the merged branch (`fix/review-*`) | Claude Opus (calendar) and Sonnet (money, receipts) | Opus |

**Checks.** `flutter analyze` clean; `flutter test` 2399 passed, 1 skipped; calendar, finance, receipts and database tests also pass under `TZ=America/New_York`, `Pacific/Auckland` and `Europe/Belgrade`; Android debug APK and iOS simulator builds succeed. A simulator walkthrough on the store demo with Plus (`STORE_DEMO_PLUS=true`, new) covered the paywall list, receipts and warranties, the overview with trends, the export sheet, category budgets, the Money card, the phone-calendar explainer and picker, and What's new.

**Found in the walkthrough and fixed.** The who-paid bar and the category share bars on the overview had zero height (invisible since they were added). The trends average counted months before the couple's first expense. The warranty chip was cut off at the edge of the chip row, and "731 days left" now reads "2 years left".

**Accepted limitations**

- Edits to a repeating event made in the phone stay in the phone; only deleting the whole series comes back. If a copy loses its marker, Oboje writes its own version of the series back.
- Copies are created without alerts; iOS may add the calendar's default alert.
- Copies of events that ended over 30 days ago stay in the phone, no longer synced; they are removed on turn-off, sign-out or a change of space.

**Not verified (needs real devices)**

- Phone calendar sync against real iCloud, Google, Exchange and local calendars, including moving a copy between calendars on Android, and the "deleted in your phone calendar" Undo.
- The real share sheet for CSV export (the demo uses a fake sharer); opening the CSV in Numbers, Excel and Google Sheets.
- Budget and warranty notifications on a device, and that a fresh sign-in sends no budget alerts.
- The phone-calendar Settings status in the demo shows "0 events", because the demo does not start background services.

## Follow-up (2026-12-13)

The owner left the open decisions to Opus.

- **Sentry.** Every unresolved issue in the `oboje` project was handled; the `flutter` project there belongs to another app and was left alone.
  - OBOJE-9, A, C (515 events, live 1.0.1): the materializer only caught a bare `SqliteException`, but the app's database runs in a background isolate, so the unique violation arrived as `DriftRemoteException`. The duplicate occurrence crashed on every launch and the rule never moved on. Fixed with `core/db/sqlite_errors.dart`. A pulled occurrence also replaces a local copy under an older random id. Tests run on a real background-isolate database, since the in-memory one hid this.
  - OBOJE-8, D: offline and 504 pulls escaped as unhandled errors. Pulls from start, the poll timer and resume are now logged and retried. A failed first pull no longer leaves the engine without its live subscription.
  - OBOJE-5, 7: sign-out and account deletion emitted after their cubit closed.
  - All of these are resolved in the next release, so Sentry reopens them if they come back.
  - OBOJE-3 (an old build's second connection) and OBOJE-1 (test event): resolved.
  - Two app hangs, a watchdog kill and an ANR (one or two events each, dev builds): archived until they spike.
- **Portuguese is Brazilian** throughout, matching the store listing. 55 strings in European Portuguese were converted.
- **Native pass** on the 245 new strings in de, fr, es, it and tr (114 fixes), and in hr by Opus.
- **iOS permission prompts** now come from `InfoPlist.strings` in all 8 languages.
- **Store listings** no longer mention a spending widget.
- **Site privacy page published** (11 December text) from this branch. It was the only page that differed from the live site.
- **Home tests** failed every Sunday and Monday, because the weekly check-in card pushed the rest of Home off screen. The test store now starts with the week done.
- **Not changed:** the README size limits (Neon's item 30, refactor only).

