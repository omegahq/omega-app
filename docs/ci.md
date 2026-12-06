# CI: releases and GitHub Pages

Two workflows, deliberately separate:

| File | Trigger | What it does |
| --- | --- | --- |
| `.github/workflows/release.yml` | push to `prod` | builds the release APK and the web bundle, attaches both to a GitHub Release tagged `prod-<short sha>` |
| `.github/workflows/pages.yml` | push to `prod` | builds the web bundle and publishes it to GitHub Pages |

Both also have a manual **Run workflow** button.

## What you have to do once, in the repo settings

1. **Create the `prod` branch.** Neither workflow runs on any other branch, so nothing fires until it exists.
2. **Add the Supabase build values.** Settings > Secrets and variables > Actions, then either a Variable or a Secret (the workflow reads a Variable first, then a Secret) for each of:
   - `SUPABASE_URL`
   - `SUPABASE_ANON_KEY`

   Without them the build still succeeds, but the app starts in local mode with no backend, and the run shows a warning. The app reads these at compile time through `--dart-define` (`lib/core/config/env.dart`), so they have to be present at build time, not at runtime.
3. **Turn on Pages.** Settings > Pages > Build and deployment > Source: **GitHub Actions**. This is the step that most often gets missed; until it is set, `deploy-pages` fails with "Get Pages site failed".
4. **Check the repo visibility.** GitHub Pages on a private repo needs a paid plan (Pro, Team or Enterprise). On the free plan the repo has to be public, and a public repo means the source is public.
5. **Add the site to the Supabase redirect allow list.** Authentication > URL Configuration > Redirect URLs. The web build sends `Uri.base.origin` as the redirect (`lib/features/auth/data/auth_repository.dart`), which for a project page is `https://<owner>.github.io` with no repo path. Add `https://<owner>.github.io/**`.

## Decisions taken in these workflows

- **Base href.** A project page is served from `https://<owner>.github.io/<repo>/`, so the web build uses `--base-href "/<repo>/"`, derived from the repository name at build time. If you put a custom domain in front of Pages, set the repository variable `WEB_BASE_HREF` to `/` and the workflows use that instead. Without a matching base href every asset 404s and the page stays blank.
- **Release tagging.** One release per commit, tagged `prod-<short sha>`, titled `Omega prod <short sha>`, with the commit list since the previous `prod-*` tag. A re-run of the same commit replaces the assets on that release instead of creating a second one. If you would rather have version numbers, the tag line in `release.yml` is the one to change; note that `version:` in `pubspec.yaml` is still `0.1.0+1`, so version tags would collide until that is bumped per release.
- **APK signing.** `android/app/build.gradle.kts` signs release builds with the Flutter debug keystore. The CI APK therefore installs on any device but cannot go to Play. Adding a real keystore means adding `android/key.properties` from a secret and changing that block; not done here.
- **APK flavour.** One universal `app-release.apk`, not per-ABI splits, so a single file works on any phone. It is bigger than split builds.
- **Build number.** The APK's version code comes from `--build-number "$GITHUB_RUN_NUMBER"`, so each release is installable over the previous one. The `version:` name in `pubspec.yaml` is not touched.
- **Artifacts.** The raw build is kept as a workflow artifact for 14 days; the release assets are permanent. Release assets are what to download.
- **SPA fallback.** `pages.yml` copies `index.html` to `404.html`. The app uses go_router's default hash routing (there is no `usePathUrlStrategy()` call), so every route lives at `/<repo>/#/...` and is served from the same file; the fallback is insurance only, and a deep link would only resolve properly if path routing were turned on later.

## Things that can bite

- **`pubspec.lock` is not committed** (it is in `.gitignore`). CI runs `flutter pub get` and resolves fresh versions on every run, so a new release of a dependency can change or break a build with no commit in the repo. For an app, committing the lock file is the normal choice; say the word and that becomes a small patch.
- **Flutter version is pinned** to `3.50.1` in both workflows, matching `.metadata` (`ae9b586f`). Bump it together with the local SDK or builds will differ from what you test.
- **The Supabase anon key is compiled into the web JavaScript** and is readable by anyone who opens the site. That is how Supabase anon keys work; it is not a leak, but it means Row Level Security has to be on for every table. Never put the `service_role` key in these variables.
- **Android SDK on the runner.** `ubuntu-latest` ships an Android SDK and JDK 17 is set up by the workflow. If a future runner image drops the SDK, the fix is adding `android-actions/setup-android@v3` before the build step.
- **Not verified here.** These workflows were written and syntax-checked, not executed on a GitHub runner. The first push to `prod` is the real test; expect to fix one or two small things (usually the Pages source setting or a missing secret).
