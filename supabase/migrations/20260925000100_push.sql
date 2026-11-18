-- Partner push notifications (additive).
--
-- Moving parts
-- ------------
-- 1. device_tokens / notification_prefs: written by the app (RLS: own rows
--    only).
-- 2. push_outbox: filled by AFTER triggers on list_items, transactions and
--    events. One row per change that the partner should hear about. No RLS
--    policy at all, so only the service role (the Edge Function) can read
--    or write it.
-- 3. The Edge Function `notify-partner` runs every minute (pg_cron +
--    pg_net, see schedule_notify_partner below), coalesces bursts per
--    (actor, kind, list), respects the partner's prefs and quiet hours and
--    sends through FCM. See supabase/functions/README.md.
--
-- Like created_by (20260917000100_delete_account) the user_id columns have
-- no foreign key to auth.users: delete_account() removes the rows itself,
-- below.

-- ---------------------------------------------------------------------
-- device_tokens
-- ---------------------------------------------------------------------

create table if not exists public.device_tokens (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  token text unique not null,
  platform text check (platform in ('ios', 'android')),
  locale text,
  app_version text,
  updated_at timestamptz not null default now()
);

create index if not exists device_tokens_user_id_idx
  on public.device_tokens (user_id);

alter table public.device_tokens enable row level security;

create policy "device_tokens_select" on public.device_tokens
  for select using (user_id = auth.uid());
create policy "device_tokens_insert" on public.device_tokens
  for insert with check (user_id = auth.uid());
create policy "device_tokens_update" on public.device_tokens
  for update using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "device_tokens_delete" on public.device_tokens
  for delete using (user_id = auth.uid());

-- Registers (or re-assigns) a token for the caller. A plain upsert from
-- the client cannot take over a token that still belongs to the previous
-- account on the same phone (a sign-out that never reached the server):
-- the update would be refused by RLS. This does it as the owner of the
-- table, always for auth.uid().
create or replace function public.register_device_token(
  p_token text,
  p_platform text,
  p_locale text,
  p_app_version text
)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if auth.uid() is null then
    raise exception using message = 'not_authenticated';
  end if;
  insert into public.device_tokens (user_id, token, platform, locale, app_version, updated_at)
  values (auth.uid(), p_token, p_platform, p_locale, p_app_version, now())
  on conflict (token) do update
    set user_id = excluded.user_id,
        platform = excluded.platform,
        locale = excluded.locale,
        app_version = excluded.app_version,
        updated_at = now();
end;
$$;

revoke all on function public.register_device_token(text, text, text, text)
  from public, anon;
grant execute on function public.register_device_token(text, text, text, text)
  to authenticated;

-- ---------------------------------------------------------------------
-- notification_prefs
-- ---------------------------------------------------------------------

-- `tz` is an IANA name ("Europe/Zagreb") or a fixed UTC offset ("+02:00");
-- the app cannot read the IANA name, so it sends its current offset and
-- refreshes it on every start. No row means all defaults (everything on,
-- 22:00-07:00, UTC).
create table if not exists public.notification_prefs (
  user_id uuid primary key,
  enabled boolean not null default true,
  lists boolean not null default true,
  expenses boolean not null default true,
  calendar boolean not null default true,
  settle boolean not null default true,
  quiet_start time not null default '22:00',
  quiet_end time not null default '07:00',
  tz text
);

alter table public.notification_prefs enable row level security;

create policy "notification_prefs_select" on public.notification_prefs
  for select using (user_id = auth.uid());
create policy "notification_prefs_insert" on public.notification_prefs
  for insert with check (user_id = auth.uid());
create policy "notification_prefs_update" on public.notification_prefs
  for update using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "notification_prefs_delete" on public.notification_prefs
  for delete using (user_id = auth.uid());

-- ---------------------------------------------------------------------
-- push_outbox
-- ---------------------------------------------------------------------

create table if not exists public.push_outbox (
  id bigint generated always as identity primary key,
  partnership_id uuid not null,
  actor_id uuid not null,
  recipient_id uuid not null,
  -- list_add | list_check | expense | settle | event_add | event_move
  kind text not null,
  list_id uuid,
  entity_id uuid,
  label text,
  list_name text,
  amount bigint,
  currency text,
  created_at timestamptz not null default now(),
  claimed_at timestamptz
);

create index if not exists push_outbox_pending_idx
  on public.push_outbox (recipient_id, created_at);

-- RLS on, no policy: invisible to anon / authenticated; the service role
-- bypasses it.
alter table public.push_outbox enable row level security;

-- The other member of an active partnership, or null.
create or replace function public.push_partner_of(p_partnership uuid, p_actor uuid)
returns uuid
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select case when user1_id = p_actor then user2_id else user1_id end
  from public.partnerships
  where id = p_partnership
    and status = 'active'
    and (user1_id = p_actor or user2_id = p_actor)
$$;

revoke all on function public.push_partner_of(uuid, uuid)
  from public, anon, authenticated;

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
    if tg_op = 'INSERT' then
      v_kind := 'event_add';
    elsif new.starts_at is distinct from old.starts_at
          or new.title is distinct from old.title then
      v_kind := 'event_move';
    else
      return new;
    end if;
    v_actor := coalesce(auth.uid(), new.created_by);
    v_label := new.title;
  else
    return new;
  end if;

  v_recipient := public.push_partner_of(new.partnership_id, v_actor);
  if v_recipient is null or v_recipient = v_actor then return new; end if;

  insert into public.push_outbox (
    partnership_id, actor_id, recipient_id, kind, list_id, entity_id,
    label, list_name, amount, currency
  ) values (
    new.partnership_id, v_actor, v_recipient, v_kind, v_list_id, new.id,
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

drop trigger if exists push_list_items on public.list_items;
create trigger push_list_items
  after insert or update on public.list_items
  for each row execute function public.enqueue_push();

drop trigger if exists push_transactions on public.transactions;
create trigger push_transactions
  after insert on public.transactions
  for each row execute function public.enqueue_push();

drop trigger if exists push_events on public.events;
create trigger push_events
  after insert or update on public.events
  for each row execute function public.enqueue_push();

-- ---------------------------------------------------------------------
-- Scheduling (pg_cron + pg_net)
-- ---------------------------------------------------------------------

do $$
begin
  create extension if not exists pg_net;
  create extension if not exists pg_cron;
exception when others then
  raise notice 'pg_net / pg_cron could not be enabled here (%): enable them in the dashboard (Database > Extensions)', sqlerrm;
end;
$$;

-- Run once per project after deploying the function (a migration knows
-- neither the URL nor the shared secret):
--   select public.schedule_notify_partner(
--     'https://<project-ref>.supabase.co/functions/v1/notify-partner',
--     '<same value as the PUSH_CRON_SECRET function secret>');
-- Calling it again replaces the job. Not callable by app users.
create or replace function public.schedule_notify_partner(p_url text, p_secret text)
returns bigint
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_job bigint;
begin
  perform cron.unschedule(jobid) from cron.job where jobname = 'notify-partner';
  select cron.schedule(
    'notify-partner',
    '* * * * *',
    format(
      $job$select net.http_post(url := %L, headers := jsonb_build_object('Content-Type', 'application/json', 'Authorization', %L), body := '{}'::jsonb, timeout_milliseconds := 20000)$job$,
      p_url, 'Bearer ' || p_secret
    )
  ) into v_job;
  return v_job;
end;
$$;

revoke all on function public.schedule_notify_partner(text, text)
  from public, anon, authenticated;

-- ---------------------------------------------------------------------
-- delete_account(): new version (20260917000100 stays as it is) that also
-- erases the user's push data: tokens, prefs, and every outbox row the
-- user caused or was going to receive.
-- ---------------------------------------------------------------------

create or replace function public.delete_account()
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_uid uuid := auth.uid();
  v_partnership record;
begin
  if v_uid is null then
    raise exception using message = 'not_authenticated';
  end if;

  for v_partnership in
    select id, user1_id, user2_id
    from public.partnerships
    where (user1_id = v_uid or user2_id = v_uid)
      and status in ('pending', 'active')
  loop
    update public.partnerships
    set status = 'archived', archived_at = now()
    where id = v_partnership.id;

    update public.profiles
    set current_partnership_id = null
    where user_id in (v_partnership.user1_id, v_partnership.user2_id)
      and current_partnership_id = v_partnership.id;
  end loop;

  delete from public.device_tokens where user_id = v_uid;
  delete from public.notification_prefs where user_id = v_uid;
  delete from public.push_outbox
    where actor_id = v_uid or recipient_id = v_uid;

  delete from public.profiles where user_id = v_uid;
  delete from auth.users where id = v_uid;
end;
$$;

revoke all on function public.delete_account() from public, anon;
grant execute on function public.delete_account() to authenticated;
