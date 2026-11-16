-- Repeating events: the rule lives on the event row; occurrences are
-- computed on the device and never stored.
--
-- ends_at already exists (schema.sql). For all-day events it holds the
-- LAST covered day at local midnight (end date inclusive); for timed events
-- it is the end instant. The check is "not valid" so existing rows are not
-- re-checked; it applies to every new write.
--
-- No RLS change: events_select / events_insert / events_update are
-- row-level (partnership membership) and cover every column.
alter table public.events
  add column if not exists repeat_rule text not null default 'never',
  add column if not exists repeat_until date;

alter table public.events
  drop constraint if exists events_repeat_rule_check,
  drop constraint if exists events_repeat_until_check,
  drop constraint if exists events_ends_after_start_check;

alter table public.events
  add constraint events_repeat_rule_check
    check (repeat_rule in
      ('never', 'daily', 'weekly', 'every_two_weeks', 'monthly', 'yearly')),
  add constraint events_repeat_until_check
    check (repeat_until is null or repeat_rule <> 'never'),
  add constraint events_ends_after_start_check
    check (ends_at is null or ends_at >= starts_at) not valid;
