-- Adds the `settlement` transaction type: a transfer between partners
-- that closes (some of) the month's balance gap, recorded by
-- `FinanceCubit.settleUp` instead of an `expense` (which used to double-
-- count the settled amount as spend). `recurring_rules.type` is
-- untouched — there are no settlement recurring rules.
--
-- The original inline, unnamed `check (type in (...))` on
-- `public.transactions` (20260911000100_schema.sql) was auto-named by
-- Postgres as `transactions_type_check`.
alter table public.transactions drop constraint if exists transactions_type_check;
alter table public.transactions
  add constraint transactions_type_check
  check (type in ('expense', 'income', 'fund_deposit', 'fund_withdrawal', 'settlement'));
