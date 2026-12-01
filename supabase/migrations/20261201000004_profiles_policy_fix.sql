-- Fix: the "own profile update" policy added in 20261201000001 checks
--   role = (select p.role from public.profiles p where p.id = auth.uid())
-- A policy on profiles whose expression reads profiles makes PostgreSQL
-- re-enter the policy machinery for the same relation while it evaluates the
-- UPDATE path, which fails with "infinite recursion detected in policy for
-- relation profiles". The first profile write of an account is an INSERT
-- (only the insert policy runs), so onboarding got as far as profile setup and
-- then broke the moment a second write updated the existing row.
--
-- Same guarantee, no self-reference: read the caller's role through a
-- security definer function, which bypasses RLS and cannot recurse.
create or replace function public.current_role() returns text
language sql security definer stable set search_path = public as $$
  select role from public.profiles where id = auth.uid()
$$;

drop policy if exists "own profile update" on public.profiles;
create policy "own profile update" on public.profiles for update
  using (id = auth.uid())
  with check (id = auth.uid() and role = public.current_role());

comment on function public.current_role() is
  'The caller''s profiles.role. Security definer so the own-profile update policy can pin role without a self-referential subquery (which raises "infinite recursion detected in policy").';
