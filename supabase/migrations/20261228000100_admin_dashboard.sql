-- Admin dashboard: read-only stats plus two small write actions.
-- Additive. Nothing here is reachable with the anon/publishable key:
-- every function is executable by service_role only.

create table if not exists public.admin_excluded_users (
  user_id uuid primary key references auth.users (id) on delete cascade,
  reason text not null check (reason in ('owner', 'tester', 'robot', 'store_review', 'other')),
  created_at timestamptz not null default now()
);

create table if not exists public.admin_audit_log (
  id bigint generated always as identity primary key,
  admin_email text not null,
  action text not null,
  target_id uuid,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

alter table public.admin_excluded_users enable row level security;
alter table public.admin_audit_log enable row level security;
revoke all on public.admin_excluded_users, public.admin_audit_log from public, anon, authenticated;
grant all on public.admin_excluded_users, public.admin_audit_log to service_role;

-- Every account with an "internal" flag (ours, robots, store review).
create or replace function public.admin_accounts()
returns table (user_id uuid, internal_reason text)
language sql stable security definer set search_path = ''
as $$
  select u.id,
         coalesce(
           x.reason,
           case split_part(lower(u.email), '@', 2)
             when 'oboje.app' then 'store_review'
             when 'cloudtestlabaccounts.com' then 'robot'
             when 'twogether.test' then 'tester'
             when 'example.com' then 'tester'
             when 'test.com' then 'tester'
             when 'yopmail.com' then 'tester'
           end)
  from auth.users u
  left join public.admin_excluded_users x on x.user_id = u.id
$$;

-- What people did, one row per action. Only ids and times, never content.
create or replace function public.admin_activity(p_since timestamptz)
returns table (user_id uuid, kind text, at timestamptz)
language sql stable security definer set search_path = ''
as $$
  select created_by, 'list', created_at from public.lists where created_at >= p_since
  union all select created_by, 'item', created_at from public.list_items where created_at >= p_since
  union all select checked_by, 'check', checked_at from public.list_items
    where checked_at >= p_since and checked_by is not null
  union all select created_by, 'transaction', created_at from public.transactions
    where created_at >= p_since and recurring_rule_id is null
  union all select created_by, 'event', created_at from public.events where created_at >= p_since
  union all select created_by, 'thanks', created_at from public.thanks where created_at >= p_since
$$;

create or replace function public.admin_overview(p_include_internal boolean default false)
returns jsonb
language sql stable security definer set search_path = ''
as $$
  with acc as (
    select a.user_id, u.created_at
    from public.admin_accounts() a join auth.users u on u.id = a.user_id
    where p_include_internal or a.internal_reason is null
  ),
  act as (
    select t.* from public.admin_activity(now() - interval '30 days') t
    join acc on acc.user_id = t.user_id
  ),
  spaces as (
    select p.* from public.partnerships p
    where exists (select 1 from acc where acc.user_id in (p.user1_id, p.user2_id))
  )
  select jsonb_build_object(
    'generated_at', now(),
    'accounts_total', (select count(*) from acc),
    'accounts_new_7d', (select count(*) from acc where created_at >= now() - interval '7 days'),
    'accounts_new_30d', (select count(*) from acc where created_at >= now() - interval '30 days'),
    'active_1d', (select count(distinct user_id) from act where at >= now() - interval '1 day'),
    'active_7d', (select count(distinct user_id) from act where at >= now() - interval '7 days'),
    'active_30d', (select count(distinct user_id) from act),
    'spaces_paired', (select count(*) from spaces where status = 'active'),
    'spaces_solo', (select count(*) from spaces where status = 'pending'),
    'spaces_archived', (select count(*) from spaces where status = 'archived'),
    'spaces_both_active_7d', (
      select count(*) from spaces s
      where s.status = 'active'
        and exists (select 1 from act where user_id = s.user1_id and at >= now() - interval '7 days')
        and exists (select 1 from act where user_id = s.user2_id and at >= now() - interval '7 days')),
    'plus_active', (select count(*) from spaces where status <> 'archived' and plus_until > now()),
    'plus_active_paid', (select count(*) from spaces where status <> 'archived' and plus_until > now()
                           and plus_source in ('app_store', 'play_store')),
    'internal_accounts_hidden', (
      select count(*) from public.admin_accounts() a
      where a.internal_reason is not null and not p_include_internal)
  )
$$;

create or replace function public.admin_daily(
  p_days integer default 30, p_include_internal boolean default false)
returns table (day date, new_accounts bigint, new_pairs bigint, active_users bigint,
               items bigint, checks bigint, transactions bigint, events bigint)
language sql stable security definer set search_path = ''
as $$
  with span as (
    select (now() at time zone 'Europe/Belgrade')::date as today,
           least(greatest(p_days, 1), 365) as n
  ),
  days as (
    select g::date as day from span,
      generate_series((today - (n - 1))::timestamp, today::timestamp, interval '1 day') g
  ),
  acc as (
    select a.user_id, u.created_at
    from public.admin_accounts() a join auth.users u on u.id = a.user_id
    where p_include_internal or a.internal_reason is null
  ),
  act as (
    select (t.at at time zone 'Europe/Belgrade')::date as day, t.user_id, t.kind
    from span, public.admin_activity(now() - make_interval(days => n + 1)) t
    join acc on acc.user_id = t.user_id
  ),
  agg as (
    select act.day, count(distinct user_id) as active_users,
           count(*) filter (where kind = 'item') as items,
           count(*) filter (where kind = 'check') as checks,
           count(*) filter (where kind = 'transaction') as transactions,
           count(*) filter (where kind = 'event') as events
    from act group by act.day
  )
  select d.day,
    (select count(*) from acc where (acc.created_at at time zone 'Europe/Belgrade')::date = d.day),
    (select count(*) from public.partnerships p
      where (p.connected_at at time zone 'Europe/Belgrade')::date = d.day
        and exists (select 1 from acc where acc.user_id in (p.user1_id, p.user2_id))),
    coalesce(agg.active_users, 0), coalesce(agg.items, 0), coalesce(agg.checks, 0),
    coalesce(agg.transactions, 0), coalesce(agg.events, 0)
  from days d left join agg on agg.day = d.day
  order by d.day
$$;

-- One row per account. The e-mail is masked; p_search matches a full e-mail
-- or a user id exactly, so support questions can still be answered.
create or replace function public.admin_users(
  p_search text default null, p_include_internal boolean default false,
  p_limit integer default 50, p_offset integer default 0)
returns table (
  user_id uuid, email_masked text, providers text[], created_at timestamptz,
  last_seen_at timestamptz, internal_reason text, space_id uuid, space_status text,
  plus_until timestamptz, plus_source text, platforms text[], app_version text, locale text,
  lists bigint, items bigint, transactions bigint, events bigint, total_count bigint)
language sql stable security definer set search_path = ''
as $$
  select u.id,
    left(split_part(u.email, '@', 1), 2) || '***@' || split_part(u.email, '@', 2),
    (select array_agg(distinct i.provider order by i.provider) from auth.identities i where i.user_id = u.id),
    u.created_at,
    greatest(u.last_sign_in_at,
      (select max(s.refreshed_at at time zone 'UTC') from auth.sessions s where s.user_id = u.id),
      (select max(d.updated_at) from public.device_tokens d where d.user_id = u.id)),
    a.internal_reason, sp.id, sp.status, sp.plus_until, sp.plus_source,
    (select array_agg(distinct d.platform order by d.platform) from public.device_tokens d where d.user_id = u.id),
    dt.app_version, dt.locale,
    (select count(*) from public.lists x where x.created_by = u.id and x.deleted_at is null),
    (select count(*) from public.list_items x where x.created_by = u.id and x.deleted_at is null),
    (select count(*) from public.transactions x where x.created_by = u.id and x.deleted_at is null),
    (select count(*) from public.events x where x.created_by = u.id and x.deleted_at is null),
    count(*) over ()
  from auth.users u
  join public.admin_accounts() a on a.user_id = u.id
  left join lateral (
    select p.id, p.status, p.plus_until, p.plus_source from public.partnerships p
    where u.id in (p.user1_id, p.user2_id)
    order by (p.status = 'archived'), p.created_at desc limit 1) sp on true
  left join lateral (
    select d.app_version, d.locale from public.device_tokens d
    where d.user_id = u.id order by d.updated_at desc limit 1) dt on true
  where (nullif(trim(p_search), '') is not null
         and (lower(u.email) = lower(trim(p_search)) or u.id::text = lower(trim(p_search))))
     or (nullif(trim(p_search), '') is null
         and (p_include_internal or a.internal_reason is null))
  order by u.created_at desc
  limit least(greatest(p_limit, 1), 200) offset greatest(p_offset, 0)
$$;

create or replace function public.admin_health()
returns jsonb
language sql stable security definer set search_path = ''
as $$
  select jsonb_build_object(
    'cron', (select coalesce(jsonb_agg(x), '[]'::jsonb) from (
      select j.jobname, j.schedule, j.active,
        max(d.start_time) as last_run,
        count(d.runid) filter (where d.status = 'succeeded') as ok_24h,
        count(d.runid) filter (where d.status = 'failed') as failed_24h
      from cron.job j left join cron.job_run_details d
        on d.jobid = j.jobid and d.start_time > now() - interval '24 hours'
      group by j.jobid, j.jobname, j.schedule, j.active order by j.jobname) x),
    'push_waiting', (select count(*) from public.push_outbox),
    'push_oldest', (select min(created_at) from public.push_outbox),
    'db_bytes', pg_database_size(current_database()),
    'storage', (select coalesce(jsonb_agg(x), '[]'::jsonb) from (
      select bucket_id, count(*) as files, coalesce(sum((metadata ->> 'size')::bigint), 0) as bytes
      from storage.objects group by bucket_id order by bucket_id) x),
    'app_versions', (select coalesce(jsonb_agg(x), '[]'::jsonb) from (
      select platform, app_version, count(*) as devices from public.device_tokens
      group by platform, app_version order by count(*) desc) x),
    'scan_feedback_30d', (select jsonb_build_object(
      'up', count(*) filter (where rating = 'up'),
      'down', count(*) filter (where rating = 'down'))
      from public.scan_feedback where created_at > now() - interval '30 days'))
$$;

-- Write action 1: hide an account from the numbers (p_reason null = show it again).
create or replace function public.admin_set_internal(p_admin text, p_user uuid, p_reason text)
returns void
language plpgsql security definer set search_path = ''
as $$
begin
  if p_reason is null then
    delete from public.admin_excluded_users where user_id = p_user;
  else
    insert into public.admin_excluded_users (user_id, reason) values (p_user, p_reason)
    on conflict (user_id) do update set reason = excluded.reason;
  end if;
  insert into public.admin_audit_log (admin_email, action, target_id, details)
  values (p_admin, 'set_internal', p_user, jsonb_build_object('reason', p_reason));
end $$;

-- Write action 2: give a space Plus for free, or take a promo back (p_days = 0).
create or replace function public.admin_grant_promo_plus(p_admin text, p_space uuid, p_days integer)
returns timestamptz
language plpgsql security definer set search_path = ''
as $$
declare
  v_row public.partnerships;
  v_until timestamptz;
begin
  if p_days is null or p_days < 0 or p_days > 366 then
    raise exception 'days must be between 0 and 366';
  end if;
  select * into v_row from public.partnerships
    where id = p_space and status in ('pending', 'active') for update;
  if not found then raise exception 'space not found or archived'; end if;
  if v_row.plus_until > now() and v_row.plus_source is distinct from 'promo' then
    raise exception 'space has a paid subscription';
  end if;
  v_until := case when p_days = 0 then null else now() + make_interval(days => p_days) end;
  update public.partnerships
    set plus_until = v_until,
        plus_source = case when p_days = 0 then null else 'promo' end,
        updated_at = now()
    where id = p_space;
  insert into public.admin_audit_log (admin_email, action, target_id, details)
  values (p_admin, 'grant_promo_plus', p_space,
          jsonb_build_object('days', p_days, 'until', v_until, 'previous_until', v_row.plus_until));
  return v_until;
end $$;

do $$
declare f regprocedure;
begin
  for f in select p.oid::regprocedure from pg_proc p
           where p.pronamespace = 'public'::regnamespace and p.proname like 'admin\_%'
  loop
    execute format('revoke execute on function %s from public, anon, authenticated', f);
    execute format('grant execute on function %s to service_role', f);
  end loop;
end $$;
