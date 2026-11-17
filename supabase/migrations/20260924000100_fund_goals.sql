-- Savings goals. `funds` already carries everything a goal needs:
--   target_amount bigint  -> the goal amount in minor units (null = no goal)
--   deadline      date    -> the optional target date
--   icon          text    -> an icon key or a single emoji (the pot's emoji)
-- so this migration only adds the missing integrity rule. Additive and
-- idempotent. RLS needs no change: the funds policies are row-level and
-- already cover every column.

do $$
begin
  if not exists (
    select 1 from pg_constraint
    where conname = 'funds_target_amount_nonneg'
      and conrelid = 'public.funds'::regclass
  ) then
    alter table public.funds
      add constraint funds_target_amount_nonneg
      check (target_amount is null or target_amount >= 0) not valid;
  end if;
end
$$;
