-- Profile photos.
--
-- Photos live in the private `avatars` bucket at
-- `<user_id>/<random>.jpg`; the object path (not a URL) is stored in
-- profiles.avatar_url, which already exists. A replacement is a new object
-- with a new name, so the path doubles as a cache key on the clients and a
-- cached photo can never be stale.
--
-- Access mirrors profiles_select: a user reads their own folder and the
-- folders of everyone they share (or shared) a partnership with, writes
-- only inside their own folder.
--
-- Deleting an account: rows in storage.objects cannot be removed from SQL
-- (the file in the backing store would stay behind), so the app removes the
-- user's objects through the Storage API right before it calls
-- delete_account(); see SupabaseAuthRepository.deleteAccount.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('avatars', 'avatars', false, 1048576, array['image/jpeg'])
on conflict do nothing;

create policy "avatars_storage_select" on storage.objects
  for select using (
    bucket_id = 'avatars'
    and (
      (storage.foldername(name))[1] = auth.uid()::text
      or (storage.foldername(name))[1] in (
        select user1_id::text from public.partnerships
        where id in (select public.my_partnership_ids())
        union
        select user2_id::text from public.partnerships
        where id in (select public.my_partnership_ids())
      )
    )
  );

create policy "avatars_storage_insert" on storage.objects
  for insert with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy "avatars_storage_update" on storage.objects
  for update using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy "avatars_storage_delete" on storage.objects
  for delete using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  );
