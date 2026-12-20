-- Oboje 1.1 Plus anchors: category budgets and warranties.
--
-- * categories.monthly_budget_minor: optional monthly spending budget of a
--   category, in minor units (Oboje Plus). Any member may set it, like the
--   rest of a category (existing RLS).
-- * transactions.warranty_until: last day (inclusive) of the warranty of
--   what an expense bought, a calendar date like occurred_on (Oboje Plus).
--
-- Additive and idempotent. 1.0 clients ignore the new keys and only ever
-- send the columns they changed, so they never clear them. The functions
-- that rewrite rows of a kept or solo space (solo_spaces,
-- keep_space_on_account_delete, join_kept_space, review_fixes) update
-- paid_by / user1_share_bps in place and copy no columns, so they need no
-- change.

alter table public.categories
  add column if not exists monthly_budget_minor bigint null;

do $$
begin
  alter table public.categories
    add constraint categories_monthly_budget_minor_check
    check (monthly_budget_minor is null or monthly_budget_minor > 0);
exception
  when duplicate_object then null;
end;
$$;

alter table public.transactions
  add column if not exists warranty_until date null;
