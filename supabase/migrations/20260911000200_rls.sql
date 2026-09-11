-- Twogether M1 row-level security.
--
-- Helper functions run as security definer so they can read the
-- partnerships table for the current user regardless of the RLS
-- policies defined below (avoids recursive-policy issues).

create or replace function public.my_partnership_ids()
returns setof uuid
language sql
stable
security definer
set search_path = public
as $$
  select id from public.partnerships
  where user1_id = auth.uid() or user2_id = auth.uid()
$$;

create or replace function public.my_active_partnership_ids()
returns setof uuid
language sql
stable
security definer
set search_path = public
as $$
  select id from public.partnerships
  where (user1_id = auth.uid() or user2_id = auth.uid())
    and status = 'active'
$$;

alter table public.profiles enable row level security;
alter table public.partnerships enable row level security;
alter table public.lists enable row level security;
alter table public.list_items enable row level security;
alter table public.attachments enable row level security;
alter table public.categories enable row level security;
alter table public.funds enable row level security;
alter table public.transactions enable row level security;
alter table public.recurring_rules enable row level security;
alter table public.events enable row level security;

-- ---------------------------------------------------------------------
-- profiles
-- ---------------------------------------------------------------------

create policy "profiles_select" on public.profiles
  for select using (
    user_id = auth.uid()
    or user_id in (
      select user1_id from public.partnerships where id in (select public.my_partnership_ids())
    )
    or user_id in (
      select user2_id from public.partnerships where id in (select public.my_partnership_ids())
    )
  );

create policy "profiles_update" on public.profiles
  for update using (user_id = auth.uid());

-- No insert/delete policy: rows are created by the handle_new_user
-- trigger (security definer) and never explicitly deleted.

-- ---------------------------------------------------------------------
-- partnerships
-- ---------------------------------------------------------------------

create policy "partnerships_select" on public.partnerships
  for select using (id in (select public.my_partnership_ids()));

-- No insert/update/delete policy: all mutations go through the
-- security definer RPCs in 20260911000300_functions.sql.

-- ---------------------------------------------------------------------
-- partnership-scoped tables
-- ---------------------------------------------------------------------

create policy "lists_select" on public.lists
  for select using (partnership_id in (select public.my_partnership_ids()));
create policy "lists_insert" on public.lists
  for insert with check (
    partnership_id in (select public.my_active_partnership_ids())
    and created_by = auth.uid()
  );
create policy "lists_update" on public.lists
  for update using (partnership_id in (select public.my_active_partnership_ids()));

create policy "list_items_select" on public.list_items
  for select using (partnership_id in (select public.my_partnership_ids()));
create policy "list_items_insert" on public.list_items
  for insert with check (
    partnership_id in (select public.my_active_partnership_ids())
    and created_by = auth.uid()
  );
create policy "list_items_update" on public.list_items
  for update using (partnership_id in (select public.my_active_partnership_ids()));

create policy "attachments_select" on public.attachments
  for select using (partnership_id in (select public.my_partnership_ids()));
create policy "attachments_insert" on public.attachments
  for insert with check (
    partnership_id in (select public.my_active_partnership_ids())
    and created_by = auth.uid()
  );
create policy "attachments_update" on public.attachments
  for update using (partnership_id in (select public.my_active_partnership_ids()));

create policy "categories_select" on public.categories
  for select using (partnership_id in (select public.my_partnership_ids()));
create policy "categories_insert" on public.categories
  for insert with check (
    partnership_id in (select public.my_active_partnership_ids())
    and created_by = auth.uid()
  );
create policy "categories_update" on public.categories
  for update using (partnership_id in (select public.my_active_partnership_ids()));

create policy "funds_select" on public.funds
  for select using (partnership_id in (select public.my_partnership_ids()));
create policy "funds_insert" on public.funds
  for insert with check (
    partnership_id in (select public.my_active_partnership_ids())
    and created_by = auth.uid()
  );
create policy "funds_update" on public.funds
  for update using (partnership_id in (select public.my_active_partnership_ids()));

create policy "transactions_select" on public.transactions
  for select using (partnership_id in (select public.my_partnership_ids()));
create policy "transactions_insert" on public.transactions
  for insert with check (
    partnership_id in (select public.my_active_partnership_ids())
    and created_by = auth.uid()
  );
create policy "transactions_update" on public.transactions
  for update using (partnership_id in (select public.my_active_partnership_ids()));

create policy "recurring_rules_select" on public.recurring_rules
  for select using (partnership_id in (select public.my_partnership_ids()));
create policy "recurring_rules_insert" on public.recurring_rules
  for insert with check (
    partnership_id in (select public.my_active_partnership_ids())
    and created_by = auth.uid()
  );
create policy "recurring_rules_update" on public.recurring_rules
  for update using (partnership_id in (select public.my_active_partnership_ids()));

create policy "events_select" on public.events
  for select using (partnership_id in (select public.my_partnership_ids()));
create policy "events_insert" on public.events
  for insert with check (
    partnership_id in (select public.my_active_partnership_ids())
    and created_by = auth.uid()
  );
create policy "events_update" on public.events
  for update using (partnership_id in (select public.my_active_partnership_ids()));

-- No delete policy on any partnership-scoped table: soft delete is an
-- update (sets deleted_at), which is covered by the *_update policies.

-- ---------------------------------------------------------------------
-- Storage: attachments bucket
-- ---------------------------------------------------------------------

insert into storage.buckets (id, name, public)
values ('attachments', 'attachments', false)
on conflict do nothing;

create policy "attachments_storage_select" on storage.objects
  for select using (
    bucket_id = 'attachments'
    and (storage.foldername(name))[1] in (select public.my_partnership_ids()::text)
  );

create policy "attachments_storage_insert" on storage.objects
  for insert with check (
    bucket_id = 'attachments'
    and (storage.foldername(name))[1] in (select public.my_active_partnership_ids()::text)
  );

create policy "attachments_storage_update" on storage.objects
  for update using (
    bucket_id = 'attachments'
    and (storage.foldername(name))[1] in (select public.my_active_partnership_ids()::text)
  );

create policy "attachments_storage_delete" on storage.objects
  for delete using (
    bucket_id = 'attachments'
    and (storage.foldername(name))[1] in (select public.my_active_partnership_ids()::text)
  );
