-- Optional budget for a list, in minor units of the partnership currency.
-- Item prices reuse the existing list_items.estimated_cost column.
-- No RLS change: lists_select / lists_insert / lists_update are row-level
-- and cover every column.
alter table public.lists
  add column if not exists budget_minor bigint
  check (budget_minor is null or budget_minor >= 0);
