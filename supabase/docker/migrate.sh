#!/bin/sh
# Apply Omega's SQL migrations, in filename order, exactly once.
#
# Runs as a one-shot container (`migrate` service in docker-compose.yml) after
# Postgres is healthy. Each file is applied in its own transaction, so a
# failure rolls that file back and the next run starts from it again. Applied
# files are recorded in omega_migrations.applied, so re-running is cheap and
# safe.
set -eu

psql -v ON_ERROR_STOP=1 -q <<'SQL'
create schema if not exists omega_migrations;
create table if not exists omega_migrations.applied (
  name       text primary key,
  applied_at timestamptz not null default now()
);
SQL

for file in $(ls /migrations/*.sql | sort); do
  name=$(basename "$file")
  if [ "$(psql -tAq -c "select 1 from omega_migrations.applied where name = '$name'")" = "1" ]; then
    echo "skip  $name (already applied)"
    continue
  fi
  echo "apply $name"
  psql -v ON_ERROR_STOP=1 -q --single-transaction -f "$file"
  psql -q -c "insert into omega_migrations.applied (name) values ('$name')"
done

echo "migrations up to date"
