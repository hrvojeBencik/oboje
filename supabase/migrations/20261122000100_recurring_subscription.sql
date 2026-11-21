-- Recurring expenses can be marked as subscriptions (Oboje 1.1), shown in
-- their own section of the Recurring screen. Only a label: materializing
-- is unchanged. Additive and idempotent. RLS needs no change: the
-- recurring_rules policies are row-level and cover every column.
--
-- A 1.0 client never sends this column (its outbox sends only the columns
-- it changed), so its edits keep the flag a 1.1 partner set.

alter table public.recurring_rules
  add column if not exists is_subscription boolean not null default false;
