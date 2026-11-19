-- Removes the Oboje review couple and all their data (fixed UUIDs). Run as postgres.
begin;

delete from public.push_outbox
  where partnership_id = '0b0e0000-0000-4000-8000-0000000000a0'
     or actor_id in ('0b0e0000-0000-4000-8000-000000000001','0b0e0000-0000-4000-8000-000000000002')
     or recipient_id in ('0b0e0000-0000-4000-8000-000000000001','0b0e0000-0000-4000-8000-000000000002');
delete from public.device_tokens where user_id in ('0b0e0000-0000-4000-8000-000000000001','0b0e0000-0000-4000-8000-000000000002');
delete from public.notification_prefs where user_id in ('0b0e0000-0000-4000-8000-000000000001','0b0e0000-0000-4000-8000-000000000002');
delete from public.apple_tokens where user_id in ('0b0e0000-0000-4000-8000-000000000001','0b0e0000-0000-4000-8000-000000000002');

delete from public.attachments where partnership_id = '0b0e0000-0000-4000-8000-0000000000a0';
delete from public.transactions where partnership_id = '0b0e0000-0000-4000-8000-0000000000a0';
delete from public.recurring_rules where partnership_id = '0b0e0000-0000-4000-8000-0000000000a0';
delete from public.list_items where partnership_id = '0b0e0000-0000-4000-8000-0000000000a0';
delete from public.lists where partnership_id = '0b0e0000-0000-4000-8000-0000000000a0';
delete from public.funds where partnership_id = '0b0e0000-0000-4000-8000-0000000000a0';
delete from public.categories where partnership_id = '0b0e0000-0000-4000-8000-0000000000a0';
delete from public.events where partnership_id = '0b0e0000-0000-4000-8000-0000000000a0';

update public.profiles set current_partnership_id = null
  where user_id in ('0b0e0000-0000-4000-8000-000000000001','0b0e0000-0000-4000-8000-000000000002');
delete from public.partnerships where id = '0b0e0000-0000-4000-8000-0000000000a0';
delete from public.profiles where user_id in ('0b0e0000-0000-4000-8000-000000000001','0b0e0000-0000-4000-8000-000000000002');

-- cascades to auth.identities, sessions, refresh_tokens
delete from auth.users where id in ('0b0e0000-0000-4000-8000-000000000001','0b0e0000-0000-4000-8000-000000000002');

commit;
