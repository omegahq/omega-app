# CI: releases and GitHub Pages

- Source: https://github.com/omegahq/omega-app
- Hosted web build: https://omegahq.github.io/omega-app/

Two workflows, deliberately separate:

| File | Trigger | What it does |
| --- | --- | --- |
| `.github/workflows/release.yml` | push to `prod` | builds the release APK and the web bundle, attaches both to a GitHub Release tagged `prod-<short sha>` |
| `.github/workflows/pages.yml` | push to `prod` | builds the web bundle and publishes it to GitHub Pages |

Both also have a manual **Run workflow** button.

## One-time setup

1. **Create the `prod` branch.** Neither workflow runs on any other branch.
2. **Add the Supabase build values.** Settings > Secrets and variables >
   Actions, then a Variable or a Secret (the workflow reads a Variable first,
   then a Secret) for each of:
   - `SUPABASE_URL`
   - `SUPABASE_ANON_KEY`

   The app reads them at compile time through `--dart-define`
   (`lib/core/config/env.dart`). Without them the build still succeeds, the app
   starts in local mode with no backend, and the run prints a warning.
3. **Turn on Pages.** Settings > Pages > Build and deployment > Source:
   **GitHub Actions**. Until this is set, `deploy-pages` fails with "Get Pages
   site failed".
4. **Repo visibility.** Pages on a private repo needs a paid plan (Pro, Team or
   Enterprise). On the free plan the repo is public, so the source is public.
5. **Allow the site in Supabase Auth.** Authentication > URL Configuration >
   Redirect URLs, add:

   ```
   https://omegahq.github.io/omega-app/**
   ```

   The wildcard is required and the path is part of it: the web build sends its
   own page as the return URL, path kept (`webReturnUrl` in
   `lib/features/auth/data/auth_repository.dart`), for Google sign-in, email
   confirmation and password recovery. Add `http://localhost:3000/**` as well
   if you run a local web build.

## Decisions behind the workflows

- **Base href.** A project page is served from
  `https://<owner>.github.io/<repo>/`, so the web build uses
  `--base-href "/<repo>/"`, which is `/omega-app/` for this repo. With a custom
  domain in front of Pages, set the repository variable `WEB_BASE_HREF` to `/`
  and both workflows use that instead. A base href that does not match the
  serving path leaves a blank page with 404s on every asset.
- **Routing.** go_router runs on its default hash strategy (there is no
  `usePathUrlStrategy()` call), so every route is served from `index.html` at
  `/omega-app/#/...` and no SPA fallback file is needed.
- **Release tagging.** One release per commit, tagged `prod-<short sha>`,
  titled `Omega prod <short sha>`, body listing the commits since the previous
  `prod-*` tag. A re-run of the same commit replaces the assets on that release
  instead of creating a second one. Version tags would collide while
  `pubspec.yaml` stays at `0.1.0+1`; the tag line in `release.yml` is the one
  to change if you move to semver.
- **Stable APK link.** Every release also carries a copy of the APK named
  `omega-latest.apk`, so one URL always resolves to the newest `prod` build:
  `https://github.com/omegahq/omega-app/releases/latest/download/omega-latest.apk`.
  GitHub's "latest release" is the most recent one that is not a draft or a
  prerelease, so the link moves to each new `prod-<sha>` release on its own. It
  is the same bytes as `omega-<sha>.apk`, uploaded under a second name.
- **APK signing.** `android/app/build.gradle.kts` signs release builds with the
  Flutter debug keystore, so the CI APK installs on any device and cannot be
  uploaded to Play. A real keystore means adding `android/key.properties` from
  a secret and pointing the `release` block at it.
- **APK flavour.** One universal `app-release.apk`, not per-ABI splits, so a
  single file works on any phone.
- **Build number.** The APK version code comes from
  `--build-number "$GITHUB_RUN_NUMBER"`, so each release installs over the
  previous one. `version:` in `pubspec.yaml` is not touched.
- **Artifacts.** The raw build is kept as a workflow artifact for 14 days; the
  release assets are permanent and are what to download.
- **Dependencies.** `pubspec.lock` is committed, so `flutter pub get` in CI
  resolves the same versions as a local checkout.
- **Flutter version.** Pinned to `3.50.1` in both workflows, matching
  `.metadata` (`ae9b586f`). Bump both together.

## Things that can bite

- **The Supabase anon key is compiled into the web JavaScript** and readable by
  anyone who opens the site. That is how anon keys work; it means Row Level
  Security has to be on for every table. Never put the `service_role` key in
  these variables.
- **Android SDK on the runner.** `ubuntu-latest` ships an Android SDK and the
  workflow sets up JDK 17. If a future runner image drops the SDK, add
  `android-actions/setup-android@v3` before the build step.
