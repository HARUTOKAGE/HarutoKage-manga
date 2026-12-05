-- Run once in the Supabase SQL Editor to enable profile photo uploads.
-- The existing manga-media bucket is public; row policies limit writes to each user's own avatars folder.
grant select, update on public.profiles to authenticated;

drop policy if exists "Users upload own profile avatars" on storage.objects;
create policy "Users upload own profile avatars"
on storage.objects for insert to authenticated
with check (
  bucket_id = 'manga-media'
  and (storage.foldername(name))[1] = 'avatars'
  and (storage.foldername(name))[2] = auth.uid()::text
);

drop policy if exists "Users update own profile avatars" on storage.objects;
create policy "Users update own profile avatars"
on storage.objects for update to authenticated
using (
  bucket_id = 'manga-media'
  and (storage.foldername(name))[1] = 'avatars'
  and (storage.foldername(name))[2] = auth.uid()::text
)
with check (
  bucket_id = 'manga-media'
  and (storage.foldername(name))[1] = 'avatars'
  and (storage.foldername(name))[2] = auth.uid()::text
);
