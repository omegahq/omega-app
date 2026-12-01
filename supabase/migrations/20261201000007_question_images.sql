-- Question images.
--
-- Public-read bucket for the pictures that go with bank questions. The
-- images are app content, not user data, and a public bucket lets the CDN
-- cache them. Only admins (public.is_admin) can add, replace or delete.
--
-- Objects are named after the sheet image id, for example
-- scene_breakfast_tray_001.jpg. The question row points at its object with
-- payload.imagePath, which is the object name inside this bucket.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('question-images', 'question-images', true, 5242880,
        array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do nothing;

drop policy if exists "question-images: read" on storage.objects;
create policy "question-images: read" on storage.objects for select
  using (bucket_id = 'question-images');

drop policy if exists "question-images: admin insert" on storage.objects;
create policy "question-images: admin insert" on storage.objects for insert
  with check (bucket_id = 'question-images' and public.is_admin());

drop policy if exists "question-images: admin update" on storage.objects;
create policy "question-images: admin update" on storage.objects for update
  using (bucket_id = 'question-images' and public.is_admin())
  with check (bucket_id = 'question-images' and public.is_admin());

drop policy if exists "question-images: admin delete" on storage.objects;
create policy "question-images: admin delete" on storage.objects for delete
  using (bucket_id = 'question-images' and public.is_admin());
