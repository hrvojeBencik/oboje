-- Couple-level monthly spending limit on `partnerships`.
--
-- Optional amount in the partnership's minor units (cents); `null` means no
-- limit is set. Either partner (or the owner of a solo space) can set,
-- change or clear it through `set_partnership_monthly_budget`. `partnerships`
-- has no UPDATE policy (see 20260911000200_rls.sql), so this is a security
-- definer RPC modelled on `set_partnership_currency`
-- (20260923000100_set_partnership_currency.sql, updated for solo spaces in
-- 20261129000400_solo_spaces.sql).
--
-- `partnerships` is already in `supabase_realtime` with `replica identity
-- full` and a `set_updated_at` trigger (20260911000100_schema.sql), so
-- updates carry the new column to the partner via realtime and pull sync.
--
-- Raise message strings the client maps: 'not_authenticated',
-- 'invalid_budget', 'no_active_partnership'.

alter table public.partnerships
  add column if not exists monthly_budget_cents bigint null
    check (monthly_budget_cents is null or monthly_budget_cents > 0);

create or replace function public.set_partnership_monthly_budget(p_cents bigint)
returns public.partnerships
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_partnership public.partnerships;
begin
  if auth.uid() is null then
    raise exception using message = 'not_authenticated';
  end if;

  if p_cents is not null and p_cents <= 0 then
    raise exception using message = 'invalid_budget';
  end if;

  update public.partnerships
  set monthly_budget_cents = p_cents, updated_at = now()
  where status in ('pending', 'active')
    and (user1_id = auth.uid() or user2_id = auth.uid())
  returning * into v_partnership;

  if not found then
    raise exception using message = 'no_active_partnership';
  end if;

  return v_partnership;
end;
$$;

revoke all on function public.set_partnership_monthly_budget(bigint) from public, anon;
grant execute on function public.set_partnership_monthly_budget(bigint) to authenticated;
