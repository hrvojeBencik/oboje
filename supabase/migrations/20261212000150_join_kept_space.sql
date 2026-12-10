-- join_partnership(): joining a space that its owner kept after a former
-- partner deleted their account (20261212000100). Body copied from
-- 20261129000400_solo_spaces.sql; the only change is the block that turns the
-- former partner's payments into shared ones before the caller becomes user2.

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
