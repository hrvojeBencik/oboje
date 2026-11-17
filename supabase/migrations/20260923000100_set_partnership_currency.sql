-- Either partner can change the couple's currency after pairing.
-- `partnerships` has no UPDATE policy (see 20260911000200_rls.sql), so this
-- is a security definer RPC like the pairing ones in
-- 20260911000300_functions.sql; the caller's identity is checked via
-- auth.uid() inside the body. Existing amounts are not converted.
--
-- Raise message strings the client maps: 'not_authenticated',
-- 'invalid_currency', 'no_active_partnership'.
--
-- Returns the updated row (like create/join_partnership) so the client can
-- mirror it locally at once with the server's updated_at.

create or replace function public.set_partnership_currency(p_currency text)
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

  if p_currency is null or p_currency !~ '^[A-Z]{3}$' then
    raise exception using message = 'invalid_currency';
  end if;

  update public.partnerships
  set currency = p_currency, updated_at = now()
  where status = 'active'
    and (user1_id = auth.uid() or user2_id = auth.uid())
  returning * into v_partnership;

  if not found then
    raise exception using message = 'no_active_partnership';
  end if;

  return v_partnership;
end;
$$;

revoke all on function public.set_partnership_currency(text) from public, anon;
grant execute on function public.set_partnership_currency(text) to authenticated;
