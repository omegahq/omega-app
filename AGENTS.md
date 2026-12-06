# AGENTS.md

Guidance for coding agents working in this repo. Keep changes small, match the
existing patterns, and say plainly what is implemented, what is stubbed and
what was not run. README.md is the project introduction, setup and status.
When README and code disagree, the code wins.

## What this is

Omega is a cognitive and memory-care app on a Supabase backend. English is the
default language, with full Arabic localisation and RTL layout. The UI was built from an HTML prototype, which is still the visual
reference. Targets: Android, iOS, Linux
desktop, web. Payment is UI only, with a seam for real payment wired by the
owner.

## Stack

- Flutter, Dart 3.x. Material imports come from `package:material_ui/material_ui.dart`
  (not `flutter/material.dart`).
- State: `flutter_riverpod` 3. Plain `Notifier` / `NotifierProvider` /
  `FutureProvider`, no codegen. There is no `StateProvider`; write a small
  `Notifier`.
- Routing: `go_router` 18 with a redirect guard in `lib/core/router/app_router.dart`
  (signup, account type, profile, home). Route names live in `routes.dart`.
- i18n: `gen-l10n`, ARB in `lib/core/l10n/arb/` (`app_en.arb` is the template),
  generated code in `lib/core/l10n/gen/` (committed). English is the default;
  Arabic is one tap away through the language button in the top bar or the
  EN / ع pills in Settings > Language.
- Backend: Supabase (Auth, Postgres with RLS, Storage, Edge Functions).
- Audio: `flutter_pcm_sound` on Android, iOS, macOS. Linux goes through
  libpulse over `dart:ffi` (`lib/core/audio/pulse_audio.dart`).

## Layout

```
lib/core/        config (Env), theme (OmegaTokens), l10n, router, network
                 (supabase_client), state (prefs, settings, locale), audio, widgets
lib/features/    auth, onboarding, profile, home, assessment, exercise (games and
                 the question bank editor), ai_analysis, memory_bank, schedule,
                 progress, settings, payment, voice_agent
                 each: data/ (repositories, controllers) domain/ presentation/
supabase/        config.toml, migrations/, functions/{gemini-token,ai-analysis}
services/        git submodules omega-ai and sleep-stress-ai (Python)
docker/, docker-compose.yml   builds the two services
tool/            merge_arb.py, import_questions_bank.py, check_seed_sql.py
test/            flutter tests, one file per area
```

## Commands

```
flutter pub get
flutter gen-l10n            # after any ARB change; commit the generated files
flutter analyze             # must be clean
flutter test                # must pass; run before every patch
flutter run --dart-define-from-file=supabase/.env.pub
```

`supabase/.env.pub`, one `KEY=value` per line, public values only:

```
SUPABASE_URL=https://<ref>.supabase.co
SUPABASE_ANON_KEY=<anon or publishable key>
```

With no Supabase defines the app
runs in local mode: auth is simulated and data lives in SharedPreferences.
Every repository must keep working with a null client (it no-ops or returns
empty), and new code must too. Tests rely on it.

Add strings with `python3 tool/merge_arb.py strings.json`, where the file is
`{ "key": ["English", "Arabic"] }` (placeholders like `{name}` get their
`@key` block). Then run `flutter gen-l10n`.

## Conventions

- Port screens pixel-close from the real HTML/CSS in the prototype
  (github.com/lamiaaelsheikh123-gif/Omega-App). Do not invent layout. Where the
  prototype fakes data, compute the real value and say so.
- Every user-visible string needs an EN and an AR ARB key. No hardcoded text in
  widgets (admin-only kind names in the question editor are the one exception).
- RTL: use `*Directional` widgets (`EdgeInsetsDirectional`, `AlignmentDirectional`).
- Built-in content stays as the fallback. Remote rows (questions) are read when
  present and ignored when the table is empty, missing or offline.
- Repositories take a nullable `SupabaseClient?` from `supabaseProvider`.
- Do not stub silently. Unfinished work shows an honest message and is listed
  in the report.
- Keep the five assessment screens on built-in content unless told otherwise;
  only the reasoning game reads the question bank.

## Backend

Migrations (`supabase/migrations/`), named `YYYYMMDDHHMMSS_name.sql`, applied
in order by `supabase db push`:

- `...000` init: tables, owner-only RLS, signup trigger, buckets
- `...001` round 2: `questions`, schedules, sessions, `is_admin()`
- `...005` renames `profiles` to `users`, adds `email`, `avatar_path`,
  `current_role()`
- `...006` questions bank seed (633 rows)

Rules:
- Never edit a migration that has been applied or shipped. Fix with a new,
  higher-numbered migration. `db push` runs each file in its own transaction,
  so a failed file rolls back whole.
- `ALTER TABLE ... RENAME TO` takes an unqualified new name.
- An RLS policy must not subquery its own table (infinite recursion). Use a
  `security definer` helper: `public.is_admin()`, `public.current_role()`.
- An admin is a `users` row with `role = 'admin'` (`is_admin()`, security
  definer). Only admins write `questions`. Everyone reads active rows. The app hides the editor behind
  `ProfileState.isAdmin`, but RLS is the real gate.
- PostgREST upsert cannot target the schedules coalesce-expression unique
  index. Select first, then update or insert.
- Table is `users` (not `profiles`).

Questions bank: the workbook becomes seed data, not an asset.
`python3 tool/import_questions_bank.py path/to/Omega_Bank.xlsx` regenerates
`20261201000006_questions_bank.sql`: one `insert ... on conflict (bank_id) do
nothing;` per row, `bank_id` unique, semicolons inside text written as `\u003b`,
so the CLI statement splitter cuts cleanly. Always run
`python3 tool/check_seed_sql.py <file>` after regenerating. A changed sheet for
a database that already has the rows needs a new migration, since existing
rows are skipped. Kinds are `assessment-attention|memory|problem|reasoning|visual`
plus the admin-authored `reasoning-logic`. Rows with `active = false` need an
image that is not hosted yet or a resolved answer; admins fix them in the editor.

Question images: public bucket `question-images` (migration `...007`, admin
write via `is_admin()`), objects named `<imageId>.<ext>`, referenced by
`payload.imagePath`. Rows with an `imageId` and no `imagePath` are never
served. Bulk upload is `tool/sync_question_images.py` (needs
`SUPABASE_SERVICE_ROLE_KEY` in the shell only, never in the app). Details in
`docs/question-images.md`.

Edge Functions (both `verify_jwt = true`):
- `gemini-token`: mints a Gemini Live ephemeral token. Needs the secret
  `GEMINI_API_KEY`.
- `ai-analysis`: proxies `{kind, payload}` to the Python services. Needs
  `OMEGA_AI_URL` and `SLEEP_STRESS_URL` secrets. Hosted functions cannot reach
  localhost; expose the services or tunnel them.

Google sign-in uses Supabase OAuth (PKCE). Mobile returns through
`com.omega.omegaapp://login-callback/`, desktop through a loopback listener on
`127.0.0.1:53682`. If the application id changes, change the scheme in
`AndroidManifest.xml`, `Info.plist` and `AuthRepository.mobileRedirect`. The
Google Cloud and Supabase provider setup is manual; see README.

## AI services and submodules

`services/omega-ai` and `services/sleep-stress-ai` are git submodules. Their
directories are gitlinks, so a patch or zip of this repo does not contain their
code, and a plain clone leaves them empty until `git submodule update --init`.
Never edit files inside them. Adapt in `docker/*.Dockerfile` (the sleep-stress
image rearranges its flat layout because upstream imports packages that do not
exist). `GEMINI_API_KEY` goes in `.env` for compose, never in the app. The
client falls back to a deterministic Dart report when the service is
unreachable, and `OmegaReport.source` says which one was used.

## Linux, NixOS and audio

- Run on Linux with `flutter run -d linux`. On Wayland, window resize can
  misbehave; `GDK_BACKEND=x11` works around it.
- Sound effects and the voice companion use `libpulse-simple.so.0` through
  `dart:ffi`. This works on PulseAudio and on PipeWire (via pipewire-pulse).
- NixOS: `dlopen` only sees libraries on `LD_LIBRARY_PATH`, not packages in
  `mkShell`. In the dev shell set
  `env.LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath [ pkgs.libpulseaudio ];`
  (append with `:` if already set). The console prints either "libpulse-simple.so.0
  not found" (library problem) or "no sound server reachable" (start
  pipewire-pulse).
- `PulsePlayer` has two modes: effects (short, drops on backlog) and streaming
  (voice, no drops, `flush()` on interruption).
- Android emulator with `flutter emulators --create` needs a
  `google_apis_playstore` system image; plain `default` images are filtered out.

## CI

Two workflows in `.github/workflows/`, both on push to `prod` and both with a
manual run button:

- `release.yml` builds the release APK and the web bundle and creates or
  updates the GitHub Release `prod-<short sha>` with both files attached.
- `pages.yml` builds the web bundle and deploys it to GitHub Pages at
  https://omegahq.github.io/omega-app/.

The web base href is `/omega-app/`, derived from the repository name; the repo
variable `WEB_BASE_HREF` overrides it for a custom domain. Supabase values come
from the repository variable or secret `SUPABASE_URL` / `SUPABASE_ANON_KEY` and
reach the build as `--dart-define`s. `pubspec.lock` is committed, so CI builds
the same dependency versions as a local checkout. Details in `docs/ci.md`.

## Testing

- Widget tests pump in 100 ms steps. go_router needs two pumps after `go()`.
- `find.text` matches the exact full string. A bare `MaterialApp` needs the
  `AppLocalizations` delegates.
- The test font is wide: a long label in a tight `Row` overflows in tests.
  Use `Flexible` and ellipsis.
- Add a test with every change. Cover local mode (null client), not just the
  happy path.

## Skills

The owner keeps agent skills in `.agents/skills/<name>/SKILL.md` in their own
checkout. They are not part of this repo's base, so a fresh clone does not have
them. When it exists, read the matching `SKILL.md` before starting that kind
of work. The table maps by skill name only; the skill file is the source for
what it says.

| Task | Skill |
|---|---|
| Migrations, RLS, Postgres schema or queries, Supabase Auth, Storage, Edge Functions | `supabase`, `supabase-postgres-best-practices` |
| Unit tests (Dart) | `dart-add-unit-test`, `dart-generate-test-mocks`, `dart-migrate-to-checks-package` |
| Widget tests, integration tests | `flutter-add-widget-test`, `flutter-add-integration-test` |
| Coverage | `dart-collect-coverage` |
| Analyzer warnings, runtime errors | `dart-run-static-analysis`, `dart-fix-runtime-errors` |
| Package version conflicts | `dart-resolve-package-conflicts` |
| FFI, native assets, bindings | `dart-setup-ffi-assets`, `dart-use-ffigen` |
| Dart language and style | `dart-use-pattern-matching`, `dart-use-primary-constructors`, `dart-use-path-package`, `dart-use-doc-examples`, `dart-write-documentation` |
| CLI tools | `dart-build-cli-app` |
| Layout and responsive UI | `flutter-build-responsive-layout`, `flutter-fix-layout-issues` |
| App structure | `flutter-apply-architecture-best-practices` |
| Routing | `flutter-setup-declarative-routing` |
| Localization | `flutter-setup-localization` |
| JSON models | `flutter-implement-json-serialization` |
| HTTP calls | `flutter-use-http-package` |
| Widget previews | `flutter-add-widget-preview` |

Skills are general guidance. Where one conflicts with a rule in this file,
this file wins. Examples: a skill that suggests Riverpod codegen or another
state library (we use plain Riverpod 3 Notifiers), a skill that proposes
editing an applied migration or a qualified `RENAME TO` (new migration, unqualified
name), a localization skill that skips the EN+AR key rule or the `merge_arb.py`
flow, an audio or FFI skill that points at a plugin for Linux sound (we use the
libpulse FFI path), or any suggestion to put a key in a dart-define. If a skill
and this file disagree, follow this file and mention the conflict in the report.

The two `supabase` skills matter most here: they are the ones that apply to
migrations and RLS, so read them before touching `supabase/migrations/`, and
still apply the migration rules in the Backend section.

## Never

- Never put secrets in `--dart-define`, source, or assets. Dart defines ship in
  the binary. Only the Supabase URL and anon/publishable key belong there. The
  service-role key, `GEMINI_API_KEY` and OAuth client secrets stay in Supabase
  secrets, `.env` or the Supabase dashboard.
- Never edit an applied migration. Add a new one.
- Never edit the submodules.
- Never commit `.env` or `supabase/.env`, and never put anything but the URL and anon key in `supabase/.env.pub`.
- Never claim something works that was not run. Say "not run on a device" or
  "not run against live Supabase" when that is the case.
