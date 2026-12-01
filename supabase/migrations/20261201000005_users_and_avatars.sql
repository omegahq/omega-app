-- Users table, email, and profile photos.
--
-- 1. profiles is renamed to users (the account row is a user, and the app now
--    stores the account email on it).
-- 2. users.email mirrors auth.users.email, kept current by the signup trigger
--    and by the app on every profile write.
-- 3. users.avatar_path points at an object in the new private `avatars`
--    bucket; the app uploads under <uid>/avatar.jpg.
--
-- Safe to run whether or not earlier migrations were ever pushed: the rename
-- is guarded, and everything that referenced public.profiles (the signup
-- trigger, the role helpers, the update policy) is recreated below.

do $$
begin
  if exists (select 1 from information_schema.tables
             where table_schema = 'public' and table_name = 'profiles')
     and not exists (select 1 from information_schema.tables
                     where table_schema = 'public' and table_name = 'users') then
    -- RENAME TO takes an unqualified name: `rename to users`, never
    -- `rename to public.users` (that is a syntax error).
    alter table public.profiles rename to users;
  end if;
end $$;

alter table public.users add column if not exists email text;
alter table public.users add column if not exists avatar_path text;

-- Backfill the email for rows that predate the column.
update public.users u
   set email = a.email
  from auth.users a
 where a.id = u.id
   and (u.email is null or u.email = '');

-- Signup trigger: now also records the email, into the renamed table.
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.users (id, full_name, email)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'full_name', ''), new.email)
  on conflict (id) do nothing;
  return new;
end $$;

-- Role helpers follow the rename.
create or replace function public.current_role() returns text
language sql security definer stable set search_path = public as $$
  select role from public.users where id = auth.uid()
$$;

create or replace function public.is_admin() returns boolean
language sql security definer stable set search_path = public as $$
  select exists (
    select 1 from public.users where id = auth.uid() and role = 'admin'
  )
$$;

-- Role pinning, still without a self-referential subquery.
drop policy if exists "own profile update" on public.users;
create policy "own profile update" on public.users for update
  using (id = auth.uid())
  with check (id = auth.uid() and role = public.current_role());

-- ------------------------------------------------------------- avatars
-- Private bucket; each user writes only inside their own <uid>/ folder.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('avatars', 'avatars', false, 5242880,
        array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do nothing;

drop policy if exists "avatars: owner read" on storage.objects;
create policy "avatars: owner read" on storage.objects for select
  using (bucket_id = 'avatars'
         and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "avatars: owner insert" on storage.objects;
create policy "avatars: owner insert" on storage.objects for insert
  with check (bucket_id = 'avatars'
              and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "avatars: owner update" on storage.objects;
create policy "avatars: owner update" on storage.objects for update
  using (bucket_id = 'avatars'
         and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "avatars: owner delete" on storage.objects;
create policy "avatars: owner delete" on storage.objects for delete
  using (bucket_id = 'avatars'
         and (storage.foldername(name))[1] = auth.uid()::text);
