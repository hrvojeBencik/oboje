-- Twogether M1 pairing RPCs. All are security definer so they can
-- read/write partnerships and profiles rows that the caller's own RLS
-- policies would not otherwise allow (e.g. the joiner needs to update
-- the creator's partnership row), while still validating the caller's
-- identity via auth.uid() inside the function body.
--
-- Exact raise message strings the client maps to user-facing copy:
-- 'already_has_partnership', 'code_generation_failed', 'invalid_code',
-- 'expired', 'own_code', 'already_paired', 'no_active_partnership',
-- 'not_authenticated'.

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

  return v_partnership;
end;
$$;

create or replace function public.join_partnership(p_code text)
returns public.partnerships
language plpgsql
security definer
set search_path = public
as $$
declare
  v_partnership public.partnerships;
begin
  if auth.uid() is null then
    raise exception using message = 'not_authenticated';
  end if;

  select * into v_partnership
  from public.partnerships
  where invite_code = upper(p_code) and status = 'pending';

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

  update public.partnerships
  set user2_id = auth.uid(), status = 'active', connected_at = now()
  where id = v_partnership.id
    and status = 'pending';

  if not found then
    raise exception using message = 'invalid_code';
  end if;

  select * into v_partnership
  from public.partnerships
  where id = v_partnership.id;

  update public.profiles
  set current_partnership_id = v_partnership.id
  where user_id in (v_partnership.user1_id, v_partnership.user2_id);

  insert into public.categories (id, partnership_id, created_by, name, icon, color, kind)
  values
    (gen_random_uuid(), v_partnership.id, v_partnership.user1_id, 'Groceries', 'cart', '#4A6B5D', 'expense'),
    (gen_random_uuid(), v_partnership.id, v_partnership.user1_id, 'Home', 'home', '#D89A88', 'expense'),
    (gen_random_uuid(), v_partnership.id, v_partnership.user1_id, 'Bills', 'receipt', '#7A6F68', 'expense'),
    (gen_random_uuid(), v_partnership.id, v_partnership.user1_id, 'Fun', 'party', '#9C5A46', 'expense'),
    (gen_random_uuid(), v_partnership.id, v_partnership.user1_id, 'Transport', 'car', '#2C221E', 'expense'),
    (gen_random_uuid(), v_partnership.id, v_partnership.user1_id, 'Health', 'heart', '#B5513F', 'expense'),
    (gen_random_uuid(), v_partnership.id, v_partnership.user1_id, 'Gifts', 'gift', '#D89A88', 'expense'),
    (gen_random_uuid(), v_partnership.id, v_partnership.user1_id, 'Salary', 'wallet', '#4A6B5D', 'income'),
    (gen_random_uuid(), v_partnership.id, v_partnership.user1_id, 'Other', 'plus', '#7A6F68', 'income');

  return v_partnership;
end;
$$;

create or replace function public.disconnect_partnership()
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_partnership_id uuid;
  v_user1 uuid;
  v_user2 uuid;
begin
  if auth.uid() is null then
    raise exception using message = 'not_authenticated';
  end if;

  select id, user1_id, user2_id into v_partnership_id, v_user1, v_user2
  from public.partnerships
  where (user1_id = auth.uid() or user2_id = auth.uid())
    and status = 'active';

  if not found then
    raise exception using message = 'no_active_partnership';
  end if;

  update public.partnerships
  set status = 'archived', archived_at = now()
  where id = v_partnership_id;

  update public.profiles
  set current_partnership_id = null
  where user_id in (v_user1, v_user2);
end;
$$;

revoke all on function public.create_partnership(text) from public, anon;
revoke all on function public.join_partnership(text) from public, anon;
revoke all on function public.disconnect_partnership() from public, anon;

grant execute on function public.create_partnership(text) to authenticated;
grant execute on function public.join_partnership(text) to authenticated;
grant execute on function public.disconnect_partnership() to authenticated;
