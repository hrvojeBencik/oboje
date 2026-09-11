-- Twogether M1 schema: profiles, partnerships, and the eight
-- partnership-scoped, synced tables (lists, list_items, attachments,
-- categories, funds, transactions, recurring_rules, events).
--
-- Column names, types and nullability match the Drift schema in
-- lib/core/db/tables/*.dart exactly. Enums are stored as `text` with a
-- `check` constraint, using the snake_case values produced by
-- lib/core/db/converters.dart (SnakeCaseEnumConverter).

create extension if not exists pgcrypto;

-- ---------------------------------------------------------------------
-- profiles
-- ---------------------------------------------------------------------

create table public.profiles (
  user_id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null default '',
  avatar_url text,
  current_partnership_id uuid,
  updated_at timestamptz not null default now()
);

-- ---------------------------------------------------------------------
-- partnerships
-- ---------------------------------------------------------------------

create table public.partnerships (
  id uuid primary key default gen_random_uuid(),
  user1_id uuid not null references auth.users (id),
  user2_id uuid references auth.users (id),
  invite_code text not null,
  invite_expires_at timestamptz not null,
  status text not null check (status in ('pending', 'active', 'archived')),
  currency text not null default 'EUR',
  connected_at timestamptz,
  archived_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index partnerships_invite_code_pending_key
  on public.partnerships (invite_code)
  where status = 'pending';

-- profiles.current_partnership_id can only be added once partnerships
-- exists; nullable, set/cleared by the pairing RPCs below.
alter table public.profiles
  add constraint profiles_current_partnership_id_fkey
  foreign key (current_partnership_id) references public.partnerships (id)
  on delete set null;

-- ---------------------------------------------------------------------
-- lists
-- ---------------------------------------------------------------------

create table public.lists (
  id uuid primary key,
  partnership_id uuid not null references public.partnerships (id),
  created_by uuid not null references auth.users (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  name text not null,
  icon text,
  type text not null check (type in ('simple', 'complex')),
  position integer not null
);

create index lists_partnership_id_updated_at_idx
  on public.lists (partnership_id, updated_at);

-- ---------------------------------------------------------------------
-- list_items
-- ---------------------------------------------------------------------

create table public.list_items (
  id uuid primary key,
  partnership_id uuid not null references public.partnerships (id),
  created_by uuid not null references auth.users (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  list_id uuid not null,
  text text not null,
  is_checked boolean not null default false,
  checked_at timestamptz,
  position integer not null,
  description text,
  url text,
  due_date date,
  estimated_cost bigint,
  assigned_to uuid,
  is_purchased boolean not null default false,
  linked_transaction_id uuid
);

create index list_items_partnership_id_updated_at_idx
  on public.list_items (partnership_id, updated_at);

-- ---------------------------------------------------------------------
-- attachments
-- ---------------------------------------------------------------------

create table public.attachments (
  id uuid primary key,
  partnership_id uuid not null references public.partnerships (id),
  created_by uuid not null references auth.users (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  parent_type text not null check (parent_type in ('list_item', 'transaction')),
  parent_id uuid not null,
  storage_path text,
  width integer not null,
  height integer not null,
  position integer not null
);

create index attachments_partnership_id_updated_at_idx
  on public.attachments (partnership_id, updated_at);

-- ---------------------------------------------------------------------
-- categories
-- ---------------------------------------------------------------------

create table public.categories (
  id uuid primary key,
  partnership_id uuid not null references public.partnerships (id),
  created_by uuid not null references auth.users (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  name text not null,
  icon text not null,
  color text not null,
  kind text not null check (kind in ('expense', 'income'))
);

create index categories_partnership_id_updated_at_idx
  on public.categories (partnership_id, updated_at);

-- ---------------------------------------------------------------------
-- funds
-- ---------------------------------------------------------------------

create table public.funds (
  id uuid primary key,
  partnership_id uuid not null references public.partnerships (id),
  created_by uuid not null references auth.users (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  name text not null,
  icon text not null,
  target_amount bigint,
  deadline date
);

create index funds_partnership_id_updated_at_idx
  on public.funds (partnership_id, updated_at);

-- ---------------------------------------------------------------------
-- transactions
-- ---------------------------------------------------------------------

create table public.transactions (
  id uuid primary key,
  partnership_id uuid not null references public.partnerships (id),
  created_by uuid not null references auth.users (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  amount bigint not null,
  type text not null check (type in ('expense', 'income', 'fund_deposit', 'fund_withdrawal')),
  category_id uuid,
  fund_id uuid,
  paid_by text not null check (paid_by in ('user1', 'user2', 'shared')),
  occurred_on date not null,
  note text,
  recurring_rule_id uuid,
  source_item_id uuid
);

create index transactions_partnership_id_updated_at_idx
  on public.transactions (partnership_id, updated_at);

create unique index transactions_recurring_occurred
  on public.transactions (recurring_rule_id, occurred_on)
  where recurring_rule_id is not null;

-- ---------------------------------------------------------------------
-- recurring_rules
-- ---------------------------------------------------------------------

create table public.recurring_rules (
  id uuid primary key,
  partnership_id uuid not null references public.partnerships (id),
  created_by uuid not null references auth.users (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  amount bigint not null,
  type text not null check (type in ('expense', 'income', 'fund_deposit', 'fund_withdrawal')),
  category_id uuid,
  fund_id uuid,
  paid_by text not null check (paid_by in ('user1', 'user2', 'shared')),
  note text,
  frequency text not null check (frequency in ('weekly', 'monthly', 'yearly')),
  next_run_on date not null,
  is_active boolean not null default true
);

create index recurring_rules_partnership_id_updated_at_idx
  on public.recurring_rules (partnership_id, updated_at);

-- ---------------------------------------------------------------------
-- events
-- ---------------------------------------------------------------------

create table public.events (
  id uuid primary key,
  partnership_id uuid not null references public.partnerships (id),
  created_by uuid not null references auth.users (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  title text not null,
  starts_at timestamptz not null,
  ends_at timestamptz,
  all_day boolean not null default false,
  location text,
  category text,
  reminder_minutes integer,
  is_pinned boolean not null default false
);

create index events_partnership_id_updated_at_idx
  on public.events (partnership_id, updated_at);

-- ---------------------------------------------------------------------
-- updated_at trigger: server time wins for last-write-wins sync
-- ---------------------------------------------------------------------

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger set_updated_at before update on public.profiles
  for each row execute function public.set_updated_at();

create trigger set_updated_at before update on public.partnerships
  for each row execute function public.set_updated_at();

create trigger set_updated_at before update on public.lists
  for each row execute function public.set_updated_at();

create trigger set_updated_at before update on public.list_items
  for each row execute function public.set_updated_at();

create trigger set_updated_at before update on public.attachments
  for each row execute function public.set_updated_at();

create trigger set_updated_at before update on public.categories
  for each row execute function public.set_updated_at();

create trigger set_updated_at before update on public.funds
  for each row execute function public.set_updated_at();

create trigger set_updated_at before update on public.transactions
  for each row execute function public.set_updated_at();

create trigger set_updated_at before update on public.recurring_rules
  for each row execute function public.set_updated_at();

create trigger set_updated_at before update on public.events
  for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------------
-- auth.users -> profiles bootstrap trigger
-- ---------------------------------------------------------------------

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (user_id, display_name)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', new.raw_user_meta_data ->> 'name', '')
  )
  on conflict (user_id) do nothing;
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------------------------------------------------------------------
-- Realtime publication
-- ---------------------------------------------------------------------

do $$
begin
  alter publication supabase_realtime add table public.partnerships;
exception
  when duplicate_object then null;
end;
$$;

do $$
begin
  alter publication supabase_realtime add table public.lists;
exception
  when duplicate_object then null;
end;
$$;

do $$
begin
  alter publication supabase_realtime add table public.list_items;
exception
  when duplicate_object then null;
end;
$$;

do $$
begin
  alter publication supabase_realtime add table public.attachments;
exception
  when duplicate_object then null;
end;
$$;

do $$
begin
  alter publication supabase_realtime add table public.categories;
exception
  when duplicate_object then null;
end;
$$;

do $$
begin
  alter publication supabase_realtime add table public.funds;
exception
  when duplicate_object then null;
end;
$$;

do $$
begin
  alter publication supabase_realtime add table public.transactions;
exception
  when duplicate_object then null;
end;
$$;

do $$
begin
  alter publication supabase_realtime add table public.recurring_rules;
exception
  when duplicate_object then null;
end;
$$;

do $$
begin
  alter publication supabase_realtime add table public.events;
exception
  when duplicate_object then null;
end;
$$;

alter table public.partnerships replica identity full;
alter table public.lists replica identity full;
alter table public.list_items replica identity full;
alter table public.attachments replica identity full;
alter table public.categories replica identity full;
alter table public.funds replica identity full;
alter table public.transactions replica identity full;
alter table public.recurring_rules replica identity full;
alter table public.events replica identity full;
