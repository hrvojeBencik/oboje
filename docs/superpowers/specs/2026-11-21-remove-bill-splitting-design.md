# Remove bill splitting — design

Approved 2026-11-21. Release 1.1.0 (`release/1.1.0`).

## Intent

The owner and partner do not split bills and do not care who owes whom.
Oboje's money side becomes "log expenses together": what was spent, on
what, and who paid, with no running balance, no shares and no settling up.

## Goals

- No surface in the app mentions owing, balance between partners, split
  shares or settling up.
- Expenses keep "who paid" (me / partner / shared) as plain information;
  the spending overview keeps its "Who paid" breakdown.
- Home, the Money tab and the home-screen widget lead with what was spent
  together this month instead of the balance.
- Store listings (9 languages), keywords, screenshot captions and the
  website stop advertising splitting.

## Non-goals

- No database or server schema change. `user1_share_bps`, `paid_by` and
  the `settlement` transaction type stay in Drift and Supabase.
- No deletion of existing data.
- No opt-in toggle to bring splitting back.

## Anti-goals

- Breaking sync for a phone still on 1.0 (it may still write settlements
  or shares; they must round-trip untouched).
- Leaving dead balance code that still runs (streams, notifications).

## Approaches

1. **Remove from the app, keep the schema (chosen).** UI, use cases,
   streams, notifications and copy go; columns stay; settlement rows are
   filtered out of every list and total. Safe for sync and older installs.
2. Also drop columns / the settlement type with a migration. Risky for
   sync and older clients, no visible benefit. Rejected.
3. Hide behind a setting. Contradicts "remove completely". Rejected.

## Design

- **Home:** the balance hero and Settle up become a "Spent together in
  {month}" hero: month spend total and expense count; tap opens Money.
- **Money tab:** balance hero and settle-up sheet removed; month caption,
  arrows and spend total lead the screen.
- **Add/edit expense and recurring rules:** payer picker stays; any split
  share control is removed. New rows keep writing the even-split default
  so the column stays valid.
- **Settlements:** hidden from transaction lists, month totals, overview,
  activity and search. Never created anymore.
- **Removed:** settle-up sheet, balance-by-month breakdown, running
  balance use case/stream, "Settle up" notification setting and the
  settle-up push, related l10n strings.
- **Widget:** "Balance and next date" becomes "This month and next date":
  "{amount} spent together" plus the next date. Snapshot `balance` field is
  replaced by `spend`; native widgets updated on Android and iOS.
- **Copy:** listing texts, keywords, captions and `site/index.html`
  rewritten without splitting. Screenshots re-captured afterwards
  (separate step).

## Left to the builder

Exact widget/hero wording per language, file-level removal order, and
which tests are deleted vs rewritten.
