-- Account deletion (App Store guideline 5.1.1(v), Google Play account
-- deletion policy).
--
-- public.delete_account() erases the calling user's account and nothing
-- else. It is idempotent: calling it for a user that is already gone
-- (retry after a dropped connection) is a no-op.
--
-- Foreign keys to auth.users
-- --------------------------
-- Every `created_by` column (lists, list_items, attachments, categories,
-- funds, transactions, recurring_rules, events) and
-- partnerships.user1_id / user2_id reference auth.users (id) with the
-- default NO ACTION, so deleting the auth user would fail as soon as the
-- user has authored anything. The columns are NOT NULL and the client
-- (lib/core/db/remote_json.dart, the Drift tables) parses them as
-- non-null strings, and `paid_by` ('user1' | 'user2' | 'shared') is only
-- meaningful while partnerships.user1_id / user2_id keep their slot.
-- So the rows must stay exactly as they are, which means the only change
-- that keeps the partner's data readable without touching a single data
-- row (and therefore without bumping updated_at and re-syncing the whole
-- partnership) is to drop these referential constraints. The stored uuid
-- becomes an opaque author id: no profile, e-mail or auth record exists
-- for it any more, so it identifies nobody. Integrity is still enforced
-- on write: the insert policies require created_by = auth.uid() and the
-- pairing RPCs set user1_id/user2_id from auth.uid().
--
-- Not changed: profiles.user_id references auth.users on delete cascade,
-- but the profile is deleted explicitly below first, so the display name
-- and avatar_url are erased even if that constraint ever changes.

do $$
declare
  v_table text;
begin
  foreach v_table in array array[
    'lists', 'list_items', 'attachments', 'categories',
    'funds', 'transactions', 'recurring_rules', 'events'
  ] loop
    execute format(
      'alter table public.%I drop constraint if exists %I',
      v_table, v_table || '_created_by_fkey'
    );
  end loop;
end;
$$;

alter table public.partnerships
  drop constraint if exists partnerships_user1_id_fkey;
alter table public.partnerships
  drop constraint if exists partnerships_user2_id_fkey;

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

  -- End the user's partnership(s) exactly as disconnect_partnership()
  -- does: status -> archived, both profiles detached. The archived
  -- partnership and everything in it stays readable by the partner (the
  -- select policies use my_partnership_ids(), which includes archived
  -- ones), and the partner falls back to the pairing state. A pending
  -- (never joined) partnership is archived too so its invite code
  -- stops working.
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

  -- The user's own personal data.
  delete from public.profiles where user_id = v_uid;

  -- Removes identities, sessions and refresh tokens by cascade. Rows in
  -- the shared tables keep their (now orphaned) author uuid, see above.
  delete from auth.users where id = v_uid;
end;
$$;

revoke all on function public.delete_account() from public, anon;
grant execute on function public.delete_account() to authenticated;
