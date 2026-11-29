-- Solo spaces: a person without a partner gets a fully usable space.
--
-- The existing `pending` partnership (one member, an invite code) becomes
-- that space. The partner joins it later and sees everything already
-- there; or the person joins someone else's code and may bring their data
-- along. Additive for clients: a 1.1 client keeps working, because
-- join_partnership(p_code) still resolves (p_bring_data has a default) and
-- a pending partnership it creates simply behaves as a solo space.
--
-- Behaviour changes, function by function (audit of every place that
-- looks at status = 'active' or uses my_active_partnership_ids()):
--
--   my_active_partnership_ids()   now pending + active members. This is the
--                                 write gate of every partnership-scoped
--                                 table policy (lists, list_items,
--                                 attachments, categories, funds,
--                                 transactions, recurring_rules, events,
--                                 including events_update from
--                                 20261129000100) and of the attachments
--                                 storage insert/update/delete policies, so
--                                 all of them now accept a solo space.
--   create_partnership()          also seeds the default categories.
--   join_partnership()            no longer seeds categories; optional
--                                 bring-data; archives the joiner's solo.
--   refresh_invite_code()         new.
--   set_partnership_currency()    a solo space may change its currency.
--   disconnect_partnership()      unchanged: only an active partnership can
--                                 be disconnected, a solo space has no
--                                 partner to leave.
--   push_partner_of() / enqueue_push()
--                                 unchanged: push_partner_of only answers
--                                 for an active partnership, so a solo
--                                 space has no recipient and enqueues
--                                 nothing.
--   delete_account()              unchanged: already archives pending
--                                 partnerships.
--   attachments storage select    also allows an object referenced by an
--                                 attachments row the caller can read.

-- ---------------------------------------------------------------------
-- Write gate: pending (solo) and active partnerships
-- ---------------------------------------------------------------------

create or replace function public.my_active_partnership_ids()
returns setof uuid
language sql
stable
security definer
set search_path = public
as $$
  select id from public.partnerships
  where (user1_id = auth.uid() or user2_id = auth.uid())
    and status in ('pending', 'active')
$$;

-- ---------------------------------------------------------------------
-- Default categories, seeded when a space is created
-- ---------------------------------------------------------------------

create or replace function public.seed_default_categories(p_partnership uuid, p_user uuid)
returns void
language sql
as $$
  insert into public.categories (id, partnership_id, created_by, name, icon, color, kind)
  values
    (gen_random_uuid(), p_partnership, p_user, 'Groceries', 'cart', '#4A6B5D', 'expense'),
    (gen_random_uuid(), p_partnership, p_user, 'Home', 'home', '#D89A88', 'expense'),
    (gen_random_uuid(), p_partnership, p_user, 'Bills', 'receipt', '#7A6F68', 'expense'),
    (gen_random_uuid(), p_partnership, p_user, 'Fun', 'party', '#9C5A46', 'expense'),
    (gen_random_uuid(), p_partnership, p_user, 'Transport', 'car', '#2C221E', 'expense'),
    (gen_random_uuid(), p_partnership, p_user, 'Health', 'heart', '#B5513F', 'expense'),
    (gen_random_uuid(), p_partnership, p_user, 'Gifts', 'gift', '#D89A88', 'expense'),
    (gen_random_uuid(), p_partnership, p_user, 'Salary', 'wallet', '#4A6B5D', 'income'),
    (gen_random_uuid(), p_partnership, p_user, 'Other', 'plus', '#7A6F68', 'income');
$$;

-- Only the security definer RPCs below call it.
revoke all on function public.seed_default_categories(uuid, uuid)
  from public, anon, authenticated;

-- Pending partnerships created before this migration have no categories
-- (join_partnership used to seed them).
do $$
declare
  v_pending record;
begin
  for v_pending in
    select p.id, p.user1_id
    from public.partnerships p
    where p.status = 'pending'
      and not exists (
        select 1 from public.categories c where c.partnership_id = p.id
      )
  loop
    perform public.seed_default_categories(v_pending.id, v_pending.user1_id);
  end loop;
end;
$$;

-- create_partnership(): body copied from 20260911000300_functions.sql; the
-- only change is the seed call after the insert.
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

  loop
    v_attempt := v_attempt + 1;
    v_code := '';
    for v_i in 1..6 loop
      v_code := v_code || substr(v_alphabet, 1 + floor(random() * length(v_alphabet))::int, 1);
    end loop;

    begin
      insert into public.partnerships (
        user1_id, invite_code, invite_expires_at, status, currency
      )
      values (
        auth.uid(), v_code, now() + interval '24 hours', 'pending', p_currency
      )
      returning * into v_partnership;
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

  perform public.seed_default_categories(v_partnership.id, auth.uid());

  return v_partnership;
end;
$$;

-- ---------------------------------------------------------------------
-- refresh_invite_code(): a new code and 24 hours for the caller's solo
-- space. Raises 'not_authenticated', 'no_pending_partnership',
-- 'code_generation_failed'.
-- ---------------------------------------------------------------------

create or replace function public.refresh_invite_code()
returns public.partnerships
language plpgsql
security definer
set search_path = public
as $$
declare
  v_partnership public.partnerships;
  v_id uuid;
  v_code text;
  v_alphabet text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  v_attempt int := 0;
  v_i int;
begin
  if auth.uid() is null then
    raise exception using message = 'not_authenticated';
  end if;

  select id into v_id
  from public.partnerships
  where user1_id = auth.uid() and status = 'pending'
  order by created_at desc
  limit 1
  for update;

  if not found then
    raise exception using message = 'no_pending_partnership';
  end if;

  loop
    v_attempt := v_attempt + 1;
    v_code := '';
    for v_i in 1..6 loop
      v_code := v_code || substr(v_alphabet, 1 + floor(random() * length(v_alphabet))::int, 1);
    end loop;

    begin
      update public.partnerships
      set invite_code = v_code,
          invite_expires_at = now() + interval '24 hours'
      where id = v_id
      returning * into v_partnership;
      exit;
    exception when unique_violation then
      if v_attempt >= 20 then
        raise exception using message = 'code_generation_failed';
      end if;
    end;
  end loop;

  return v_partnership;
end;
$$;

revoke all on function public.refresh_invite_code() from public, anon;
grant execute on function public.refresh_invite_code() to authenticated;

-- ---------------------------------------------------------------------
-- join_partnership(p_code, p_bring_data)
--
-- Same checks and error strings as before, plus 'currency_mismatch'. When
-- the caller has a solo space of their own it is archived (also without
-- p_bring_data, so no pending partnership is left behind); with
-- p_bring_data everything in it moves into the joined partnership first.
--
-- References between the moved rows are by id and the ids do not change,
-- so lists, items, attachments, funds, transactions and rules stay
-- connected (there are no foreign keys between them). Only categories can
-- clash with rows that already exist, so they are matched by
-- lower(name) + kind: transactions and rules point at the host's category
-- of that name, categories with no match move over.
--
-- paid_by / user1_share_bps are relative to the partnership's user1. The
-- caller was user1 of their solo space and becomes user2 of the joined
-- one, so both are mirrored on the moved rows.
-- ---------------------------------------------------------------------

drop function if exists public.join_partnership(text);

create or replace function public.join_partnership(
  p_code text,
  p_bring_data boolean default false
)
returns public.partnerships
language plpgsql
security definer
set search_path = public
as $$
declare
  v_partnership public.partnerships;
  v_solo public.partnerships;
  v_has_solo boolean;
begin
  if auth.uid() is null then
    raise exception using message = 'not_authenticated';
  end if;

  select * into v_partnership
  from public.partnerships
  where invite_code = upper(p_code) and status = 'pending'
  for update;

  if not found then
    raise exception using message = 'invalid_code';
  end if;

  if v_partnership.invite_expires_at < now() then
    raise exception using message = 'expired';
  end if;

  if v_partnership.user1_id = auth.uid() then
    raise exception using message = 'own_code';
  end if;

  if exists (
    select 1 from public.partnerships
    where (user1_id = auth.uid() or user2_id = auth.uid())
      and status = 'active'
  ) then
    raise exception using message = 'already_paired';
  end if;

  select * into v_solo
  from public.partnerships
  where user1_id = auth.uid()
    and status = 'pending'
    and id <> v_partnership.id
  order by created_at desc
  limit 1
  for update;
  v_has_solo := found;

  if v_has_solo and p_bring_data then
    -- Amounts carry no currency of their own: refuse before anything is
    -- changed rather than silently relabel them.
    if v_solo.currency is distinct from v_partnership.currency
       and (
         exists (
           select 1 from public.transactions
           where partnership_id = v_solo.id and deleted_at is null
         )
         or exists (
           select 1 from public.recurring_rules
           where partnership_id = v_solo.id and deleted_at is null
         )
       ) then
      raise exception using message = 'currency_mismatch';
    end if;

    -- Point transactions and rules at the host's equivalent category.
    update public.transactions t
    set category_id = m.host_id
    from (
      select c.id as solo_id,
        (
          select h.id from public.categories h
          where h.partnership_id = v_partnership.id
            and h.deleted_at is null
            and h.kind = c.kind
            and lower(h.name) = lower(c.name)
          order by h.created_at, h.id
          limit 1
        ) as host_id
      from public.categories c
      where c.partnership_id = v_solo.id
    ) m
    where t.partnership_id = v_solo.id
      and t.category_id = m.solo_id
      and m.host_id is not null;

    update public.recurring_rules r
    set category_id = m.host_id
    from (
      select c.id as solo_id,
        (
          select h.id from public.categories h
          where h.partnership_id = v_partnership.id
            and h.deleted_at is null
            and h.kind = c.kind
            and lower(h.name) = lower(c.name)
          order by h.created_at, h.id
          limit 1
        ) as host_id
      from public.categories c
      where c.partnership_id = v_solo.id
    ) m
    where r.partnership_id = v_solo.id
      and r.category_id = m.solo_id
      and m.host_id is not null;

    -- Categories with no equivalent move over; matched ones stay behind in
    -- the archived solo space, now unreferenced.
    update public.categories c
    set partnership_id = v_partnership.id
    where c.partnership_id = v_solo.id
      and not exists (
        select 1 from public.categories h
        where h.partnership_id = v_partnership.id
          and h.deleted_at is null
          and h.kind = c.kind
          and lower(h.name) = lower(c.name)
      );

    update public.transactions
    set partnership_id = v_partnership.id,
        paid_by = case paid_by
          when 'user1' then 'user2'
          when 'user2' then 'user1'
          else paid_by
        end,
        user1_share_bps = 10000 - user1_share_bps
    where partnership_id = v_solo.id;

    update public.recurring_rules
    set partnership_id = v_partnership.id,
        paid_by = case paid_by
          when 'user1' then 'user2'
          when 'user2' then 'user1'
          else paid_by
        end
    where partnership_id = v_solo.id;

    update public.lists set partnership_id = v_partnership.id
      where partnership_id = v_solo.id;
    update public.list_items set partnership_id = v_partnership.id
      where partnership_id = v_solo.id;
    update public.attachments set partnership_id = v_partnership.id
      where partnership_id = v_solo.id;
    update public.funds set partnership_id = v_partnership.id
      where partnership_id = v_solo.id;
    update public.events set partnership_id = v_partnership.id
      where partnership_id = v_solo.id;
  end if;

  -- A purchase made while solo is not lost: the later Plus end wins.
  update public.partnerships
  set user2_id = auth.uid(),
      status = 'active',
      connected_at = now(),
      plus_until = greatest(plus_until, v_solo.plus_until),
      plus_source = case
        when v_solo.plus_until > coalesce(plus_until, '-infinity'::timestamptz)
          then v_solo.plus_source
        else plus_source
      end
  where id = v_partnership.id
    and status = 'pending';

  if not found then
    raise exception using message = 'invalid_code';
  end if;

  if v_has_solo then
    update public.partnerships
    set status = 'archived', archived_at = now()
    where id = v_solo.id;
  end if;

  select * into v_partnership
  from public.partnerships
  where id = v_partnership.id;

  update public.profiles
  set current_partnership_id = v_partnership.id
  where user_id in (v_partnership.user1_id, v_partnership.user2_id);

  return v_partnership;
end;
$$;

revoke all on function public.join_partnership(text, boolean) from public, anon;
grant execute on function public.join_partnership(text, boolean) to authenticated;

-- ---------------------------------------------------------------------
-- set_partnership_currency(): body copied from
-- 20260923000100_set_partnership_currency.sql; only the status filter
-- changes, so a solo space can pick its currency too.
-- ---------------------------------------------------------------------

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
  where status in ('pending', 'active')
    and (user1_id = auth.uid() or user2_id = auth.uid())
  returning * into v_partnership;

  if not found then
    raise exception using message = 'no_active_partnership';
  end if;

  return v_partnership;
end;
$$;

-- ---------------------------------------------------------------------
-- Attachments storage: photos stay where they were uploaded (under the
-- folder of the partnership that was current then), so after rows move
-- into another partnership a member is allowed to read an object that
-- one of their attachments rows points at.
-- ---------------------------------------------------------------------

create index if not exists attachments_storage_path_idx
  on public.attachments (storage_path)
  where storage_path is not null;

drop policy if exists "attachments_storage_select" on storage.objects;
create policy "attachments_storage_select" on storage.objects
  for select using (
    bucket_id = 'attachments'
    and (
      (storage.foldername(name))[1] in (select public.my_partnership_ids()::text)
      or exists (
        select 1 from public.attachments a
        where a.storage_path = name
          and a.partnership_id in (select public.my_partnership_ids())
      )
    )
  );
