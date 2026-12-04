# Self-hosting Omega's Supabase backend

Omega's backend is Supabase: Auth, Postgres with row level security, Storage,
and two Edge Functions. All of it can run on your own server with the official
self-hosted Docker Compose stack. Nothing in the app is tied to the managed
platform.

The two Python AI services in `services/` are in the same compose file, but
they are not part of Supabase and are not started by `docker compose up
supabase`: they are separate images built from the submodules, reached through
the `ai-analysis` function. The Gemini API itself is of course still Google's.

---

## 1. What the app needs from the backend

| Piece | Used by | Self-hosted by |
| --- | --- | --- |
| Auth: email + password, Google OAuth | `lib/features/auth` | `auth` service (GoTrue) |
| Postgres tables + RLS | every repository | `db` service (Postgres 17) |
| Storage buckets `memory-photos`, `avatars`, `question-images` | memory bank, profile, questions | `storage` service |
| Edge Function `ai-analysis` | AI analysis + sleep/stress survey | `functions` service |
| Edge Function `gemini-token` | voice agent | `functions` service |
| Realtime | not used | ignore |

If `SUPABASE_URL` or `SUPABASE_ANON_KEY` is empty the app boots in local mode:
auth is simulated and data stays in SharedPreferences. That build never talks
to your server, so make sure the shipped build has both values.

## 2. Server

- 4 GB RAM, 2 cores, 40 GB disk minimum. 8 GB / 4 cores / 80 GB recommended
  once you add Studio and the AI services.
- Docker Engine with Compose v2, plus `git`, `openssl`, `jq`.
- A domain name with TLS in front of the gateway. Google rejects `http://`
  OAuth callbacks except for `localhost`.

## 3. Run the stack from this repo

The whole backend is declared in the repo's `docker-compose.yml`, so a clone is
all you need:

```sh
cp .env.example .env
sh supabase/docker/utils/generate-keys.sh --update-env
docker compose up supabase
```

The first command copies the settings template, which covers the Supabase
stack, the two AI services and the app's Gemini key. The second replaces every
placeholder secret in `.env` with a generated one and signs a matching pair of
anon and service_role keys, which have to share `JWT_SECRET` or nothing
authenticates. `.env` is gitignored.

`docker compose up supabase` starts the `supabase` service, the API gateway,
and everything declared as its dependency:

| Service | What it is |
| --- | --- |
| `supabase` | Envoy API gateway, published on port 8000. Entry point for REST, Auth, Storage and Functions |
| `studio` | Supabase Studio, reached through the gateway, behind HTTP basic auth |
| `auth` | GoTrue: signup, sign in, Google OAuth, JWTs |
| `rest` | PostgREST, serving `public` and `graphql_public` over `/rest/v1/` |
| `realtime` | Realtime websockets. Omega does not use it; it is here because the upstream stack includes it |
| `storage` + `imgproxy` | Object storage for the three buckets, plus image resizing |
| `meta` | postgres-meta, the database layer Studio talks to |
| `functions` | Deno edge runtime serving `ai-analysis` and `gemini-token` |
| `db` | Postgres 17 with the Supabase extensions and roles |
| `supavisor` | Connection pooler, publishes 5432 (session) and 6543 (transaction) |
| `migrate` | One-shot: applies `supabase/migrations`, then exits |

`docker compose up` with no service name starts this stack, the two AI services
from section 7, the Flutter web app from section 10 and the `caddy` proxy in
front of them. Naming `supabase` keeps
it to the backend. Every service in the file shares one bridge network called
`omega`, so they resolve each other by service name.

Add `-d` to run it in the background, then:

```sh
docker compose config -q          # check the file before starting
docker compose ps                 # everything should be running (healthy)
docker compose logs -f auth       # follow one service
docker compose logs migrate       # see the migrations apply
docker compose down               # stop
docker compose down -v            # stop and delete the database and cache volumes
```

Studio is at `http://localhost:8000`, with `DASHBOARD_USERNAME` and
`DASHBOARD_PASSWORD` from `.env`. The API is on the same port: `/rest/v1/`,
`/auth/v1/`, `/storage/v1/`, `/functions/v1/`.

To run only part of it, name the services you need, for example
`docker compose up -d db migrate auth rest storage functions`. Anything you
name pulls in its own dependencies.

If a container fails right after you change this file, suspect stale containers
before the config. Changing the network layout (as patches 0096 and 0097 did)
leaves the previous containers on the previous network, and Compose reuses
them, so a service answers its own health check while its neighbour cannot
resolve it. `docker compose down --remove-orphans` and then `docker compose up`
clears it. `docker compose ps` shows what is unhealthy and
`docker compose logs <service>` shows why.

The vendored files under `supabase/docker/` (Envoy config, database init SQL,
functions router, pooler config) come from
https://github.com/supabase/supabase at tag `self-hosted/v0.8.6`, directory
`docker/`. To upgrade later, re-copy that directory and keep the local edits
listed at the top of `docker-compose.yml`.

## 4. `.env`: the keys that matter

`.env` lives at the repo root, because that is the directory you run compose
from. The template is `.env.example`, which is the upstream Supabase template
plus a short Omega section at the end.

| Key | What to put |
| --- | --- |
| `SUPABASE_PUBLIC_URL` | Public base URL of this instance, e.g. `http://localhost:8000` or `https://supa.example.com`. This is the app's `SUPABASE_URL` |
| `API_EXTERNAL_URL` | `http://localhost:8000/auth/v1`, or the public equivalent |
| `SITE_URL` | Where Auth sends users after a link. Use your web origin |
| `POSTGRES_PASSWORD` | Generated by `generate-keys.sh` |
| `JWT_SECRET` | Generated. Auth signs tokens with it, every other service verifies with it |
| `ANON_KEY` | Generated. This is the app's `SUPABASE_ANON_KEY` |
| `SERVICE_ROLE_KEY` | Generated. Server-side only, never in the app |
| `DASHBOARD_USERNAME` / `DASHBOARD_PASSWORD` | Studio login |
| `FUNCTIONS_VERIFY_JWT` | `true` in the template. Leave it true, see section 6 |
| `ADDITIONAL_REDIRECT_URLS` | Already set to the app's two redirect URLs, see section 8 |
| `ENABLE_EMAIL_AUTOCONFIRM` | `true` in the template so signup works with no mail server. Set it back to `false` and fill in `SMTP_*` before anyone else uses the instance |
| `GEMINI_API_KEY` | For `gemini-token` and for both AI services, at the bottom of the template |
| `OMEGA_AI_URL`, `SLEEP_STRESS_URL` | Base URLs of the two Python services, for `ai-analysis`. The template points at the compose service names |

Newer upstream releases also generate `SUPABASE_PUBLISHABLE_KEY` /
`SUPABASE_SECRET_KEY` (opaque `sb_publishable_...` keys). You can leave them
empty: the legacy `ANON_KEY` / `SERVICE_ROLE_KEY` JWTs work and are what this
guide uses. **UNVERIFIED**: whether `supabase_flutter` behaves identically when
handed an `sb_publishable_...` key as `SUPABASE_ANON_KEY`.

After changing a value, recreate the containers that read it:

```sh
docker compose up -d --force-recreate auth functions
```

## 5. Migrations

The `migrate` service applies them for you. It waits for Postgres to be
healthy, then runs `supabase/docker/migrate.sh`, which applies
`supabase/migrations/*.sql` in filename order and records each file in the
`omega_migrations.applied` table. Each file runs in its own transaction, so a
failure rolls that file back and the next run picks it up from there. Re-running
is a no-op, which is why the service can stay in the compose file.

The eight files are order dependent: `20261201000005` renames the `profiles`
table that `20261201000000` creates, and `20261201000002` alters a table from
`...0001`. Do not skip one or apply them out of order.

| File | What it does |
| --- | --- |
| `20261201000000_init.sql` | `pgcrypto`, `profiles`, memory bank tables, RLS + `updated_at` triggers, `on_auth_user_created` signup trigger, `memory-photos` bucket |
| `20261201000001_backend_round2.sql` | `exercise_sessions`, roles on profiles + admin helper, question bank tables |
| `20261201000002_session_minutes.sql` | adds `exercise_sessions.minutes` |
| `20261201000003_memory_bank.sql` | memory bank round 2: category and relationship columns |
| `20261201000004_profiles_policy_fix.sql` | replaces the recursive profile policy with a security definer helper |
| `20261201000005_users_and_avatars.sql` | renames `profiles` to `users`, mirrors `auth.users.email`, `avatars` bucket + policies |
| `20261201000006_questions_bank.sql` | the seeded question bank (about 2500 lines) |
| `20261201000007_question_images.sql` | public `question-images` bucket, admin-only writes |

The buckets come from the migrations, so Storage needs no manual setup.
`memory-photos` and `avatars` are private (the app reads them through signed
URLs), `question-images` is public.

To see what happened:

```sh
docker compose logs migrate
docker compose run --rm migrate   # re-run by hand; applied files are skipped
```

To apply them by hand instead, for instance against a remote database:

```sh
for f in $(ls supabase/migrations/*.sql | sort); do
  echo "applying $f"
  psql "$DB_URL" -v ON_ERROR_STOP=1 --single-transaction -f "$f" || break
done
```

`$DB_URL` is `postgresql://postgres:<POSTGRES_PASSWORD>@<host>:5432/postgres`.
Use the direct 5432 port, not the 6543 transaction pooler: DDL through the
pooler is asking for trouble. If you apply files by hand, also insert their
names into `omega_migrations.applied`, or the `migrate` service will try to
re-apply them.

The Supabase CLI can also push to a self-hosted database:

```sh
cd /path/to/omega          # the directory that holds supabase/config.toml
supabase db push --remote='postgresql://postgres:<POSTGRES_PASSWORD>@db.example.com:5432/postgres' --yes
```

`--db-url` still works in CLI v3 but is deprecated and removed in v4. Do not mix
the CLI's `supabase_migrations.schema_migrations` history with
`omega_migrations.applied`: pick one path per database.

`supabase/config.toml` in this repo only exists so the CLI can deploy functions
and push migrations. The Docker stack does not read it, so the `verify_jwt`
lines in it have no effect here. That matters in the next section.

## 6. Edge functions

Both functions are mounted straight from the repo:

```yaml
  functions:
    volumes:
      - ./supabase/docker/volumes/functions:/home/deno/functions:z
      - ./supabase/functions/ai-analysis:/home/deno/functions/ai-analysis:ro,z
      - ./supabase/functions/gemini-token:/home/deno/functions/gemini-token:ro,z
```

The runtime scans `/home/deno/functions` at startup, so `ai-analysis` and
`gemini-token` are served at `/functions/v1/ai-analysis` and
`/functions/v1/gemini-token` with no deploy step. After editing a function:

```sh
docker compose restart functions
```

A restart stops the running workers, so the next request boots a worker from
the new code. Use `docker compose up -d --force-recreate functions` instead
when you changed environment variables, since those are only read when the
container is created. Studio's Edge Functions page mounts the same directory,
so you can confirm both functions are listed there.

Secrets and URLs come from `.env` through the compose file. `supabase secrets
set` is a managed-platform command and does nothing here.

| Variable | Function | Value |
| --- | --- | --- |
| `GEMINI_API_KEY` | `gemini-token` | Your Gemini API key |
| `OMEGA_AI_URL` | `ai-analysis` | Base URL of `services/omega-ai`, no trailing `/analyze` |
| `SLEEP_STRESS_URL` | `ai-analysis` | Base URL of `services/sleep-stress-ai`, no trailing path |

### `VERIFY_JWT` is global, and this is the one place to be careful

Both functions were written assuming the platform's per-function
`verify_jwt = true`: the function code itself checks no token. On the
self-hosted stack, JWT verification is a single switch for the whole functions
service:

```yaml
  functions:
    environment:
      # TODO: Allow configuring VERIFY_JWT per function.
      VERIFY_JWT: "${FUNCTIONS_VERIFY_JWT}"
```

The template sets `FUNCTIONS_VERIFY_JWT=true`, which is what you want. With it
false, `gemini-token` mints Gemini Live tokens for anyone who can reach the
URL, and `ai-analysis` spends your Gemini quota for anyone who can reach it.

With it on, the router requires a valid `Authorization: Bearer <access token>`
on every function request, which is exactly what `supabase_flutter`'s
`functions.invoke` sends for a signed-in user. The side effect is that the
stock `hello` example also needs a token.

If you would rather keep the switch off, add a token check inside each function
instead. That is a code change I have not made. **UNVERIFIED**: I have not run
either function against a self-hosted runtime.

### About `gemini-token`'s dependency

`gemini-token/index.ts` imports `npm:@google/genai`. The self-hosted
`edge-runtime` image is Deno based and resolves `npm:` specifiers, so the first
invocation downloads the package into the container's Deno cache, which means
the container needs outbound internet access on first call. **UNVERIFIED**:
that this resolves cleanly on `supabase/edge-runtime:v1.79.2`. If it does not,
the fix is to vendor the import or pin a version in the function directory.

## 7. The two Python AI services

They are in the same compose file, built from the submodules:

```sh
git submodule update --init
docker compose up -d omega-ai sleep-stress
```

`omega-ai` listens on port 8000 inside the network (published on
`127.0.0.1:8001`) and serves `GET /health` and `POST /analyze`.
`sleep-stress` listens on 8000 (published on `127.0.0.1:8002`) and serves
`GET /` and `POST /api/sleep-stress/analyze`. Both ports are bound to
localhost on purpose: neither service has any auth, which is why the app only
reaches them through the `ai-analysis` function.

The Dockerfiles in `docker/` do the layout work the submodules need. The
sleep-stress submodule keeps its files flat but has imported them both ways
across revisions: `from sleep_stress_router import ...` and
`from routes.sleep_stress_router import ...`, and the router does the same with
the service module. So the image lays each module out twice, flat next to
`main.py` and inside `routes/` and `services/` packages, and whichever import
the checked-out revision uses resolves. If you run the module by hand, pick the
layout your revision expects, or copy it the way the Dockerfile does.

Both services read `GEMINI_API_KEY` themselves, so the key is needed in two
places: the functions container and these services.

### The Caddy proxy in front of them

A `caddy` service routes two prefixes and strips them before forwarding:

| Path | Upstream |
| --- | --- |
| `/services/omega-ai/*` | `omega-ai:8000`, so `/services/omega-ai/analyze` arrives as `POST /analyze` |
| `/services/sleep-stress-ai/*` | `sleep-stress:8000`, so `/services/sleep-stress-ai/api/sleep-stress/analyze` arrives as `POST /api/sleep-stress/analyze` |
| `/supabase/*` | `supabase:8000`, the API gateway, so `/supabase/auth/v1/token` arrives as `POST /auth/v1/token` |
| everything else | the Flutter web app, served from `/srv` (section 10) |

The config is `docker/Caddyfile`, mounted read-only at
`/etc/caddy/Caddyfile`. It is plain HTTP inside the network with `admin off` and
`auto_https off`: it is an internal entry point, not a public front door.
A bare `/services/omega-ai` redirects to `/services/omega-ai/`, and the old
flat `/omega-ai/*` and `/sleep-stress-ai/*` paths answer a 308 to the
`/services/...` equivalent, so an `.env` written before the move keeps working.
Caddy publishes `127.0.0.1:${CADDY_HTTP_PORT:-8080}`, which is both the port to
test from the host and the port a tunnel points at.

`ai-analysis` forwards `{"kind":"omega"}` to `{OMEGA_AI_URL}/analyze` and
`{"kind":"sleep_stress"}` to `{SLEEP_STRESS_URL}/api/sleep-stress/analyze`,
with a 45 second timeout. The template points those at
`http://caddy/services/omega-ai` and `http://caddy/services/sleep-stress-ai`, so
the function only knows about the proxy. If you run the services elsewhere, change those two
values: `localhost` inside the functions container is the container itself, not
your host.

The routing was checked with Caddy 2.11.9 against four dummy upstreams: every
prefix strips to the exact path the upstream expects, query strings survive,
the bare-prefix redirects and the old flat paths answer 308 to the new ones,
and a path that matches no prefix reaches the web app instead of a 404.

### Reaching the services from a hosted project

With hosted Supabase the function runs in Supabase's cloud, not in this compose
network, so `http://caddy/...` is not reachable and the services have to be
public somewhere. They have no auth of their own, so the proxy gates them with a
shared secret instead of exposing them open.

1. Put a random secret in `.env`:

   ```sh
   printf 'OMEGA_SERVICE_TOKEN=%s\n' "$(openssl rand -hex 32)" >> .env
   ```

   The stack refuses to start while it is empty (`${OMEGA_SERVICE_TOKEN:?}` in
   `docker-compose.yml`): Caddy compares the header against that value, and an
   empty one would let every request through.
2. Give the function the same value:

   ```sh
   supabase secrets set OMEGA_SERVICE_TOKEN=<the same value>
   ```

   `ai-analysis` sends it as `X-Omega-Token`. A request without it gets 401.
3. Point a tunnel at Caddy's one listener:

   ```sh
   tailscale funnel --bg 8080        # Caddy's host port, CADDY_HTTP_PORT
   ```

   This makes the whole origin public, not just the AI services: the web app,
   the `/supabase/*` proxy and `/services/*`. The app and the proxy are meant to
   be reachable from a browser; the AI services are not, and the shared secret
   from step 1 is the only thing keeping them closed. If this stack only runs
   the AI services because the app uses hosted Supabase, treat the self-hosted
   Supabase side as public too and keep it a dev stack with nothing in it you
   would not publish.
4. Point the two URLs at the public origin:

   ```sh
   supabase secrets set OMEGA_AI_URL=https://<host>/services/omega-ai \
                           SLEEP_STRESS_URL=https://<host>/services/sleep-stress-ai
   ```

The gate was checked with Caddy 2.11.9: with the secret both prefixes strip to
the path the upstream expects and a POST passes through, and without it the
answer is 401. There is one listener, so what the tunnel exposes is exactly what
`127.0.0.1:8080` serves locally.

### Putting Supabase behind the prefix

`/supabase/*` forwards to the gateway with the prefix removed, which is all it
takes, because the gateway already serves `/auth/v1`, `/rest/v1`,
`/storage/v1`, `/realtime/v1` and `/functions/v1`. To use it, point the URLs in
`.env` at the prefix:

```sh
SUPABASE_PUBLIC_URL=http://localhost:8080/supabase
API_EXTERNAL_URL=http://localhost:8080/supabase/auth/v1
```

then `docker compose up -d --force-recreate auth rest storage studio` and build
the app with `--dart-define=SUPABASE_URL=http://localhost:8080/supabase`. Auth,
REST, Storage (including the public object URLs it builds from
`SUPABASE_PUBLIC_URL`) and the functions all land in the right place.

Studio is the exception. It is served at the gateway root and does not support a
sub-path (upstream issue
[#28885](https://github.com/supabase/supabase/issues/28885)), so
`/supabase/studio` does not work: open Studio on `http://localhost:8000`
instead. If you want Studio on the same hostname, give it a subdomain rather
than a path; that is one extra Caddy site block, which I have not added.

## 8. Auth

Email and password work out of the box. Two settings to decide first:

- `ENABLE_EMAIL_AUTOCONFIRM` is `true` in the template, so signup works with no
  mail server. Before anyone else uses the instance, set it to `false`, fill in
  `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASS`, `SMTP_ADMIN_EMAIL` and
  `SMTP_SENDER_NAME`, and recreate the auth container.
- `SITE_URL` is where Auth sends users after an email link.

Google sign-in needs four things:

1. In Google Cloud Console, create an OAuth client of type Web application and
   add the redirect URI `https://<your-domain>/auth/v1/callback`. `http://`
   callbacks are rejected except on `localhost`.
2. In `.env`:

```sh
GOOGLE_ENABLED=true
GOOGLE_CLIENT_ID=....apps.googleusercontent.com
GOOGLE_SECRET=...
```

3. In `docker-compose.yml`, uncomment the four `GOTRUE_EXTERNAL_GOOGLE_*` lines
   on the `auth` service. They read `GOTRUE_EXTERNAL_GOOGLE_REDIRECT_URI:
   ${API_EXTERNAL_URL}/callback`.
4. `docker compose up -d --force-recreate auth`, then check:

```sh
curl -H 'apikey: <ANON_KEY>' https://<your-domain>/auth/v1/settings
```

The response should list `"google": true` under `external`.

The app also needs its own redirect URLs allowed. `ADDITIONAL_REDIRECT_URLS`
becomes `GOTRUE_URI_ALLOW_LIST` and takes a comma separated list. The template
already has it set:

```sh
ADDITIONAL_REDIRECT_URLS=com.omega.omegaapp://login-callback/,http://127.0.0.1:53682/
```

Those are the two native ones: the Android/iOS deep link scheme
`com.omega.omegaapp://login-callback/` and the Linux/Windows loopback port
`53682`. A web build passes the origin that served it (`Uri.base.origin`), so
add that origin with a wildcard as well, `https://your-host/**`, and set
`SITE_URL` to it: `SITE_URL` is where Auth sends the browser when a request
carries no redirect URL, and it is the base for confirmation and recovery
links. Without a matching entry Auth will not send the browser back to that
URL.

## 9. Pointing the app at your instance

Both values are compile-time `--dart-define`s, so they are baked into the build:

```sh
flutter run \
  --dart-define=SUPABASE_URL=https://supa.example.com \
  --dart-define=SUPABASE_ANON_KEY=<ANON_KEY from .env>

flutter build apk --release \
  --dart-define=SUPABASE_URL=https://supa.example.com \
  --dart-define=SUPABASE_ANON_KEY=<ANON_KEY>
```

`SUPABASE_URL` is `SUPABASE_PUBLIC_URL` from `.env`. `SUPABASE_ANON_KEY` is
`ANON_KEY`. Do not use `SERVICE_ROLE_KEY` in the app: it bypasses RLS.

If the app runs on a phone against a server on your LAN, use an address the
phone can reach and make sure it is in `ADDITIONAL_REDIRECT_URLS` too.

## 10. The Flutter web app

The app is served by the same `caddy` proxy at `/`, from a build you make on the
host. Docker does not build it: the proxy mounts `build/web` read-only at `/srv`
and serves it as static files, so a rebuild is `flutter build web` and a browser
refresh, with no image build and no container recreate.

```sh
flutter build web --release \
  --dart-define=SUPABASE_URL=https://your-host/supabase \
  --dart-define=SUPABASE_ANON_KEY=<ANON_KEY from .env>

docker compose up -d caddy      # first time, or after editing this file
```

`SUPABASE_URL` is the URL the browser uses: the proxy origin plus `/supabase`,
so the app and its backends share one origin and there is no CORS between them.
`SUPABASE_ANON_KEY` is `ANON_KEY` from `.env`, never the service role key. Both
are compile-time `--dart-define` values baked into the bundle, so changing either
means rebuilding on the host; nothing in `.env` or in compose changes what is
already built. With both empty the build produces local mode: simulated auth,
data in the browser's own storage, no backend.

The catch-all block in `docker/Caddyfile` does the serving:

- `root * /srv` with `try_files {path} /index.html`: a refresh on a client-side
  route (`/settings`, `/home`, ...) returns the app instead of a 404, and a real
  file is served as a file.
- The `handle_path` blocks for `/services/*` and `/supabase/*` are matched
  before the catch-all, so API traffic is never served as app files.
- Cache policy by file kind: hashed build output (`/assets/*`, `/canvaskit/*`)
  for a year, icons and images for a week, everything else (`index.html`,
  `flutter_bootstrap.js`, and every SPA fallback) `no-cache`, so a rebuild
  reaches the browser.

The mount is `./build/web:/srv:ro` in `docker-compose.yml`. If `build/web` does
not exist when the stack starts, Docker creates an empty directory and every app
request answers 404, so build first. `mkdir -p build/web` is enough to bring the
API routes up without the app.

### COOP and COEP

The catch-all block sends:

```
Cross-Origin-Opener-Policy: same-origin
Cross-Origin-Embedder-Policy: credentialless
```

COOP is harmless for the default JavaScript build; the one thing it breaks is a
popup-based OAuth flow, and this app redirects instead of opening a popup.

COEP is `credentialless` rather than `require-corp` on purpose. `require-corp`
blocks every cross-origin image or font that does not send
`Cross-Origin-Resource-Policy`, which includes Supabase Storage objects and
Google avatars, so profile and question images would stop loading.
`credentialless` still enables cross-origin isolation in Chromium, which is what
a multithreaded `flutter build web --wasm` needs, and loads those images
anonymously instead of blocking them. Firefox and Safari ignore it: no isolation
there, and nothing breaks. Moving to a multithreaded wasm build means switching
to `require-corp` and making every cross-origin asset send
`Cross-Origin-Resource-Policy`.

### Google sign-in on web

Two `.env` values decide where the browser comes back to. On web the app
passes `redirectTo: Uri.base.origin` (`lib/features/auth/data/auth_repository.dart`),
so the browser returns to the origin that served the app, whatever address that
is. That origin has to be in the allow list, and `SITE_URL` should match it:

```
SITE_URL=https://your-host
ADDITIONAL_REDIRECT_URLS=com.omega.omegaapp://login-callback/,http://127.0.0.1:53682/,https://your-host/**
```

`SITE_URL` ships as `http://localhost:3000` from the upstream template, which
sends the browser to a dead page after consent. The allow-list entry needs the
`/**` wildcard: entries match exactly unless they contain a glob, `*` does not
cross a `/` and `**` does. No `/login-callback` route is needed on web: the SDK
reads the `?code=` (PKCE) out of the return URL, exchanges it, and clears it
from the address bar, and the router's guard then sends the user to `/home` or
to the next onboarding step.

### COOP and COEP

The static server sends:

```
Cross-Origin-Opener-Policy: same-origin
Cross-Origin-Embedder-Policy: credentialless
```

COOP is harmless for the default JavaScript build; the one thing it breaks is a
popup-based OAuth flow, and this app redirects instead of opening a popup.

COEP is `credentialless` rather than `require-corp` on purpose. `require-corp`
blocks every cross-origin image or font that does not send
`Cross-Origin-Resource-Policy`, which includes Supabase Storage objects and
Google avatars, so profile and question images would stop loading.
`credentialless` still enables cross-origin isolation in Chromium, which is what
a multithreaded `flutter build web --wasm` needs, and loads those images
anonymously instead of blocking them. Firefox and Safari ignore it: no
isolation there, and nothing breaks. Moving to a multithreaded wasm build means
switching to `require-corp` and making every cross-origin asset send
`Cross-Origin-Resource-Policy`.

## 11. Smoke test

```sh
# gateway and auth are up
curl -s https://supa.example.com/auth/v1/health
curl -s -H 'apikey: <ANON_KEY>' https://supa.example.com/auth/v1/settings

# the signup trigger fires and creates the users row
# (create an account in the app, then:)
psql "$DB_URL" -c 'select id, email, role from public.users;'

# functions reject anonymous calls when VERIFY_JWT is on
curl -s -X POST https://supa.example.com/functions/v1/ai-analysis -d '{}'
# expect an auth error, not a 200

# and answer signed-in calls through the app: one AI analysis, one memory
# photo upload, one avatar change, one question image load

# the web app is served at the proxy root, and a client-side route returns it
curl -sI http://localhost:8080/ | head -1
curl -s http://localhost:8080/settings | grep -o '<title>[^<]*</title>'
```

A memory photo that uploads but shows as a broken image usually means the
private bucket's signed URL path is fine but the object policies did not apply,
so re-check that `20261201000000_init.sql` ran to completion.

## 12. Not verified

- `docker compose up supabase` has not been run: this repo was edited without a
  Docker daemon available. The compose file parses as YAML, every `${VAR}` it
  uses is defined in `.env.example` or has a default, and the service graph and
  mounts were checked by reading the parsed structure. That is not the same as a
  stack that came up healthy.
- `supabase/docker/migrate.sh` has not been executed against a live database.
- The two AI images were not built here (no Docker available), and neither AI
  service has been called through a self-hosted `ai-analysis`. The Caddy routing
  was tested outside Docker, against dummy upstreams on the same paths, not
  inside this compose stack.
- The `/supabase` prefix was verified as path rewriting only. Nobody has signed
  in, uploaded, or called a function through it against a real gateway.
- The web app has not been opened in a browser. What was checked is the serving
  side: a real `flutter build web` on Flutter 3.50.1 produced `build/web`, and
  Caddy 2.11.9 served that directory through this exact `docker/Caddyfile` with
  the headers, the cache policy and the `index.html` fallback. Anything that
  only fails at runtime on web is still unknown.
- Studio behind a path prefix: unsupported upstream, see section 7.
- `supabase db push --remote=<db url>` against a self-hosted Postgres: the CLI
  documents the URL form, I have not run it here.
- `gemini-token`'s `npm:@google/genai` import on `supabase/edge-runtime`.
- The `sb_publishable_...` key as the app's `SUPABASE_ANON_KEY`.
- Per-function `verify_jwt` on self-hosted is an open upstream pull request,
  not a shipped feature, which is why section 6 uses the global switch.

## 13. Sources

- Self-hosting with Docker: https://supabase.com/docs/guides/self-hosting/docker
- Self-hosted functions: https://supabase.com/docs/guides/self-hosting/self-hosted-functions
- Self-hosted OAuth: https://supabase.com/docs/guides/self-hosting/self-hosted-oauth
- CLI `db push`: https://supabase.com/docs/reference/cli/supabase-db-push
- `docker/docker-compose.yml`, `docker/.env.example`,
  `docker/volumes/functions/main/index.ts` on
  https://github.com/supabase/supabase
