# Builds the Flutter web app and serves it as static files.
#
# Stage 1 compiles build/web with the Flutter SDK. Stage 2 is a Caddy server
# that serves the result with an index.html fallback, so a refresh on a
# client-side route (/settings, /login, ...) returns the app instead of a 404.
# The proxy (docker/Caddyfile) forwards everything that is not /services/* or
# /supabase/* here, so the app, the AI services and Supabase share one origin
# and the browser makes no cross-origin call to any of them.
#
# Build arguments, set from .env by docker-compose.yml. Each value is the first
# non-empty one from its chain, resolved in the RUN below:
#   SUPABASE_URL       WEB_SUPABASE_URL, then SUPABASE_URL, then
#                      SUPABASE_PUBLIC_URL. The URL the browser uses to reach
#                      Supabase, normally this stack's proxy origin plus
#                      /supabase.
#   SUPABASE_ANON_KEY  WEB_SUPABASE_ANON_KEY, then SUPABASE_ANON_KEY, then
#                      ANON_KEY. Never the service role key.
# With both empty the app builds in local mode: simulated auth, data in the
# browser's own storage, no backend. A bare `docker build` produces that.
#
# The SDK image is a build argument so a build can be pinned:
#   FLUTTER_IMAGE=ghcr.io/cirruslabs/flutter:3.44.0
ARG FLUTTER_IMAGE=ghcr.io/cirruslabs/flutter:stable

FROM ${FLUTTER_IMAGE} AS build
WORKDIR /src

# Dependencies first, so editing lib/ does not re-run pub get.
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

COPY . .

ARG SUPABASE_URL=
ARG SUPABASE_URL_FALLBACK=
ARG SUPABASE_ANON_KEY=
ARG SUPABASE_ANON_KEY_FALLBACK=
# Resolved here rather than in compose so the chain can be three deep without
# relying on nested ${A:-${B}} interpolation in the compose file.
# --no-wasm-dry-run: the default JS build does not need the wasm compatibility
# check, and skipping it roughly halves the build time.
RUN set -eu; \
    url="${SUPABASE_URL:-${SUPABASE_URL_FALLBACK}}"; \
    anon="${SUPABASE_ANON_KEY:-${SUPABASE_ANON_KEY_FALLBACK}}"; \
    if [ -n "$url" ]; then \
      echo "web build: Supabase URL is $url"; \
    else \
      echo "web build: no Supabase URL, building in local mode"; \
    fi; \
    flutter build web --release --no-wasm-dry-run \
      --dart-define=SUPABASE_URL="$url" \
      --dart-define=SUPABASE_ANON_KEY="$anon"

FROM caddy:2.11.9-alpine
COPY docker/web.Caddyfile /etc/caddy/Caddyfile
COPY --from=build /src/build/web /srv
