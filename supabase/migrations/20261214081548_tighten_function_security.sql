-- Applied to production on 2026-12-14 from the dashboard/MCP (Supabase
-- security advisor fixes); added to the repo on 2026-12-16 so the local
-- migration history matches the remote one.
revoke execute on function public.handle_new_user() from public, anon, authenticated;
alter function public.set_updated_at() set search_path = '';
alter function public.seed_default_categories(uuid, uuid) set search_path = '';
