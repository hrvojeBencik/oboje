-- The partner keeps the shared space when the other deletes their account.
--
-- Until now delete_account() archived a couple's space, so the remaining
-- partner lost the pairing and fell back to an empty new space while the
-- shared lists, money and dates sat archived until the 30-day purge.
--
-- New behaviour, for an ACTIVE partnership of the deleting user A with B:
--
--   * The space (same partnerships.id, so every list, item, transaction,
--     fund, rule, category, event and attachment stays attached, plus
--     currency, monthly_budget_cents and the Plus entitlement) becomes B's
--     solo space, the shape create_partnership() makes: status 'pending',
--     user1_id = B, user2_id null, connected_at null, a fresh invite code
--     valid for 24 hours. B's profile keeps pointing at it.
--   * paid_by ('user1' | 'user2' | 'shared') and transactions.user1_share_bps
--     are relative to user1. When B was user2 they are mirrored on
--     transactions and recurring_rules, exactly as join_partnership() does
--     when it swaps sides (20261129000400_solo_spaces.sql). What A paid
--     stays attributed to "the other person" (the user2 slot, now empty).
--     Every touched row gets a new updated_at (set_updated_at trigger), which
--     is what makes B's phone pull the remapped rows on its next sync.
--   * A's "Just me" events (events.is_personal and created_by = A) stay
--     visible to B under the select policy, so they are erased here: soft
--     deleted (B's phone learns of it through sync) with title, location and
--     category blanked. They stay a tombstone: no text of A's remains.
--   * A's own data goes as before: push tokens, notification prefs, outbox
--     rows, Apple token, profile, auth user. The avatar file is removed by
--     the app through the Storage API before this runs (20261129000200).
--
-- A pending (solo) partnership of A is archived as before, and A's profile
-- is detached. Spaces archived earlier are untouched: an orphaned one is
-- purged by orphaned_space_ids() after 30 days; the kept space is 'pending',
-- is B's current space and has a living member, so it is never purged.
--
-- Order inside the function matters: the status is switched to 'pending'
-- before the data rows are updated, so push_partner_of() (active only)
-- finds no recipient and the push triggers on transactions / events enqueue
-- nothing for the remap.
--
-- Body is the one of 20260927000100_apple_tokens.sql with the branch for
-- an active partnership added. Signature, security definer and grants are
-- as before.

create or replace function public.delete_account()
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_uid uuid := auth.uid();
  v_partnership record;
  v_keeper uuid;
  v_swap boolean;
  v_code text;
  v_alphabet text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  v_attempt int;
  v_i int;
begin
  if v_uid is null then
    raise exception using message = 'not_authenticated';
  end if;

  for v_partnership in
    select id, user1_id, user2_id, status
    from public.partnerships
    where (user1_id = v_uid or user2_id = v_uid)
      and status in ('pending', 'active')
    for update
  loop
    if v_partnership.status = 'active' and v_partnership.user2_id is not null then
      -- The partner keeps the space as their own solo space.
      v_keeper := case
        when v_partnership.user1_id = v_uid then v_partnership.user2_id
        else v_partnership.user1_id
      end;
      -- The leaver was user1, so the keeper moves from the user2 slot to user1.
      v_swap := v_partnership.user1_id = v_uid;

      v_attempt := 0;
      loop
        v_attempt := v_attempt + 1;
        v_code := '';
        for v_i in 1..6 loop
          v_code := v_code || substr(v_alphabet, 1 + floor(random() * length(v_alphabet))::int, 1);
        end loop;

        begin
          update public.partnerships
          set user1_id = v_keeper,
              user2_id = null,
              status = 'pending',
              connected_at = null,
              archived_at = null,
              invite_code = v_code,
              invite_expires_at = now() + interval '24 hours'
          where id = v_partnership.id;
          exit;
        exception when unique_violation then
          if v_attempt >= 20 then
            raise exception using message = 'code_generation_failed';
          end if;
        end;
      end loop;

      if v_swap then
        update public.transactions
        set paid_by = case paid_by
              when 'user1' then 'user2'
              when 'user2' then 'user1'
              else paid_by
            end,
            user1_share_bps = 10000 - user1_share_bps
        where partnership_id = v_partnership.id;

        update public.recurring_rules
        set paid_by = case paid_by
              when 'user1' then 'user2'
              when 'user2' then 'user1'
              else paid_by
            end
        where partnership_id = v_partnership.id;
      end if;

      -- The leaver's "Just me" events: tombstone, no text left.
      update public.events
      set deleted_at = coalesce(deleted_at, now()),
          title = '',
          location = null,
          category = null
      where partnership_id = v_partnership.id
        and is_personal
        and created_by = v_uid;

      update public.profiles
      set current_partnership_id = v_partnership.id
      where user_id = v_keeper;
    else
      -- A pending (solo) space, or an active one without a second member:
      -- archive it so its invite code stops working, detach the profiles.
      update public.partnerships
      set status = 'archived', archived_at = now()
      where id = v_partnership.id;

      update public.profiles
      set current_partnership_id = null
      where user_id in (v_partnership.user1_id, v_partnership.user2_id)
        and current_partnership_id = v_partnership.id;
    end if;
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
