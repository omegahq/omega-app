# Omega (Flutter port)

Flutter port of the Omega HTML prototype (cognitive / memory-care app,
Arabic-first, RTL) with a Supabase backend. This is **drop 1: the foundation**.
See "Status" for what is real and what is stubbed.

## Stack

| Layer | Choice |
|---|---|
| State | `flutter_riverpod` 2 (plain `Notifier`s, no codegen yet) |
| Routing | `go_router` with a redirect guard (signup -> account-type -> profile -> home) |
| Theme | M3 `ColorScheme.fromSeed(#0E9487)` + `OmegaTokens` `ThemeExtension` (gradients, radii, shadows), swapped per view mode (self / child / memory) |
| Fonts | Poppins + Cairo, bundled in `assets/fonts` (OFL licenses included) |
| i18n | `gen-l10n`, ARB in `lib/core/l10n/arb`, Arabic default, RTL via `Directionality` / `*Directional` widgets |
| Backend | Supabase: Auth, Postgres (RLS), Storage, Edge Function |

Note: this Flutter SDK (3.14 Dart / stable Nov 2026) deprecates
`package:flutter/material.dart` in favour of `material_ui` / `cupertino_ui`, so
the code imports those (both are in `pubspec.yaml`). If you build with an older
SDK, swap the imports back.

## Layout

```
lib/
  core/{config,theme,l10n,router,network,state,widgets}
  features/
    auth/        data/ domain/ presentation/   signup + login
    onboarding/  account type, profile setup, care-profile setup
    profile/     ProfileState, controller, Supabase repository
    home/        the hub (3 view modes), session plan, person switcher
    ai_analysis/ report model + Dart logic, repository, 4 result screens
    assessment/  intro, 5 assessments, shared shell widgets
    memory_bank/ Supabase Storage + table access (no UI yet)
    voice_agent/ ephemeral-token fetch (no live audio yet)
supabase/
  migrations/20261201000000_init.sql
  migrations/20261201000001_backend_round2.sql
  functions/gemini-token/index.ts
  functions/ai-analysis/index.ts
services/        git submodules: omega-ai, sleep-stress-ai
docker/          Dockerfiles for the submodules; docker-compose.yml at root
```

## Setup

1. Create a Supabase project.
2. Apply the schema: `supabase link --project-ref <ref> && supabase db push`
   (or paste `supabase/migrations/20261201000000_init.sql` into the SQL editor).
   It creates the tables, owner-only RLS, a signup trigger that creates the
   user row, and the private `memory-photos` and `avatars` buckets with
   per-user folder policies. Migration `20261201000005` renames `profiles` to
   `users` and adds `email` + `avatar_path`; run `supabase db push` after
   pulling the patches so it applies in order.
3. Auth: for quick testing turn off "Confirm email" (Auth > Providers > Email);
   otherwise signup shows "check your email" and you log in afterwards.
   **Google sign-in** (the only social login; Apple was removed). Code is done;
   you configure these yourself:
   - Google Cloud Console > APIs & Services > OAuth consent screen: set it up
     (External is fine for testing, add yourself as a test user).
   - Credentials > Create OAuth client ID > **Web application**. Authorized
     redirect URI: `https://<ref>.supabase.co/auth/v1/callback`. Copy the
     client ID and secret. Supabase's browser flow needs only this one web
     client; no Android, iOS or desktop client IDs and no SHA-1 are needed.
   - Supabase > Authentication > Providers > Google: enable, paste the client
     ID and secret, save.
   - Supabase > Authentication > URL Configuration > Redirect URLs, add:
     `com.omega.omegaapp://login-callback/` (Android, iOS),
     `http://127.0.0.1:53682/**` (Linux and Windows desktop loopback),
     and your web origin, e.g. `http://localhost:3000/**` (web).
     Site URL can stay as is.
   - Android and iOS need no further setup: the scheme
     `com.omega.omegaapp` is already in AndroidManifest.xml and Info.plist.
     If you change the application id, change the scheme in both files and
     `AuthRepository.mobileRedirect`.
4. Edge Function (voice token):
   ```
   supabase secrets set GEMINI_API_KEY=<your key>
   supabase functions deploy gemini-token
   ```
5. Run:
   ```
   flutter pub get
   flutter gen-l10n
   flutter run --dart-define-from-file=supabase/.env.pub
   ```
   Without the two defines the app runs in **local mode**: auth is simulated and
   data lives only in SharedPreferences. Good for UI work, not for production.

Platform notes: `android/`, `ios/`, `web/` were generated with `flutter create`.
iOS `Info.plist` has photo-library and microphone usage strings. Android needs
the usual `INTERNET` permission (present in the default template for debug;
check release `AndroidManifest.xml` before shipping).

Checks: `flutter analyze` (clean), `flutter test` (73 tests: router guards, the
local-mode onboarding flow, memory-mode home, session plan, backend sync,
progress data, the question bank, the voice session, sound synthesis and the
Linux audio backend).

## Troubleshooting

**No sound effects on Linux.** Effects play through `libpulse-simple` over
`dart:ffi` (see `lib/core/audio/pulse_audio.dart`); the Android/iOS/macOS path
uses `flutter_pcm_sound`, which has no Linux implementation at all. Two things
have to be true on Linux, and the console says which one is missing:

- The client library must be on the `dlopen` path. If the log says
  `libpulse-simple.so.0 not found`, the library is not visible to the process.
  On **NixOS** this is the usual case: a `mkShell` does not export the
  libraries of the packages it contains, so add them explicitly, for example
  ```
  devShells.default = pkgs.mkShell {
    LD_LIBRARY_PATH = lib.makeLibraryPath [ pkgs.pulseaudio ];
    # ...flutter, clang, cmake, ninja, gtk3
  };
  ```
  `flutter run` launched from that shell then finds `libpulse-simple.so.0`. On
  other distributions the package is usually `libpulse` and already present.
- A sound server must be reachable. If the log says
  `no sound server reachable (connection refused)`, there is no PulseAudio or
  PipeWire session for this process. Under PipeWire, `pipewire-pulse` provides
  the same ABI and must be running; `PULSE_SERVER` can point at a remote one.

The Gemini voice session's *output* uses `flutter_pcm_sound` and therefore has
no Linux playback yet; it logs that once instead of failing per chunk.

**Window resize freezes the app on Linux/Wayland.** This is the Flutter
embedder bug flutter/flutter#196663, not app layout. Run under XWayland with
`GDK_BACKEND=x11 flutter run -d linux` until it is fixed upstream.

## AI analysis

Both phoenix-industries repos are thin Gemini wrappers (no trained model), so:

- **Ported to Dart** (`lib/features/ai_analysis/domain`): weakest-3 weekly plan,
  previous-assessment comparison, overall score, and the prototype's priority
  plan with time-budget scaling.
- **Kept in Python** (needs the Gemini key, which must not ship in the app):
  `services/omega-ai` and `services/sleep-stress-ai`, git submodules, built by
  `docker-compose.yml` using `docker/*.Dockerfile` (submodules are not edited;
  sleep_stress_ai's flat layout is rearranged inside its image because its
  `main.py` imports `routes.` / `services.` packages that do not exist upstream).
- **Edge Function** `ai-analysis` (JWT required) proxies `{kind, payload}` to the
  services (`OMEGA_AI_URL`, `SLEEP_STRESS_URL` secrets).
- **Client** (`AiAnalysisRepository`): Edge Function -> (local mode only)
  `--dart-define=OMEGA_AI_URL=http://host:8001` -> deterministic local report with
  no AI text. `OmegaReport.source` says which; the profile screen shows AI text
  only when it came from the service and a muted note otherwise.

Run the services:

```
git submodule update --init
cp .env.example .env            # set GEMINI_API_KEY
docker compose up --build       # omega-ai :8001, sleep-stress :8002
```

Reaction Speed: OMEGA-AI requires it. The assessments now record the time of
each question (`ResponseRecorder`: fireflies/conveyor taps from spawn to tap,
Stroop, reasoning, matrix, mirror, chest, reach). Samples are stored locally
(`skill_responses`) and in `assessment_results.details.responses`. The median is
mapped to a 0-100 score by `ReactionSummary` (100 at 800 ms or less, 0 at
8000 ms or more: my heuristic, tune the two constants). Memory, card-match and
sliding-puzzle record no timing (multi-step games). With no recorded timing the
service is not called and the local report is shown. OMEGA-AI's
default model `gemini-3.5-flash-lite` is unverified, compose overrides it with
`gemini-2.5-flash`. Not run: docker was unavailable here, so the images, compose
file and Edge Function are untested; the Python modules were exercised with
FastAPI's test client (validation 422, no-key 503, health, sleep-stress root).
sleep_stress_ai has no screen in the prototype; only the backend and the
`SleepStressSurvey` model exist, and its scoring rubric stays in the service.

## Status

Implemented
- Theme system, per-mode token swap, bundled fonts, Arabic default + EN toggle.
- Router + guards, onboarding flow, local persistence, Supabase write-through
  for profile, care persons (with photo upload to Storage) and assessment results.
- Screens: signup/login (validation, strength meter, forgot password), account
  type, profile setup, care profile setup, home hub (assessment hero, today's
  workout card, skill bars, memory-care hero, person switcher, settings sheet),
  assessment intro, and the five assessments in assessment mode, all 3 games
  each: memory, attention, problem solving, visual, reasoning (shared shell:
  exit confirm, progress pills, language button, avatar result screen).
- SQL migration, RLS, Storage policies, `gemini-token` Edge Function.
- assessment-complete (confetti), ai-analysis (10 s animation + real analysis),
  cognitive-profile, personalized-plan. See "AI analysis".

Stubbed / not done (snackbar "not ported yet" or absent)
- Social sign-in (Google / Apple buttons are visual only).
- Voice: only the token fetch exists. No Gemini Live WebSocket, mic capture
  (PCM16 16 kHz) or 24 kHz playback. The memory-mode "start" button fetches a
  token and says so. The Edge Function is untested against a live key.
- Assessments: training mode of each skill (the `omega_*_mode=train` branch used
  from the exercises screens) is not ported; no lantern tones (WebAudio); no
  resume of a half-finished memory run; the language button switches the
  locale live instead of restarting the game. Accuracy formulas match the HTML.
- personalized-plan's "See Weekly Schedule" goes home (weekly-schedule not ported).
  Finishing reasoning now goes to assessment-complete (the prototype goes home);
  revert by changing `onNext` in `reasoning_assessment_screen.dart`.
- Home: weekly chart, Progress / Schedule / See all, memory-bank populated state,
  daily check-in sheet, games hub, per-skill levels (approximated from accuracy).
- Exercises (instructions/play), personal-memory-bank/play, parent-dashboard,
  weekly-schedule, progress, payment, profile-settings, add-person (place/event).
- Per-person assessment scores are not cached locally; switching person clears
  the displayed scores (remote load covers the owner only so far).
- `session_memories` and `daily_checkins` tables exist but no client code writes them yet.
  `schedules` is written by the weekly-schedule screen; `exercise_sessions`
  (migration 0002) is written at each exercise's game-over.
- Logo sprout sway animation; hover/press animations are simplified.
- Not verified on a device or emulator; not run against a real Supabase project.

## Users, email and profile photos (migration 20261201000005)

The account row lives in `public.users` (renamed from `profiles`). It carries
`email`, mirrored from `auth.users.email` by the signup trigger and refreshed
by the app on every profile write, plus `avatar_path`, the object key of the
profile photo inside the private `avatars` bucket (`<uid>/avatar.jpg`).

- Storage RLS: four policies on `storage.objects` for `bucket_id = 'avatars'`
  keyed on `(storage.foldername(name))[1] = auth.uid()::text`, so a user can
  only read and write their own folder. The bucket is private; the app shows
  the photo through a 1 hour signed URL.
- App side: `ProfileAvatar` (home header, settings header) renders the picked
  local file immediately, then the uploaded object; tapping the settings
  header opens the image picker and uploads.
- Accounts created before the migration ran have no row (the trigger only
  fires for new signups). The app heals it: `saveProfile` updates, and inserts
  when no row comes back, so one profile write recreates it.

## User roles and the question bank (migration 20261201000001)

`users.role` is `'user'` (default) or `'admin'`. Users cannot change their
own role: the `users` update policy pins `role` to its stored value through
`public.current_role()` (a security definer helper, added in 20261201000004
to avoid a self-referential policy), so grants happen only through the SQL
editor or the service role:

```sql
update public.users set role = 'admin' where id = '<user uuid>';
```

Admins manage the shared `questions` table (RLS: everyone reads `active`
rows, only `public.is_admin()` writes). Today the app consumes kind
`reasoning-logic` (payload `{text, textAR, options, optionsAR, answer}`);
the reasoning game mixes remote rows 50/50 with its built-in pool and falls
back to built-ins when the bank is empty. More kinds
(`reasoning-math|pattern|compare`, `assessment-<skill>`) are reserved for
later drops. Admin screens are not part of this drop; the role is exposed in
app state as `ProfileState.isAdmin`.
