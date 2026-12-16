-- Thumbs up / down (and an optional comment) on receipt and list scan
-- results, so we can see how on-device scanning does across shops,
-- handwriting and languages. Nothing from the photo is stored.
--
-- One row per scan: the app generates the id, so changing the thumb or
-- adding a comment upserts the same row. Rows belong to the user, not the
-- space, and go with the account (delete_account() deletes auth.users).
-- Additive and idempotent.

create table if not exists public.scan_feedback (
  id uuid primary key,
  user_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  kind text not null check (kind in ('receipt', 'list')),
  rating text not null check (rating in ('up', 'down')),
  comment text check (char_length(comment) <= 1000),
  -- What the parser found: found | partial | none (receipts), found | none
  -- (lists). Same values as the scan.finished analytics signal.
  outcome text check (outcome in ('found', 'partial', 'none')),
  -- How many items a list scan found.
  items integer check (items >= 0),
  platform text,
  locale text,
  app_version text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists scan_feedback_kind_created_at_idx
  on public.scan_feedback (kind, created_at desc);

create index if not exists scan_feedback_user_id_idx
  on public.scan_feedback (user_id);

drop trigger if exists set_updated_at on public.scan_feedback;
create trigger set_updated_at before update on public.scan_feedback
  for each row execute function public.set_updated_at();

alter table public.scan_feedback enable row level security;

-- Own rows only. Select is needed for the upsert (on conflict do update).
drop policy if exists "scan_feedback_select" on public.scan_feedback;
create policy "scan_feedback_select" on public.scan_feedback
  for select using (user_id = auth.uid());

drop policy if exists "scan_feedback_insert" on public.scan_feedback;
create policy "scan_feedback_insert" on public.scan_feedback
  for insert with check (user_id = auth.uid());

drop policy if exists "scan_feedback_update" on public.scan_feedback;
create policy "scan_feedback_update" on public.scan_feedback
  for update using (user_id = auth.uid()) with check (user_id = auth.uid());

revoke all on public.scan_feedback from anon;

-- For the dashboard / SQL editor (service role): how each kind is doing.
create or replace view public.scan_feedback_summary
with (security_invoker = true) as
select
  kind,
  outcome,
  locale,
  date_trunc('week', created_at)::date as week,
  count(*) filter (where rating = 'up') as up,
  count(*) filter (where rating = 'down') as down,
  count(*) filter (where comment is not null and comment <> '') as comments
from public.scan_feedback
group by kind, outcome, locale, date_trunc('week', created_at);

revoke all on public.scan_feedback_summary from anon, authenticated;
