-- Start fresh / disconnect bring back your own space.
--
-- Two flows leave a person without a space while the data they had alone
-- still exists:
--
--   * join_partnership(code, p_bring_data => false) ("Start fresh")
--     archives the joiner's solo space together with its lists,
--     transactions, events, ... and nothing points at it any more.
--   * disconnect_partnership() archives the couple space and clears both
--     profiles; the app then calls create_partnership(), which used to
--     make a brand-new empty space.
--
-- create_partnership() now looks first for the caller's most recent
-- archived solo space (user1_id = caller, user2_id null, status
-- 'archived'; newest archived_at first) and brings it back instead of
-- creating a new one:
--
--   * status -> 'pending', archived_at -> null (it is a solo space again);
--   * a fresh invite code (same alphabet, same unique-retry loop, 20
--     attempts) valid for 24 hours; the old code is not reused;
--   * profiles.current_partnership_id -> the restored space;
--   * default categories are seeded only if the space has no live
--     category (join with bring-data moves the unmatched categories away,
--     and a space can end up with none); existing ones are kept;
--   * the space keeps its own currency; p_currency is ignored in that
--     case;
--   * plus_until / plus_source are cleared. While the space was archived
--     the store webhook and plus-sync only ever updated the couple space
--     (they look at pending/active spaces), so a refund or expiry in
--     that time never reached this row and its old plus_until could
--     grant Plus that no longer exists. plus-sync (the app calls it on
--     launch and whenever a phone joins a space) moves plus_until
--     forward again from the member's real RevenueCat entitlement, and
--     the buyer's phone unlocks Plus locally meanwhile. The Plus that
--     was merged into a couple space on join stays with that archived
--     space.
--
-- Without an archived solo space (new user, the owner of a couple space
-- who disconnects, a user whose only archived space was a couple) the
-- behaviour is exactly the previous one: a new space, default categories,
-- the given currency. 'already_has_partnership' is still checked first.
--
-- Checked against the places that look at pending spaces: the
-- my_active_partnership_ids() write gate and the select policies
-- (my_partnership_ids() includes archived ones, so nothing changes for
-- reads), refresh_invite_code(), join_partnership() (a restored space is
-- a normal pending space), plus-sync / revenuecat-webhook (they pick the
-- caller's pending/active space), purge of orphaned spaces (only
-- archived spaces whose members are gone, so a pending one is never
-- purged; an archived one with a living owner never was).
--
-- Body copied from 20261129000400_solo_spaces.sql; the restore branch is
-- the only addition. Signature, security definer and grants are as before.

create or replace function public.create_partnership(p_currency text)
returns public.partnerships
language plpgsql
security definer
set search_path = public
as $$
declare
  v_partnership public.partnerships;
  v_code text;
  v_alphabet text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  v_attempt int := 0;
  v_i int;
  v_old_id uuid;
begin
  if auth.uid() is null then
    raise exception using message = 'not_authenticated';
  end if;

  if exists (
    select 1 from public.partnerships
    where (user1_id = auth.uid() or user2_id = auth.uid())
      and status in ('pending', 'active')
  ) then
    raise exception using message = 'already_has_partnership';
  end if;

  -- The caller's most recent archived solo space, if any.
  select id into v_old_id
  from public.partnerships
  where user1_id = auth.uid()
    and user2_id is null
    and status = 'archived'
  order by archived_at desc nulls last, created_at desc
  limit 1
  for update;

  loop
    v_attempt := v_attempt + 1;
    v_code := '';
    for v_i in 1..6 loop
      v_code := v_code || substr(v_alphabet, 1 + floor(random() * length(v_alphabet))::int, 1);
    end loop;

    begin
      if v_old_id is not null then
        update public.partnerships
        set status = 'pending',
            archived_at = null,
            invite_code = v_code,
            invite_expires_at = now() + interval '24 hours',
            plus_until = null,
            plus_source = null
        where id = v_old_id
        returning * into v_partnership;
      else
        insert into public.partnerships (
          user1_id, invite_code, invite_expires_at, status, currency
        )
        values (
          auth.uid(), v_code, now() + interval '24 hours', 'pending', p_currency
        )
        returning * into v_partnership;
      end if;
      exit;
    exception when unique_violation then
      if v_attempt >= 20 then
        raise exception using message = 'code_generation_failed';
      end if;
    end;
  end loop;

  update public.profiles
  set current_partnership_id = v_partnership.id
  where user_id = auth.uid();

  if v_old_id is null
     or not exists (
       select 1 from public.categories
       where partnership_id = v_partnership.id and deleted_at is null
     ) then
    perform public.seed_default_categories(v_partnership.id, auth.uid());
  end if;

  return v_partnership;
end;
$$;

revoke all on function public.create_partnership(text) from public, anon;
grant execute on function public.create_partnership(text) to authenticated;
