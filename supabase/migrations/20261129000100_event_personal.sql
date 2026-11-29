-- Personal ("just me") calendar events. A personal event stays
-- visible to the partner (select policy unchanged) but only its creator may
-- change or soft-delete it, and it sends no partner push.
--
-- Additive and idempotent. A 1.1 client never sends is_personal (its outbox
-- sends only the columns it changed), so its events stay shared; it also
-- cannot edit a partner's personal event, because RLS rejects the update.

alter table public.events
  add column if not exists is_personal boolean not null default false;

-- Shared events: either partner may update. Personal events: the creator
-- only. Soft delete is an update, so it is covered too. The with check keeps
-- an editor from flipping someone else's event, or taking it over.
drop policy if exists "events_update" on public.events;
create policy "events_update" on public.events
  for update
  using (
    partnership_id in (select public.my_active_partnership_ids())
    and (not is_personal or created_by = auth.uid())
  )
  with check (
    partnership_id in (select public.my_active_partnership_ids())
    and (not is_personal or created_by = auth.uid())
  );

-- enqueue_push(): body copied from 20260925000100_push.sql; the only change
-- is the is_personal early return in the events branch.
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
    -- A "just me" event is visible to the partner but not worth a push.
    if new.is_personal then return new; end if;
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


