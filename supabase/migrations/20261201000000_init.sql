-- Omega: initial schema.
-- Apply with `supabase db push` (CLI) or paste into the SQL editor.

create extension if not exists "pgcrypto";

-- ---------------------------------------------------------------- profiles
-- One row per auth user (the account owner: "myself" or a caregiver).
create table public.profiles (
  id                  uuid primary key references auth.users (id) on delete cascade,
  full_name           text not null default '',
  account_type        text check (account_type in ('myself', 'caregiver')),
  age                 int  check (age between 3 and 120),
  training_days       text[] not null default '{}'
                      check (training_days <@ array['sun','mon','tue','wed','thu','fri','sat']),
  daily_minutes       int  check (daily_minutes in (15, 30, 45, 60, 90, 120)),
  language            text not null default 'ar' check (language in ('ar', 'en')),
  onboarding_complete boolean not null default false,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now()
);

-- Create the profile row at signup (name comes from signUp(data: {full_name})).
create function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, full_name)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'full_name', ''))
  on conflict (id) do nothing;
  return new;
end $$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

create function public.touch_updated_at() returns trigger
language plpgsql as $$
begin new.updated_at = now(); return new; end $$;

create trigger profiles_touch before update on public.profiles
  for each row execute function public.touch_updated_at();

-- ------------------------------------------------------------ care_persons
-- People a caregiver looks after (care-profile-setup.html).
create table public.care_persons (
  id            uuid primary key default gen_random_uuid(),
  owner_id      uuid not null references auth.users (id) on delete cascade,
  name          text not null,
  relation      text not null default 'other'
                check (relation in ('parent','grandparent','child','sibling','spouse','other')),
  age           int  check (age between 3 and 120),
  gender        text not null default 'male' check (gender in ('male', 'female')),
  care_mode     text not null default 'full' check (care_mode in ('full', 'memory')),
  photo_path    text,                       -- path inside the memory-photos bucket
  training_days text[] not null default '{}',
  daily_minutes int not null default 30,
  created_at    timestamptz not null default now()
);
create index care_persons_owner_idx on public.care_persons (owner_id);

-- ------------------------------------------------------------ memory_items
-- Memory bank entries (people / places / events) with an optional photo.
-- person_id null = the owner's own memory bank.
create table public.memory_items (
  id          uuid primary key default gen_random_uuid(),
  owner_id    uuid not null references auth.users (id) on delete cascade,
  person_id   uuid references public.care_persons (id) on delete cascade,
  category    text not null check (category in ('person', 'place', 'event')),
  title       text not null,
  description text,
  photo_path  text,
  questions   jsonb not null default '[]',  -- prompts the voice agent may ask
  created_at  timestamptz not null default now()
);
create index memory_items_owner_idx on public.memory_items (owner_id, person_id);

-- -------------------------------------------------------- assessment_results
create table public.assessment_results (
  id         uuid primary key default gen_random_uuid(),
  owner_id   uuid not null references auth.users (id) on delete cascade,
  person_id  uuid references public.care_persons (id) on delete cascade,
  skill      text not null check (skill in ('memory','attention','problem','visual','reasoning')),
  accuracy   int  not null check (accuracy between 0 and 100),
  details    jsonb not null default '{}',
  created_at timestamptz not null default now()
);
create index assessment_results_idx on public.assessment_results (owner_id, person_id, skill, created_at desc);

-- --------------------------------------------------------------- schedules
-- Per-subject weekly plan (weekly-schedule.html / personalized-plan.html).
create table public.schedules (
  id         uuid primary key default gen_random_uuid(),
  owner_id   uuid not null references auth.users (id) on delete cascade,
  person_id  uuid references public.care_persons (id) on delete cascade,
  days       text[] not null default '{}',
  plan       jsonb  not null default '[]',   -- [{key, rank, sessions, minutes}]
  updated_at timestamptz not null default now()
);
-- one schedule per subject (null person_id = the owner)
create unique index schedules_subject_uidx
  on public.schedules (owner_id, coalesce(person_id, '00000000-0000-0000-0000-000000000000'::uuid));

-- ---------------------------------------------------------- daily_checkins
create table public.daily_checkins (
  id         uuid primary key default gen_random_uuid(),
  owner_id   uuid not null references auth.users (id) on delete cascade,
  person_id  uuid references public.care_persons (id) on delete cascade,
  day        date not null default current_date,
  sleep      int check (sleep between 1 and 3),
  stress     int check (stress between 1 and 3),
  energy     int check (energy between 1 and 3)
);

-- -------------------------------------------------------- session_memories
-- Voice-conversation sessions (replaces /api/session-memories).
create table public.session_memories (
  id         uuid primary key default gen_random_uuid(),
  owner_id   uuid not null references auth.users (id) on delete cascade,
  person_id  uuid references public.care_persons (id) on delete cascade,
  started_at timestamptz not null default now(),
  summary    text,
  transcript jsonb not null default '[]'
);

-- ---------------------------------------------------------------- RLS
-- Everything is owner-only. owner_id must also match on insert/update.
do $$
declare t text;
begin
  foreach t in array array[
    'care_persons','memory_items','assessment_results',
    'schedules','daily_checkins','session_memories'
  ] loop
    execute format('alter table public.%I enable row level security', t);
    execute format(
      'create policy "owner select" on public.%I for select using (owner_id = auth.uid())', t);
    execute format(
      'create policy "owner insert" on public.%I for insert with check (owner_id = auth.uid())', t);
    execute format(
      'create policy "owner update" on public.%I for update using (owner_id = auth.uid()) with check (owner_id = auth.uid())', t);
    execute format(
      'create policy "owner delete" on public.%I for delete using (owner_id = auth.uid())', t);
  end loop;
end $$;

alter table public.profiles enable row level security;
create policy "own profile select" on public.profiles for select using (id = auth.uid());
create policy "own profile insert" on public.profiles for insert with check (id = auth.uid());
create policy "own profile update" on public.profiles for update
  using (id = auth.uid()) with check (id = auth.uid());

-- A person_id must belong to the same owner (RLS alone would allow pointing
-- at someone else's care_person id).
create function public.assert_person_owner() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.person_id is not null and not exists (
    select 1 from public.care_persons p
    where p.id = new.person_id and p.owner_id = new.owner_id
  ) then
    raise exception 'person_id does not belong to owner';
  end if;
  return new;
end $$;

do $$
declare t text;
begin
  foreach t in array array[
    'memory_items','assessment_results','schedules','daily_checkins','session_memories'
  ] loop
    execute format(
      'create trigger %I before insert or update on public.%I
         for each row execute function public.assert_person_owner()',
      t || '_person_owner', t);
  end loop;
end $$;

-- ----------------------------------------------------------------- Storage
-- Private bucket for memory + care-person photos (replaces multer uploads).
-- Object path convention: <owner uid>/<anything>, enforced by the policies.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('memory-photos', 'memory-photos', false, 10485760,
        array['image/jpeg', 'image/png', 'image/webp', 'image/heic'])
on conflict (id) do nothing;

create policy "memory photos: owner read" on storage.objects for select
  using (bucket_id = 'memory-photos' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "memory photos: owner insert" on storage.objects for insert
  with check (bucket_id = 'memory-photos' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "memory photos: owner update" on storage.objects for update
  using (bucket_id = 'memory-photos' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "memory photos: owner delete" on storage.objects for delete
  using (bucket_id = 'memory-photos' and (storage.foldername(name))[1] = auth.uid()::text);
