-- `profiles` was left out of the `supabase_realtime` publication in
-- 20260911000100_schema.sql (every other synced table was added). Without
-- this, `SupabaseProfileRepository.watchMine`'s `.stream()` subscription
-- never receives postgres_changes events for `profiles`: a display-name
-- update lands on the server but the client-side stream never emits, so
-- anything driven purely by that stream (e.g. SessionCubit waiting to
-- leave the profile-setup screen) waits forever.

do $$
begin
  alter publication supabase_realtime add table public.profiles;
exception
  when duplicate_object then null;
end;
$$;

alter table public.profiles replica identity full;
