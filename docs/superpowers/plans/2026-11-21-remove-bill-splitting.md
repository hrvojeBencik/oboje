# Remove Bill Splitting Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Remove every trace of owing, balance and settling up from Oboje, and lead Home, Money and the widget with what was spent together this month.

**Architecture:** UI and domain code for the running balance and settle-up are deleted; the Drift/Supabase schema is untouched (`paid_by`, `user1_share_bps`, `settlement` rows stay and sync as before). Settlement rows are filtered out of everything the app shows. `MonthSummary` gains an expense count and becomes the source for the Home hero and the widget.

**Tech Stack:** Flutter, flutter_bloc, Drift, freezed, injectable, home_widget (Kotlin RemoteViews, SwiftUI WidgetKit), ARB l10n (en, hr, de, es, fr, it, pt, tr + pt-BR if present).

**Spec:** `docs/superpowers/specs/2026-11-21-remove-bill-splitting-design.md`

## Global Constraints

- No Drift schema version bump, no Supabase migration, no edge-function change.
- New rows keep writing `user1ShareBps: 5000`; `paidBy` stays user-chosen (me / partner / shared).
- No string anywhere (app, widgets, store, site) says owe, owes, balance between partners, split, settle.
- Every new l10n key exists in all ARB files; `flutter gen-l10n` runs clean.
- After code generation changes: `dart run build_runner build --delete-conflicting-outputs`.
- `flutter analyze` clean and `flutter test` green at the end of every task.

## Review Focus

- A partnership whose history contains settlement rows (the owner's own data): lists, month totals, overview and activity show none of them. → Task 1 test.
- A month with only income or fund deposits: hero reads €0,00 and "0 expenses", not a crash or a blank card. → Task 2 test.
- Old 1.0 widget snapshot (has `balance`, no `spend`) still on disk before the app rewrites it: native widgets show the next date and no stale "owes you". → Task 4 native fallback.
- Month rollover while the app is closed: widget names the month its total belongs to. → Task 4 snapshot test.
- `oboje://settle` links already sent by the server or partner on 1.0: still open the Money tab. → Task 5 keeps the parser case; existing parser test stays.

---

### Task 1: Month summary count and hidden settlements

**Files:**
- Modify: `lib/features/finance/domain/entities/month_summary.dart`
- Modify: `lib/features/finance/data/repositories/drift_finance_repository.dart` (`_summarize`)
- Modify: `lib/features/finance/domain/usecases/watch_transactions_use_case.dart`
- Modify (if they surface settlements): `lib/features/home/data/drift_partner_activity_repository.dart`
- Test: `test/features/finance/data/repositories/drift_finance_repository_test.dart`, `test/features/finance/domain/usecases/watch_transactions_use_case_test.dart` (create if absent)

**Interfaces:**
- Produces: `MonthSummary({required DateTime month, required int spend, required int income, required int expenseCount})`; `WatchTransactionsUseCase` streams never contain `TransactionType.settlement`.

- [ ] **Step 1: Failing tests** — `watchMonthSummary counts expenses` (2 expenses + 1 settlement + 1 income → `expenseCount == 2`, `spend` = sum of the 2); `watch transactions hides settlements` (seed 1 expense + 1 settlement → stream emits only the expense).
- [ ] **Step 2: Run** `flutter test test/features/finance` → both fail.
- [ ] **Step 3: Implement** the field (regenerate freezed), count in `_summarize`, filter in the use case; activity repository excludes settlements if it reads them.
- [ ] **Step 4: Run** `flutter test` → green.
- [ ] **Step 5: Commit** `feat(finance): month expense count; hide settlements`.

### Task 2: Home leads with spend

**Files:**
- Modify: `lib/features/home/domain/home_data.dart` (`RunningBalance balance` → `MonthSummary monthSpend`)
- Modify: `lib/features/home/presentation/bloc/home_cubit.dart` (drop `WatchRunningBalanceUseCase`, `SettleUpUseCase`, `settleUp`; add `WatchMonthSummaryUseCase` for the current month)
- Create: `lib/features/home/presentation/widgets/home_spend_hero.dart` (replaces `home_balance_hero.dart`, deleted)
- Modify: `lib/features/home/presentation/widgets/home_body.dart`
- Modify: all ARB files: add `homeSpentTogether` ("Spent together in {month}"), `homeExpenseCount` (plural: "{count} expense" / "{count} expenses")
- Test: `test/features/home/presentation/bloc/home_cubit_test.dart`, `test/features/home/presentation/widgets/home_spend_hero_test.dart`

**Interfaces:**
- Consumes: `MonthSummary.expenseCount` (Task 1).
- Produces: `HomeSpendHero({Key? key, required MonthSummary summary, required String currency})`, key `Key('homeSpendHero')`; tap switches the shell to the Money tab (same mechanism the Home lists strip uses to switch tabs).

- [ ] **Step 1: Failing tests** — cubit: `HomeData.monthSpend` equals the summary stream's value; hero: renders "Spent together in November", the formatted spend and "2 expenses"; with `spend: 0, expenseCount: 0` renders "€0,00" and "0 expenses".
- [ ] **Step 2: Run** → fail.
- [ ] **Step 3: Implement**; hero uses the existing `hero` surface tokens and the amount roll-in of `AppBalanceHero` (same look, new content). Month name from `DateFormat('LLLL', locale)`.
- [ ] **Step 4: Run** `flutter test` → green.
- [ ] **Step 5: Commit** `feat(home): spent-together hero replaces balance`.

### Task 3: Money tab without balance

**Files:**
- Modify: `lib/features/finance/presentation/widgets/finance_header.dart` (remove `AppBalanceHero` + settle sheet; month row and spend lead)
- Modify: `lib/features/finance/presentation/bloc/finance_cubit.dart`, `finance_state.dart` (drop `balance`, `settleUp`, `WatchRunningBalanceUseCase`, `SettleUpUseCase`)
- Test: `test/features/finance/presentation/bloc/finance_cubit_test.dart`, finance header/screen widget tests

- [ ] **Step 1: Failing test** — Money screen widget test: no `AppBalanceHero`, no text "Settle up"; spend total still shown.
- [ ] **Step 2: Run** → fail.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** `flutter test` → green.
- [ ] **Step 5: Commit** `feat(finance): drop balance and settle up from Money`.

### Task 4: Widget shows month spend

**Files:**
- Modify: `lib/features/widgets/domain/widget_snapshot.dart` (`WidgetInput.balance` → `monthSpend` + `month`; JSON `balance` → `spend: {text}`), `lib/features/widgets/data/home_widget_sync_service.dart` (watch `WatchMonthSummaryUseCase(currentMonth)` instead of running balance; resubscribe when the month changes on resume)
- Modify: ARB: add `widgetSpentTogether` ("{amount} spent together in {month}"); remove `widgetBalanceOwesYou`, `widgetBalanceYouOwe`, `widgetAllSquare`
- Modify: `android/.../WidgetSnapshot.kt` (`spendText`; ignore old `balance`), `BalanceWidgetProvider.kt`, `res/layout/widget_balance_preview.xml`, `res/values*/strings.xml` (name "This month and next date", description "What you spent together, and your next shared date.", preview "€1.240,50 spent together in November"; hr: "Ovaj mjesec i sljedeći datum", "Što ste zajedno potrošili i vaš sljedeći zajednički datum.", "1.240,50 € zajedno potrošeno u studenom")
- Modify: `ios/ObojeWidgets/Snapshot.swift` (`spend` replaces `balance`, optional), `BalanceWidget.swift` (display name/description as Android en)
- Test: `test/features/widgets/widget_snapshot_test.dart`, `home_widget_sync_service_test.dart`

- [ ] **Step 1: Failing tests** — snapshot: `spend.text == '€1.240,50 spent together in November'` (en, EUR, 124050 minor, November); hr variant; no `balance` key; locked/unpaired snapshots carry `spend: null`. Sync service emits a snapshot once lists, events and month summary have arrived.
- [ ] **Step 2: Run** → fail.
- [ ] **Step 3: Implement** Dart, then Kotlin/Swift; a snapshot without `spend` renders only the next-date line with the divider hidden (Android) / omitted (iOS).
- [ ] **Step 4: Run** `flutter test`; `flutter build apk --debug` and `flutter build ios --simulator --debug` succeed.
- [ ] **Step 5: Commit** `feat(widgets): month spend replaces balance`.

### Task 5: Delete the dead splitting code

**Files:**
- Delete: `lib/features/finance/presentation/widgets/settle_up_sheet.dart`, `settle_up_success_mark.dart`, `lib/shared/widgets/app_balance_hero.dart`, `lib/features/finance/domain/usecases/settle_up_use_case.dart`, `watch_running_balance_use_case.dart` and their tests
- Modify: `lib/features/finance/domain/balance.dart` (delete; move `evenSplitBps` to `entities/transaction.dart` if still referenced), `domain/repositories/finance_repository.dart` + Drift impl (remove `watchRunningBalance`, `settleUp`), `lib/shared/debug/component_gallery_screen.dart`, `lib/features/settings/presentation/widgets/settings_notifications_section.dart` (remove the Settle up switch; `NotificationPrefs.settle` stays for the server row), `lib/features/store_demo/store_demo_seeder.dart` (no settlement rows), `lib/features/shortcuts/domain/app_action.dart` doc comment
- Modify: ARB files: remove `settleUp*`, `balanceOwesYou`, `balanceYouOwe`, `balanceAllSquare`, `balanceSince`, `settleBreakdown*`, `notifSettle` and any key left unused (check with grep)
- Keep: `deep_link_parser.dart` `settle` case (opens Money)

- [ ] **Step 1: Verify** `grep -rnE "settleUp|RunningBalance|owedToUser1|splitShares|AppBalanceHero|balanceOwes|notifSettle" lib test` returns nothing after deletion.
- [ ] **Step 2: Run** `flutter gen-l10n`, build_runner, `flutter analyze`, `flutter test` → green.
- [ ] **Step 3: Commit** `refactor(finance): remove settle-up and running balance`.

### Task 6: Store, captions and site copy

**Files:**
- Modify: `store/listing/{en,hr,de,es,fr,it,pt,tr}.md` (money paragraph: "Log what you spend together, pick a category and note who paid. See where your money goes each month, add recurring expenses like rent or subscriptions, and attach a photo of the receipt."; widgets line: "keep this month's spending or your shopping list on your home screen"), keywords drop `split,bills` (refill to the same character budget with `budget,couples` or the language's equivalent, within each store's limit), `store/listing/common.md` if it repeats them
- Modify: `store/screenshots/captions.json` `money` per locale (en: ["Spend together", "Every expense in one place"])
- Modify: `site/index.html` lead ("shopping lists, shared expenses, savings goals…") and Money card ("Log expenses together, see where the money goes and save towards shared goals.")
- Check: `marketing/video-01/scripts/common.py` text; update if it says split/owe/settle

- [ ] **Step 1: Verify** `grep -rniE "split|owe[s ]|settle|who owes" store/listing store/screenshots/captions.json site/index.html marketing/video-01/scripts` returns nothing relevant.
- [ ] **Step 2: Check** every keyword field stays within its limit stated in the listing table.
- [ ] **Step 3: Commit** `docs(store): drop bill splitting from listings and site`.

### Final verification

- [ ] `flutter analyze` clean, `flutter test` green, Android debug + iOS simulator builds succeed.
- [ ] Demo app on the emulator: Home hero, Money tab, add expense (payer picker present), widget picker preview.
- [ ] Push `release/1.1.0`.
