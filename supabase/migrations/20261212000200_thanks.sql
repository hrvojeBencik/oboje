-- One-tap thank-yous between the two partners ("thanks for the groceries").
--
-- `thanks` is a synced, partnership-scoped table like events: created_by is
-- the sender (the "from" side), to_user the partner who is thanked. One live
-- thank-you per sender and target (list_items | transaction | event).
-- Additive and idempotent.
--
-- It also extends the partner push (20260925000100_push.sql,
-- 20261129000100_event_personal.sql): a `thanks` kind in push_outbox, a
-- per-type switch in notification_prefs (default on) and an insert trigger.

create table if not exists public.thanks (
  id uuid primary key,
  -- Cascade so purge_space() (which deletes the partnership last) needs no
  -- change.
  partnership_id uuid not null references public.partnerships (id) on delete cascade,
  -- Sender. Like the other created_by columns it has no foreign key to
  -- auth.users (delete_account() leaves rows as they are).
  created_by uuid not null,
  to_user uuid not null,
  target_kind text not null
    check (target_kind in ('list_items', 'transaction', 'event')),
  target_id uuid not null,
  target_label text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create index if not exists thanks_partnership_id_updated_at_idx
  on public.thanks (partnership_id, updated_at);

create unique index if not exists thanks_one_per_target_idx
  on public.thanks (created_by, target_kind, target_id)
  where deleted_at is null;

drop trigger if exists set_updated_at on public.thanks;
create trigger set_updated_at before update on public.thanks
  for each row execute function public.set_updated_at();

alter table public.thanks enable row level security;

drop policy if exists "thanks_select" on public.thanks;
create policy "thanks_select" on public.thanks
  for select using (partnership_id in (select public.my_partnership_ids()));

-- Only to the other member of the partnership, only as yourself.
drop policy if exists "thanks_insert" on public.thanks;
create policy "thanks_insert" on public.thanks
  for insert with check (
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

-- Soft delete is an update; only the sender may take a thank-you back.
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
  );

do $$
begin
  alter publication supabase_realtime add table public.thanks;
exception
  when duplicate_object then null;
end;
$$;

alter table public.thanks replica identity full;

-- ---------------------------------------------------------------------
-- Push
-- ---------------------------------------------------------------------

alter table public.notification_prefs
  add column if not exists thanks boolean not null default true;

-- enqueue_push(): body copied from 20261129000100_event_personal.sql; the
-- changes are the `thanks` branch and the all-day rule under events.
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
          -- 1.0.1 rewrites an all-day event's start from the creator's local
          -- midnight to 12:00 UTC of the same day. That is not a move.
          or (new.starts_at is distinct from old.starts_at
              and not (
                new.all_day and old.all_day
                and (new.starts_at at time zone 'UTC')::time = '12:00'
                and (old.starts_at at time zone 'UTC')::time <> '12:00'
                and (new.starts_at at time zone 'UTC')::date
                  = ((old.starts_at at time zone 'UTC') + interval '12 hours')::date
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

drop trigger if exists push_thanks on public.thanks;
create trigger push_thanks
  after insert on public.thanks
  for each row execute function public.enqueue_push();
