-- Sign in with Apple refresh tokens, kept so the token can be revoked at
-- Apple when the account is deleted (App Store guideline 5.1.1(v)).
-- Written and read only by the apple-auth Edge Function with the service
-- role. RLS is on with no policies, so no client can touch the table.
-- Like device_tokens, user_id has no foreign key to auth.users:
-- delete_account() removes the row itself, below.

create table if not exists public.apple_tokens (
  user_id uuid primary key,
  refresh_token text not null,
  updated_at timestamptz not null default now()
);

alter table public.apple_tokens enable row level security;

-- ---------------------------------------------------------------------
-- delete_account(): new version (20260925000100 stays as it is) that also
-- erases the stored Apple token.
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
  delete from public.apple_tokens where user_id = v_uid;

  delete from public.profiles where user_id = v_uid;
  delete from auth.users where id = v_uid;
end;
$$;

revoke all on function public.delete_account() from public, anon;
grant execute on function public.delete_account() to authenticated;
