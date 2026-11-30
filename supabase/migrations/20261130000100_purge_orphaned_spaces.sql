-- Purge orphaned spaces.
--
-- The privacy policy promises: "When no account is left in a space (because
-- you used Oboje alone and deleted your account, or because both partners
-- deleted theirs), its data and photos are erased within 30 days."
--
-- A space is public.partnerships. delete_account() archives the user's
-- spaces (20260917000100) and the user1_id / user2_id foreign keys to
-- auth.users were dropped, so an orphaned space is an archived one whose
-- member uuids no longer exist in auth.users. A space archived by a
-- disconnect or "start fresh" still has living members and is never purged.
--
-- The Edge Function `purge-spaces` (daily, see
-- supabase/functions/README.md) calls orphaned_space_ids(), removes each
-- space's files from the private `attachments` storage bucket through the
-- Storage API (storage.objects cannot be deleted from SQL), then calls
-- purge_space(). All three functions are service_role only.

-- Archived at least 30 days ago, no member account left, and nobody has it
-- as their current space.
create or replace function public.orphaned_space_ids(p_limit int default 50)
returns setof uuid
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select p.id
  from public.partnerships p
  where p.status = 'archived'
    and p.archived_at < now() - interval '30 days'
    and not exists (select 1 from auth.users u where u.id = p.user1_id)
    and (p.user2_id is null
         or not exists (select 1 from auth.users u where u.id = p.user2_id))
    and not exists (
      select 1 from public.profiles pr where pr.current_partnership_id = p.id
    )
  order by p.archived_at
  limit greatest(coalesce(p_limit, 50), 0)
$$;

revoke all on function public.orphaned_space_ids(int)
  from public, anon, authenticated;
grant execute on function public.orphaned_space_ids(int) to service_role;

-- Deletes every row of one orphaned space, then the space itself. The
-- caller must already have removed the files of its attachments.
--
-- Order: the data tables have no foreign keys between each other (list_id,
-- category_id, fund_id, recurring_rule_id, parent_id, ... are plain uuids),
-- so they are deleted by partnership_id in any order. Only the
-- partnership_id foreign keys matter, which is why the partnership row
-- goes last. profiles.current_partnership_id is checked to be empty
-- (and would be set null by its FK anyway).
create or replace function public.purge_space(p_id uuid)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if not exists (select 1 from public.orphaned_space_ids(2147483647) o(id) where o.id = p_id) then
    raise exception using message = 'space_not_orphaned';
  end if;

  delete from public.attachments where partnership_id = p_id;
  delete from public.list_items where partnership_id = p_id;
  delete from public.lists where partnership_id = p_id;
  delete from public.transactions where partnership_id = p_id;
  delete from public.recurring_rules where partnership_id = p_id;
  delete from public.funds where partnership_id = p_id;
  delete from public.categories where partnership_id = p_id;
  delete from public.events where partnership_id = p_id;
  delete from public.push_outbox where partnership_id = p_id;
  delete from public.partnerships where id = p_id;
end;
$$;

revoke all on function public.purge_space(uuid)
  from public, anon, authenticated;
grant execute on function public.purge_space(uuid) to service_role;

-- Run once per project after deploying the function:
--   select public.schedule_purge_spaces(
--     'https://<project-ref>.supabase.co/functions/v1/purge-spaces',
--     '<same value as the PUSH_CRON_SECRET function secret>');
-- Calling it again replaces the job. Not callable by app users.
create or replace function public.schedule_purge_spaces(p_url text, p_secret text)
returns bigint
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_job bigint;
begin
  perform cron.unschedule(jobid) from cron.job where jobname = 'purge-spaces';
  select cron.schedule(
    'purge-spaces',
    '17 3 * * *',
    format(
      $job$select net.http_post(url := %L, headers := jsonb_build_object('Content-Type', 'application/json', 'Authorization', %L), body := '{}'::jsonb, timeout_milliseconds := 120000)$job$,
      p_url, 'Bearer ' || p_secret
    )
  ) into v_job;
  return v_job;
end;
$$;

revoke all on function public.schedule_purge_spaces(text, text)
  from public, anon, authenticated;
grant execute on function public.schedule_purge_spaces(text, text) to service_role;
