insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'avatars',
  'avatars',
  true,
  204800,
  array['image/webp', 'image/jpeg', 'image/png']
)
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Avatars are publicly viewable." on storage.objects;
create policy "Avatars are publicly viewable."
  on storage.objects for select
  using (bucket_id = 'avatars');

drop policy if exists "Users can upload their own avatar." on storage.objects;
create policy "Users can upload their own avatar."
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'avatars'
    and name = any(array[
      auth.uid()::text || '/avatar.webp',
      auth.uid()::text || '/avatar.png',
      auth.uid()::text || '/avatar.jpg'
    ])
  );

drop policy if exists "Users can update their own avatar." on storage.objects;
create policy "Users can update their own avatar."
  on storage.objects for update
  to authenticated
  using (
    bucket_id = 'avatars'
    and name = any(array[
      auth.uid()::text || '/avatar.webp',
      auth.uid()::text || '/avatar.png',
      auth.uid()::text || '/avatar.jpg'
    ])
  )
  with check (
    bucket_id = 'avatars'
    and name = any(array[
      auth.uid()::text || '/avatar.webp',
      auth.uid()::text || '/avatar.png',
      auth.uid()::text || '/avatar.jpg'
    ])
  );

drop policy if exists "Users can delete their own avatar." on storage.objects;
create policy "Users can delete their own avatar."
  on storage.objects for delete
  to authenticated
  using (
    bucket_id = 'avatars'
    and name = any(array[
      auth.uid()::text || '/avatar.webp',
      auth.uid()::text || '/avatar.png',
      auth.uid()::text || '/avatar.jpg'
    ])
  );
