-- Per-expense split: user1's share of the amount in basis points
-- (5000 = split in half, 10000 = user1 bears all of it, 0 = user2 does).
-- Existing rows keep the old meaning (split in half) through the default.
alter table public.transactions
  add column user1_share_bps integer not null default 5000;
alter table public.transactions
  add constraint transactions_user1_share_bps_check
  check (user1_share_bps between 0 and 10000);
