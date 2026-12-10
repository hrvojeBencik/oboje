-- Fixes from the review of the merged 1.1.

-- 1. join_partnership(): body copied from 20261212000150_join_kept_space.sql.
--    Bringing a kept solo space along gave the former partner's payments to
--    the new partner; they become shared. pg_temp goes last in search_path.
create or replace function public.join_partnership(
  p_code text,
  p_bring_data boolean default false
)
returns public.partnerships
language plpgsql
security definer
set search_path = public, pg_temp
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

  -- A space kept after the former partner deleted their account still has
  -- that person's payments in the (empty) user2 slot. The caller takes that
  -- slot, so make them "shared" first: nobody inherits a stranger's
  -- payments. Runs before the caller's own rows move in below.
  update public.transactions
  set paid_by = 'shared'
  where partnership_id = v_partnership.id and paid_by = 'user2';

  update public.recurring_rules
  set paid_by = 'shared'
  where partnership_id = v_partnership.id and paid_by = 'user2';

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

    -- user2 in a solo space can only be a former partner who deleted their
    -- account: their payments become shared, never the new partner's.
    update public.transactions
    set partnership_id = v_partnership.id,
        paid_by = case paid_by
          when 'user1' then 'user2'
          when 'user2' then 'shared'
          else paid_by
        end,
        user1_share_bps = 10000 - user1_share_bps
    where partnership_id = v_solo.id;

    update public.recurring_rules
    set partnership_id = v_partnership.id,
        paid_by = case paid_by
          when 'user1' then 'user2'
          when 'user2' then 'shared'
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

-- 2. thanks: an update may not redirect a thank-you to somebody else.
drop policy if exists "thanks_update" on public.thanks;
create policy "thanks_update" on public.thanks
  for update
  using (
    partnership_id in (select public.my_active_partnership_ids())
    and created_by = auth.uid()
  )
  with check (
    partnership_id in (select public.my_active_partnership_ids())
    and created_by = auth.uid()
    and to_user <> auth.uid()
    and exists (
      select 1 from public.partnerships p
      where p.id = partnership_id
        and (
          (p.user1_id = auth.uid() and p.user2_id = to_user)
          or (p.user2_id = auth.uid() and p.user1_id = to_user)
        )
    )
  );

-- 3. enqueue_push(): body copied from 20261212000200_thanks.sql; the all-day
--    format rule now works in both directions (a 1.0 partner editing a 1.1
--    event no longer sends "event moved").
create or replace function public.enqueue_push()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_actor uuid;
  v_recipient uuid;
  v_kind text;
  v_list_id uuid;
  v_label text;
  v_list_name text;
  v_amount bigint;
  v_currency text;
  v_entity_id uuid := new.id;
begin
  if tg_table_name = 'list_items' then
    if new.deleted_at is not null then return new; end if;
    if tg_op = 'INSERT' then
      v_kind := 'list_add';
      v_actor := coalesce(auth.uid(), new.created_by);
    elsif new.is_checked and not old.is_checked and new.checked_by is not null then
      v_kind := 'list_check';
      v_actor := new.checked_by;
    else
      return new;
    end if;
    v_list_id := new.list_id;
    v_label := new.text;
    select name into v_list_name from public.lists where id = new.list_id;

  elsif tg_table_name = 'transactions' then
    if new.deleted_at is not null or tg_op <> 'INSERT' then return new; end if;
    -- Rows materialised from a recurring rule are not something the
    -- partner did just now.
    if new.recurring_rule_id is not null then return new; end if;
    if new.type = 'expense' then
      v_kind := 'expense';
    elsif new.type = 'settlement' then
      v_kind := 'settle';
    else
      return new;
    end if;
    v_actor := coalesce(auth.uid(), new.created_by);
    v_label := new.note;
    v_amount := new.amount;
    select currency into v_currency
      from public.partnerships where id = new.partnership_id;

  elsif tg_table_name = 'events' then
    if new.deleted_at is not null then return new; end if;
    -- A "just me" event is visible to the partner but not worth a push.
    if new.is_personal then return new; end if;
    if tg_op = 'INSERT' then
      v_kind := 'event_add';
    elsif new.title is distinct from old.title
          -- 1.0.1+ stores an all-day start at 12:00 UTC, 1.0 at the editor's
          -- local midnight. Rewriting one as the other is not a move.
          or (new.starts_at is distinct from old.starts_at
              and not (
                new.all_day and old.all_day
                and ((new.starts_at at time zone 'UTC')::time = '12:00')
                  <> ((old.starts_at at time zone 'UTC')::time = '12:00')
                and case
                  when (new.starts_at at time zone 'UTC')::time = '12:00' then
                    (new.starts_at at time zone 'UTC')::date
                      = ((old.starts_at at time zone 'UTC') + interval '12 hours')::date
                  else
                    (old.starts_at at time zone 'UTC')::date
                      = ((new.starts_at at time zone 'UTC') + interval '12 hours')::date
                end
              )) then
      v_kind := 'event_move';
    else
      return new;
    end if;
    v_actor := coalesce(auth.uid(), new.created_by);
    v_label := new.title;

  elsif tg_table_name = 'thanks' then
    if new.deleted_at is not null or tg_op <> 'INSERT' then return new; end if;
    v_kind := 'thanks';
    v_actor := coalesce(auth.uid(), new.created_by);
    v_label := new.target_label;
    -- Read only in this branch: the other tables have no target_id.
    v_entity_id := new.target_id;
  else
    return new;
  end if;

  v_recipient := public.push_partner_of(new.partnership_id, v_actor);
  if v_recipient is null or v_recipient = v_actor then return new; end if;

  insert into public.push_outbox (
    partnership_id, actor_id, recipient_id, kind, list_id, entity_id,
    label, list_name, amount, currency
  ) values (
    new.partnership_id, v_actor, v_recipient, v_kind, v_list_id,
    v_entity_id,
    v_label, v_list_name, v_amount, v_currency
  );
  return new;
exception when others then
  -- A notification must never make a user's own write fail.
  raise warning 'enqueue_push failed: %', sqlerrm;
  return new;
end;
$$;

revoke all on function public.enqueue_push() from public, anon, authenticated;
