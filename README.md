<p align="center"><img src="assets/brand/logo_v_color.png" alt="Omega" width="220"></p>

# Omega

Omega is a cognitive and memory-care app. It helps adults keep their thinking
sharp, and helps families and carers look after someone with memory loss. It
runs in English and Arabic (full right-to-left layout for Arabic) on Android,
iOS, Linux desktop and web from one Flutter codebase, backed by Supabase.
English is the default; the language button in the top bar, or Settings >
Language and its EN / ع pills, switches to Arabic.

## Who it is for

- **Individuals** who want to check and train memory, attention, problem
  solving, visual and reasoning skills.
- **Parents** following a child's progress.
- **Carers and families** of people with memory loss, who build a personal
  memory bank of photos and stories and run guided recall sessions.

One account can hold several people (the owner plus care profiles) and switch
between them.

## What it does

- **Assessments.** Five skill assessments (memory, attention, problem solving,
  visual, reasoning), three short games each, with accuracy scoring and a
  per-question response log. Reaction time is derived from that log.
- **Analysis.** After an assessment: an animated analysis step, a cognitive
  profile, a personalized plan and a weekly schedule. The numbers are computed
  in Dart. Optional AI-written text comes from two Gemini-backed services (see
  "AI services").
- **Training games.** Exercise instructions and play for the same five skills,
  with a session-complete screen and per-skill levels.
- **Progress and parent dashboard.** Weekly chart, per-skill history, and a
  dashboard for following a child or care profile.
- **Memory bank.** Photos and notes per person, stored in private Supabase
  Storage and shown through signed URLs.
- **Voice companion.** A spoken recall session over Gemini Live (native audio):
  it shows one memory at a time and asks short prompts. Microphone in, 24 kHz
  speech out.
- **Admin question bank.** Questions live in the database, seeded with the
  product workbook (633 rows across the five skills). Admins add, edit,
  deactivate and delete rows in the app. The reasoning game reads the bank today.
- **Accounts.** Email and password, and Google sign-in (Supabase OAuth). Payment
  is a simulated UI with a clean seam to wire a real provider.
- **Languages.** English (default) and Arabic. Every string has both, and the
  language button in the top bar or the EN / ع pills in Settings switch
  between them.

## How it works

```
Flutter app (Riverpod 3, go_router, gen-l10n)
   |  supabase_flutter: Auth, Postgres (RLS), Storage
   v
Supabase project
   |-- migrations/        schema, RLS, buckets, question bank seed
   |-- functions/gemini-token   mints Gemini Live ephemeral tokens
   `-- functions/ai-analysis    proxies to the Python services
                                 services/omega-ai, services/sleep-stress-ai
```

- State is plain Riverpod 3 `Notifier`s. Routing is `go_router` with a redirect
  guard (signup, account type, profile, home).
- Every repository takes a nullable Supabase client. With no Supabase
  configuration the app runs in **local mode**: auth is simulated and data stays
  in SharedPreferences. Good for UI work, not for production.
- Row Level Security keeps each user's rows private. Admin rights are a role on
  the `users` row, checked in SQL through `public.is_admin()`.
- API keys never ship in the app. The Gemini key lives in Supabase secrets (and
  in `.env` for the local AI services).

## Quick start

Requirements: a recent Flutter SDK (the code imports `material_ui` /
`cupertino_ui`, the packages that replace `material.dart` in the newest
stable), plus the Linux desktop toolchain if you run on Linux.

### 1. Local mode (no backend)

```
flutter pub get
flutter gen-l10n
flutter run -d linux        # or any device
```

### 2. Hosted Supabase

1. Create a Supabase project.
2. Link it and apply the schema:
   ```
   supabase link --project-ref <ref>
   supabase db push
   ```
   Migrations run in order, each in its own transaction. See "Database".
3. For quick testing, turn off "Confirm email" (Auth > Providers > Email),
   otherwise signup says "check your email".
4. Put the project values in `supabase/.env.pub`, one `KEY=value` per line
   (public values only):
   ```
   SUPABASE_URL=https://<ref>.supabase.co
   SUPABASE_ANON_KEY=<anon or publishable key>
   ```
5. Run:
   ```
   flutter run --dart-define-from-file=supabase/.env.pub
   ```

### 3. Local Supabase

`supabase/config.toml` is minimal (project id and function settings). Run
`supabase init` if you need the full file, then `supabase start` and
`supabase db reset`, and point `SUPABASE_URL` / `SUPABASE_ANON_KEY` at the
local stack (Android emulator: `http://10.0.2.2:54321`).

## Repository and hosting

- Source: https://github.com/omegahq/omega-app
- Hosted web build: https://omegahq.github.io/omega-app/
- CI: two GitHub Actions on push to `prod`. `release.yml` builds the APK and the
  web bundle and attaches both to a release tagged `prod-<short sha>`;
  `pages.yml` publishes the web build to GitHub Pages. Setup, the exact
  redirect URL for Supabase, and every decision behind them are in
  `docs/ci.md`.

## Configuration

**Dart defines** (build time, so only public values):

| Name | Purpose |
|---|---|
| `SUPABASE_URL`, `SUPABASE_ANON_KEY` | Backend. Both empty means local mode. |

Never put the service-role key, `GEMINI_API_KEY` or an OAuth secret in a define.

**Google sign-in.** The code is done; the provider setup is yours:
1. Google Cloud Console > APIs & Services > OAuth consent screen: set it up
   (External is fine for testing; add yourself as a test user).
2. Credentials > Create OAuth client ID > **Web application**. Authorized
   redirect URI: `https://<ref>.supabase.co/auth/v1/callback`. Copy the client
   ID and secret. This single web client is enough; no Android, iOS or desktop
   client IDs and no SHA-1 are needed.
3. Supabase > Authentication > Providers > Google: enable it and paste the
   client ID and secret.
4. Supabase > Authentication > URL Configuration > Redirect URLs, add:
   - `com.omega.omegaapp://login-callback/` (Android, iOS)
   - `http://127.0.0.1:53682/**` (Linux and Windows desktop)
   - the web build's own address, with a wildcard:
     `https://omegahq.github.io/omega-app/**` for the hosted site,
     `http://localhost:3000/**` for a local run (web)

   Without these Supabase falls back to the Site URL and the app never receives
   the session.

The scheme `com.omega.omegaapp` is already in `AndroidManifest.xml` and
`Info.plist`. If you change the application id, change it in both files and in
`AuthRepository.mobileRedirect`.

**Theme.** Settings > Appearance: Auto, Light or Dark. The saved choice drives
the in-app theme, the Android launch background (`values-night` resources), the
splash screen, and the web page background that `web/index.html` sets before
Flutter starts.

**Edge Functions** (both require a signed-in user):
```
supabase secrets set GEMINI_API_KEY=<your key>
supabase functions deploy gemini-token
supabase functions deploy ai-analysis      # also needs the two URLs below
supabase secrets set OMEGA_AI_URL=<url> SLEEP_STRESS_URL=<url>
supabase secrets set OMEGA_SERVICE_TOKEN=<shared secret>
```
Hosted functions cannot reach `localhost`; serve the AI services somewhere they
can reach, or tunnel them. `docker/Caddyfile` requires that shared secret as
`X-Omega-Token` on `/services/*` and the function sends it, so the secret is
what keeps the services closed when the origin is public. Tunnel the one Caddy
listener (`tailscale funnel --bg 8080`) and keep the secret set;
`docs/self-hosting-supabase.md` section 7 has the steps.

## AI services

`services/omega-ai` and `services/sleep-stress-ai` are thin Gemini wrappers in
Python (git submodules, not edited here). They need the Gemini key, which is why
they are not in the app.

```
git submodule update --init
cp .env.example .env            # set GEMINI_API_KEY
docker compose up --build       # omega-ai :8001, sleep-stress :8002
```

Ports bind to localhost on purpose; neither service has auth. The `ai-analysis`
Edge Function checks the user's JWT and forwards `{kind, payload}`. The client
calls the Edge Function and falls back to a deterministic Dart report with no
AI text when the call fails or Supabase is not configured. `OmegaReport.source` records which
one was used and the profile screen says so.

Reaction speed is required by omega-ai. The median response time is mapped to a
0 to 100 score (100 at 800 ms or less, 0 at 8000 ms or more; the two constants
are a heuristic you can tune). Games with no per-question timing record none,
and then the service is not called.

## Database

Migrations are in `supabase/migrations/`, applied in order:

| File | Adds |
|---|---|
| `...000_init` | tables, owner-only RLS, signup trigger, `memory-photos` bucket |
| `...001_backend_round2` | `questions`, `schedules`, `exercise_sessions`, `is_admin()` |
| `...002_session_minutes` | `minutes` column on `exercise_sessions` |
| `...003_memory_bank` | memory item categories, relationship and date columns |
| `...004_profiles_policy_fix` | `current_role()`, non-recursive policy |
| `...005_users_and_avatars` | `profiles` renamed to `users`, `email`, `avatar_path`, `avatars` bucket |
| `...006_questions_bank` | question bank seed |

Rules: never edit an applied migration, ship fixes as a new one; an RLS policy
must not subquery its own table (use a security definer helper).

**Admins.** `users.role` is `'user'` or `'admin'`. Users cannot change their
own role. Grant it in the SQL editor:
```sql
update public.users set role = 'admin' where id = '<user uuid>';
```
Admins see the question editor from settings.

**Question bank.** `tool/import_questions_bank.py <workbook.xlsx>` regenerates
the seed migration (one `insert ... on conflict (bank_id) do nothing` per row).
Run `python3 tool/check_seed_sql.py <file>` after. Rows marked inactive need an
image that is not hosted yet; an admin pastes an image URL and activates them.
The assessment screens still use built-in content, and only the reasoning game
reads the bank.

## Troubleshooting

**No sound on Linux.** Effects and the voice companion play through
`libpulse-simple` over `dart:ffi` (`lib/core/audio/pulse_audio.dart`), because
`flutter_pcm_sound` has no Linux implementation. The console says which of two
things is missing:

- The client library is not on the `dlopen` path (`libpulse-simple.so.0 not
  found`). On **NixOS** this is the usual case: a `mkShell` does not export its
  packages' libraries, so add them:
  ```
  devShells.default = pkgs.mkShell {
    env.LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath [ pkgs.libpulseaudio ];
    # ...flutter, clang, cmake, ninja, gtk3
  };
  ```
  On other distributions the package is usually `libpulse` and already present.
- No sound server is reachable (`no sound server reachable (connection
  refused)`). Under PipeWire, `pipewire-pulse` must be running. `PULSE_SERVER`
  can point at a remote server.

**Window resize freezes on Linux/Wayland.** A Flutter embedder bug
(flutter/flutter#196663), not app layout. Use XWayland:
`GDK_BACKEND=x11 flutter run -d linux`.

**Android emulator won't create.** `flutter emulators --create` only accepts
`google_apis_playstore` system images.

**Google sign-in returns to the sign-in screen.** The redirect URL is missing
from Supabase's Redirect URLs list (see "Configuration").

**Voice says it is not configured.** Deploy `gemini-token` and set
`GEMINI_API_KEY`.

## Project layout

```
lib/
  core/       config, theme, l10n (ARB + generated), router, network, state, audio, widgets
  features/   auth, onboarding, profile, home, assessment, exercise, ai_analysis,
              memory_bank, schedule, progress, settings, payment, voice_agent
supabase/     migrations/, functions/{gemini-token, ai-analysis}, config.toml
services/     omega-ai, sleep-stress-ai (git submodules)
docker/       Dockerfiles for the services; docker-compose.yml at the root
tool/         merge_arb.py, import_questions_bank.py, check_seed_sql.py
test/         one test file per area
```

Checks: `flutter analyze` and `flutter test`. `flutter gen-l10n` after any ARB
change. Strings are added with `python3 tool/merge_arb.py strings.json`
(`{ "key": ["English", "Arabic"] }`). See `AGENTS.md` for contributor and agent
conventions.
