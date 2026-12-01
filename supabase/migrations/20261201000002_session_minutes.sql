-- Omega: track planned minutes per exercise session (progress screen's
-- Total Time). Added after 20261201000001 shipped, so this is an ALTER
-- rather than an edit of that migration.
alter table public.exercise_sessions
  add column minutes int not null default 0;
