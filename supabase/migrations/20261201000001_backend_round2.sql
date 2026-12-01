-- Omega: backend round 2.
-- 1. exercise_sessions: synced exercise history (game-over rows).
-- 2. User roles on profiles ('user' default, 'admin') + admin helper.
-- 3. question bank tables: admins manage content, everyone reads.

-- ------------------------------------------------------ exercise_sessions
-- One row per finished exercise (game-over in exercise-play), synced from the
-- app's local omega_history_<skill> store so progress and the parent
-- dashboard can read real history across devices.
create table public.exercise_sessions (
  id         uuid primary key default gen_random_uuid(),
  owner_id   uuid not null references auth.users (id) on delete cascade,
  person_id  uuid references public.care_persons (id) on delete cascade,
  skill      text not null check (skill in ('memory','attention','problem','visual','reasoning')),
  score      int  not null default 0,
  accuracy   int  not null check (accuracy between 0 and 100),
  rounds     jsonb not null default '[]',  -- per-round outcomes, memory game only
  played_at  timestamptz not null default now()
);
create index exercise_sessions_idx
  on public.exercise_sessions (owner_id, person_id, skill, played_at desc);

alter table public.exercise_sessions enable row level security;
create policy "owner select" on public.exercise_sessions
  for select using (owner_id = auth.uid());
create policy "owner insert" on public.exercise_sessions
  for insert with check (owner_id = auth.uid());
-- Sessions are append-only history: no update/delete policies.

create trigger exercise_sessions_person_owner
  before insert on public.exercise_sessions
  for each row execute function public.assert_person_owner();

-- ------------------------------------------------------------------- roles
-- 'user' can do everything a normal account does; 'admin' additionally
-- manages shared content (the question bank below). Grant with:
--   update public.profiles set role = 'admin' where id = '<user uuid>';
alter table public.profiles
  add column role text not null default 'user' check (role in ('user', 'admin'));

-- Users may not promote themselves: the generic profiles update policy is
-- replaced by one that forbids changing your own role. Admins change roles
-- only through the SQL editor / service role, so there is no client path.
drop policy "own profile update" on public.profiles;
create policy "own profile update" on public.profiles for update
  using (id = auth.uid())
  with check (id = auth.uid() and role = (select p.role from public.profiles p where p.id = auth.uid()));

create function public.is_admin() returns boolean
language sql security definer stable set search_path = public as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin'
  )
$$;

-- ------------------------------------------------------------ questions
-- Admin-managed question bank. The app reads these and falls back to its
-- ported built-in generators when a section is empty.
--
-- kind: the game/assessment section the row feeds
--   'reasoning-logic'    logic questions for the reasoning game
--   'reasoning-math' | 'reasoning-pattern' | 'reasoning-compare' (reserved)
--   'assessment-<skill>' assessment questions (reserved)
-- payload is kind-specific; for reasoning-logic:
--   {"text": "...", "textAR": "...", "answer": 0,
--    "options": [...], "optionsAR": [...]}
create table public.questions (
  id         uuid primary key default gen_random_uuid(),
  kind       text not null,
  payload    jsonb not null,
  active     boolean not null default true,
  created_by uuid references auth.users (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index questions_kind_idx on public.questions (kind) where active;

create trigger questions_touch before update on public.questions
  for each row execute function public.touch_updated_at();

alter table public.questions enable row level security;
create policy "everyone reads active questions" on public.questions
  for select using (active);
create policy "admins insert questions" on public.questions
  for insert with check (public.is_admin());
create policy "admins update questions" on public.questions
  for update using (public.is_admin()) with check (public.is_admin());
create policy "admins delete questions" on public.questions
  for delete using (public.is_admin());
