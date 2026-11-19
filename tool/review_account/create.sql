-- Oboje app-review demo couple. Run as postgres. Replace __REVIEW_PASSWORD__
-- (appears twice) before running. Aborts if either email already exists.
--
-- user1 = Alex  review@oboje.app          0b0e0000-0000-4000-8000-000000000001
-- user2 = Sam   review-partner@oboje.app  0b0e0000-0000-4000-8000-000000000002
-- partnership   0b0e0000-0000-4000-8000-0000000000a0
--
-- Triggers that fire: on_auth_user_created (profiles row), set_updated_at
-- (updates only), push_list_items / push_transactions / push_events
-- (enqueue_push -> push_outbox rows for the partner). No device_tokens exist
-- for these users so nothing is ever sent; the script still deletes the
-- outbox rows it caused at the end.

begin;

do $$
begin
  if exists (select 1 from auth.users
             where email in ('review@oboje.app', 'review-partner@oboje.app')
                or id in ('0b0e0000-0000-4000-8000-000000000001',
                          '0b0e0000-0000-4000-8000-000000000002')) then
    raise exception 'review accounts already exist; run review_account_delete.sql first';
  end if;
  if exists (select 1 from public.partnerships
             where id = '0b0e0000-0000-4000-8000-0000000000a0') then
    raise exception 'review partnership already exists';
  end if;
end $$;

-- ---------------------------------------------------------------------
-- auth.users + auth.identities
-- ---------------------------------------------------------------------

insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password,
  email_confirmed_at, raw_app_meta_data, raw_user_meta_data,
  created_at, updated_at, last_sign_in_at,
  confirmation_token, recovery_token, email_change_token_new, email_change,
  email_change_token_current, phone_change, phone_change_token,
  reauthentication_token
) values
(
  '00000000-0000-0000-0000-000000000000',
  '0b0e0000-0000-4000-8000-000000000001', 'authenticated', 'authenticated',
  'review@oboje.app', extensions.crypt('__REVIEW_PASSWORD__', extensions.gen_salt('bf')),
  now(), '{"provider":"email","providers":["email"]}',
  '{"name":"Alex","full_name":"Alex","email_verified":true}',
  now(), now(), null,
  '', '', '', '', '', '', '', ''
),
(
  '00000000-0000-0000-0000-000000000000',
  '0b0e0000-0000-4000-8000-000000000002', 'authenticated', 'authenticated',
  'review-partner@oboje.app', extensions.crypt('__REVIEW_PASSWORD__', extensions.gen_salt('bf')),
  now(), '{"provider":"email","providers":["email"]}',
  '{"name":"Sam","full_name":"Sam","email_verified":true}',
  now(), now(), null,
  '', '', '', '', '', '', '', ''
);

-- auth.identities.email is a generated column: not inserted.
insert into auth.identities (
  id, user_id, provider_id, provider, identity_data,
  last_sign_in_at, created_at, updated_at
) values
(
  gen_random_uuid(), '0b0e0000-0000-4000-8000-000000000001',
  '0b0e0000-0000-4000-8000-000000000001', 'email',
  '{"sub":"0b0e0000-0000-4000-8000-000000000001","email":"review@oboje.app","email_verified":true,"phone_verified":false}',
  now(), now(), now()
),
(
  gen_random_uuid(), '0b0e0000-0000-4000-8000-000000000002',
  '0b0e0000-0000-4000-8000-000000000002', 'email',
  '{"sub":"0b0e0000-0000-4000-8000-000000000002","email":"review-partner@oboje.app","email_verified":true,"phone_verified":false}',
  now(), now(), now()
);

-- ---------------------------------------------------------------------
-- profiles (handle_new_user already inserted them; make sure + names)
-- ---------------------------------------------------------------------

insert into public.profiles (user_id, display_name) values
  ('0b0e0000-0000-4000-8000-000000000001', 'Alex'),
  ('0b0e0000-0000-4000-8000-000000000002', 'Sam')
on conflict (user_id) do update set display_name = excluded.display_name;

-- ---------------------------------------------------------------------
-- active partnership (plus_until / plus_source stay NULL)
-- ---------------------------------------------------------------------

insert into public.partnerships (
  id, user1_id, user2_id, invite_code, invite_expires_at, status, currency,
  connected_at, created_at
) values (
  '0b0e0000-0000-4000-8000-0000000000a0',
  '0b0e0000-0000-4000-8000-000000000001',
  '0b0e0000-0000-4000-8000-000000000002',
  'REVIEW', now(), 'active', 'EUR',
  now() - interval '45 days', now() - interval '45 days'
);

update public.profiles
set current_partnership_id = '0b0e0000-0000-4000-8000-0000000000a0'
where user_id in ('0b0e0000-0000-4000-8000-000000000001',
                  '0b0e0000-0000-4000-8000-000000000002');

-- ---------------------------------------------------------------------
-- categories (same 9 defaults join_partnership creates)
-- ---------------------------------------------------------------------

insert into public.categories (id, partnership_id, created_by, name, icon, color, kind) values
  ('0b0e0000-0000-4000-8000-0000000000c1','0b0e0000-0000-4000-8000-0000000000a0','0b0e0000-0000-4000-8000-000000000001','Groceries','cart','#4A6B5D','expense'),
  ('0b0e0000-0000-4000-8000-0000000000c2','0b0e0000-0000-4000-8000-0000000000a0','0b0e0000-0000-4000-8000-000000000001','Home','home','#D89A88','expense'),
  ('0b0e0000-0000-4000-8000-0000000000c3','0b0e0000-0000-4000-8000-0000000000a0','0b0e0000-0000-4000-8000-000000000001','Bills','receipt','#7A6F68','expense'),
  ('0b0e0000-0000-4000-8000-0000000000c4','0b0e0000-0000-4000-8000-0000000000a0','0b0e0000-0000-4000-8000-000000000001','Fun','party','#9C5A46','expense'),
  ('0b0e0000-0000-4000-8000-0000000000c5','0b0e0000-0000-4000-8000-0000000000a0','0b0e0000-0000-4000-8000-000000000001','Transport','car','#2C221E','expense'),
  ('0b0e0000-0000-4000-8000-0000000000c6','0b0e0000-0000-4000-8000-0000000000a0','0b0e0000-0000-4000-8000-000000000001','Health','heart','#B5513F','expense'),
  ('0b0e0000-0000-4000-8000-0000000000c7','0b0e0000-0000-4000-8000-0000000000a0','0b0e0000-0000-4000-8000-000000000001','Gifts','gift','#D89A88','expense'),
  ('0b0e0000-0000-4000-8000-0000000000c8','0b0e0000-0000-4000-8000-0000000000a0','0b0e0000-0000-4000-8000-000000000001','Salary','wallet','#4A6B5D','income'),
  ('0b0e0000-0000-4000-8000-0000000000c9','0b0e0000-0000-4000-8000-0000000000a0','0b0e0000-0000-4000-8000-000000000001','Other','plus','#7A6F68','income');

-- ---------------------------------------------------------------------
-- lists (type: 'simple' | 'complex'; icon left null)
-- ---------------------------------------------------------------------

insert into public.lists (id, partnership_id, created_by, name, type, position, budget_minor) values
  ('0b0e0000-0000-4000-8000-0000000000b1','0b0e0000-0000-4000-8000-0000000000a0','0b0e0000-0000-4000-8000-000000000001','Groceries','complex',0, 6000),
  ('0b0e0000-0000-4000-8000-0000000000b2','0b0e0000-0000-4000-8000-0000000000a0','0b0e0000-0000-4000-8000-000000000002','Weekend trip','simple',1, null),
  ('0b0e0000-0000-4000-8000-0000000000b3','0b0e0000-0000-4000-8000-0000000000a0','0b0e0000-0000-4000-8000-000000000001','Home','simple',2, null);

-- Groceries (complex: estimated_cost in minor units). 2 checked.
insert into public.list_items
  (id, partnership_id, created_by, list_id, text, is_checked, checked_at, checked_by, position, estimated_cost, created_at)
select ('0b0e0000-0000-4000-8000-0000000001' || lpad(n::text, 2, '0'))::uuid,
       '0b0e0000-0000-4000-8000-0000000000a0',
       case when n % 2 = 0 then '0b0e0000-0000-4000-8000-000000000002'::uuid else '0b0e0000-0000-4000-8000-000000000001'::uuid end,
       '0b0e0000-0000-4000-8000-0000000000b1',
       t, chk,
       case when chk then now() - interval '2 hours' end,
       case when chk then '0b0e0000-0000-4000-8000-000000000002'::uuid end,
       n - 1, cost, now() - interval '1 day'
from (values
  (1, 'Oat milk',            true,  229),
  (2, 'Sourdough bread',     true,  349),
  (3, 'Cherry tomatoes',     false, 299),
  (4, 'Pasta',               false, 189),
  (5, 'Greek yogurt',        false, 399),
  (6, 'Olive oil',           false, 899),
  (7, 'Coffee beans',        false, 1099),
  (8, 'Dark chocolate',      false, 249)
) as v(n, t, chk, cost);

insert into public.list_items
  (id, partnership_id, created_by, list_id, text, position, created_at)
select ('0b0e0000-0000-4000-8000-0000000002' || lpad(n::text, 2, '0'))::uuid,
       '0b0e0000-0000-4000-8000-0000000000a0',
       '0b0e0000-0000-4000-8000-000000000002',
       '0b0e0000-0000-4000-8000-0000000000b2', t, n - 1, now() - interval '2 days'
from (values
  (1, 'Book the train tickets'),
  (2, 'Pack hiking shoes'),
  (3, 'Reserve dinner on Saturday'),
  (4, 'Charge the camera')
) as v(n, t);

insert into public.list_items
  (id, partnership_id, created_by, list_id, text, position, created_at)
select ('0b0e0000-0000-4000-8000-0000000003' || lpad(n::text, 2, '0'))::uuid,
       '0b0e0000-0000-4000-8000-0000000000a0',
       '0b0e0000-0000-4000-8000-000000000001',
       '0b0e0000-0000-4000-8000-0000000000b3', t, n - 1, now() - interval '3 days'
from (values
  (1, 'Fix the bathroom shelf'),
  (2, 'Buy a plant for the balcony'),
  (3, 'Replace the hallway light bulb')
) as v(n, t);

-- ---------------------------------------------------------------------
-- fund: Summer holiday, target 1500.00 (150000 minor)
-- ---------------------------------------------------------------------

insert into public.funds (id, partnership_id, created_by, name, icon, target_amount, deadline) values
  ('0b0e0000-0000-4000-8000-0000000000f1','0b0e0000-0000-4000-8000-0000000000a0',
   '0b0e0000-0000-4000-8000-000000000001','Summer holiday','plane',150000,
   (date_trunc('year', current_date) + interval '1 year' + interval '5 months')::date);

-- ---------------------------------------------------------------------
-- recurring rule (monthly rent share, next run first of next month)
-- ---------------------------------------------------------------------

insert into public.recurring_rules
  (id, partnership_id, created_by, amount, type, category_id, paid_by, note, frequency, next_run_on, is_active)
values
  ('0b0e0000-0000-4000-8000-0000000000e1','0b0e0000-0000-4000-8000-0000000000a0',
   '0b0e0000-0000-4000-8000-000000000001', 7500, 'expense',
   '0b0e0000-0000-4000-8000-0000000000c3', 'user1', 'Internet and streaming', 'monthly',
   (date_trunc('month', current_date) + interval '1 month')::date, true);

-- ---------------------------------------------------------------------
-- transactions (amounts in minor units; user1 = Alex, user2 = Sam)
-- d = days relative to the first of the current month (clamped to today),
-- negative = last month.
-- ---------------------------------------------------------------------

insert into public.transactions
  (id, partnership_id, created_by, amount, type, category_id, fund_id,
   paid_by, occurred_on, note, recurring_rule_id)
select ('0b0e0000-0000-4000-8000-0000000004' || lpad(n::text, 2, '0'))::uuid,
       '0b0e0000-0000-4000-8000-0000000000a0',
       case when pb = 'user2' then '0b0e0000-0000-4000-8000-000000000002'::uuid
            else '0b0e0000-0000-4000-8000-000000000001'::uuid end,
       amt, ty, cat, fnd, pb,
       case when mo = 'last'
            then (date_trunc('month', current_date) - interval '1 month')::date + d
            else least(current_date, date_trunc('month', current_date)::date + d) end,
       note, rr
from (values
  -- last month
  (1,  'expense', '0b0e0000-0000-4000-8000-0000000000c1'::uuid, null::uuid, 'user1', 'last',  3,  6420, 'Weekly shop',            null::uuid),
  (2,  'expense', '0b0e0000-0000-4000-8000-0000000000c3'::uuid, null::uuid, 'user1', 'last',  1,  7500, 'Internet and streaming', '0b0e0000-0000-4000-8000-0000000000e1'::uuid),
  (3,  'expense', '0b0e0000-0000-4000-8000-0000000000c4'::uuid, null::uuid, 'user2', 'last', 12,  5800, 'Cinema and dinner',     null),
  (4,  'expense', '0b0e0000-0000-4000-8000-0000000000c5'::uuid, null::uuid, 'user2', 'last', 20,  3200, 'Train tickets',         null),
  (5,  'fund_deposit', null, '0b0e0000-0000-4000-8000-0000000000f1'::uuid, 'user1', 'last', 25, 20000, 'Holiday savings',      null),
  -- this month
  (6,  'expense', '0b0e0000-0000-4000-8000-0000000000c3'::uuid, null::uuid, 'user1', 'this',  0,  7500, 'Internet and streaming', '0b0e0000-0000-4000-8000-0000000000e1'::uuid),
  (7,  'expense', '0b0e0000-0000-4000-8000-0000000000c1'::uuid, null::uuid, 'user2', 'this',  2,  4875, 'Farmers market',         null),
  (8,  'expense', '0b0e0000-0000-4000-8000-0000000000c2'::uuid, null::uuid, 'user1', 'this',  4,  3990, 'Bathroom shelf and screws', null),
  (9,  'expense', '0b0e0000-0000-4000-8000-0000000000c6'::uuid, null::uuid, 'user2', 'this',  6,  1850, 'Pharmacy',               null),
  (10, 'expense', '0b0e0000-0000-4000-8000-0000000000c1'::uuid, null::uuid, 'user1', 'this',  9,  5630, 'Supermarket',            null),
  (11, 'fund_deposit', null, '0b0e0000-0000-4000-8000-0000000000f1'::uuid, 'user2', 'this', 3, 15000, 'Holiday savings',       null),
  (12, 'fund_deposit', null, '0b0e0000-0000-4000-8000-0000000000f1'::uuid, 'user1', 'this', 8, 10000, 'Holiday savings',       null)
) as v(n, ty, cat, fnd, pb, mo, d, amt, note, rr);

-- ---------------------------------------------------------------------
-- events (next two weeks). reminder_minutes null.
-- ---------------------------------------------------------------------

insert into public.events
  (id, partnership_id, created_by, title, starts_at, ends_at, all_day, location,
   repeat_rule, repeat_until, is_pinned)
values
  ('0b0e0000-0000-4000-8000-000000000501','0b0e0000-0000-4000-8000-0000000000a0',
   '0b0e0000-0000-4000-8000-000000000001','Dinner at Luna',
   date_trunc('day', now()) + interval '2 days 19 hours',
   date_trunc('day', now()) + interval '2 days 21 hours', false, 'Luna Bistro', 'never', null, false),
  ('0b0e0000-0000-4000-8000-000000000502','0b0e0000-0000-4000-8000-0000000000a0',
   '0b0e0000-0000-4000-8000-000000000002','Sam''s birthday',
   date_trunc('day', now()) + interval '5 days', null, true, null, 'never', null, true),
  ('0b0e0000-0000-4000-8000-000000000503','0b0e0000-0000-4000-8000-0000000000a0',
   '0b0e0000-0000-4000-8000-000000000001','Sunday long walk',
   date_trunc('day', now()) + interval '1 day 10 hours',
   date_trunc('day', now()) + interval '1 day 12 hours', false, 'River park', 'weekly', null, false),
  ('0b0e0000-0000-4000-8000-000000000504','0b0e0000-0000-4000-8000-0000000000a0',
   '0b0e0000-0000-4000-8000-000000000002','Weekend trip departure',
   date_trunc('day', now()) + interval '9 days 8 hours',
   date_trunc('day', now()) + interval '9 days 9 hours', false, 'Central station', 'never', null, false);

-- ---------------------------------------------------------------------
-- drop push_outbox rows the insert triggers queued for this seed data
-- ---------------------------------------------------------------------

delete from public.push_outbox
where partnership_id = '0b0e0000-0000-4000-8000-0000000000a0';

-- ---------------------------------------------------------------------
-- checks
-- ---------------------------------------------------------------------

select 'auth.users' as tbl, count(*) from auth.users where id in ('0b0e0000-0000-4000-8000-000000000001','0b0e0000-0000-4000-8000-000000000002')
union all select 'auth.identities', count(*) from auth.identities where user_id in ('0b0e0000-0000-4000-8000-000000000001','0b0e0000-0000-4000-8000-000000000002')
union all select 'profiles (with pointer)', count(*) from public.profiles where current_partnership_id = '0b0e0000-0000-4000-8000-0000000000a0'
union all select 'partnerships (active)', count(*) from public.partnerships where id = '0b0e0000-0000-4000-8000-0000000000a0' and status = 'active'
union all select 'categories', count(*) from public.categories where partnership_id = '0b0e0000-0000-4000-8000-0000000000a0'
union all select 'lists', count(*) from public.lists where partnership_id = '0b0e0000-0000-4000-8000-0000000000a0'
union all select 'list_items', count(*) from public.list_items where partnership_id = '0b0e0000-0000-4000-8000-0000000000a0'
union all select 'funds', count(*) from public.funds where partnership_id = '0b0e0000-0000-4000-8000-0000000000a0'
union all select 'recurring_rules', count(*) from public.recurring_rules where partnership_id = '0b0e0000-0000-4000-8000-0000000000a0'
union all select 'transactions', count(*) from public.transactions where partnership_id = '0b0e0000-0000-4000-8000-0000000000a0'
union all select 'events', count(*) from public.events where partnership_id = '0b0e0000-0000-4000-8000-0000000000a0'
union all select 'push_outbox (expect 0)', count(*) from public.push_outbox where partnership_id = '0b0e0000-0000-4000-8000-0000000000a0';

commit;
