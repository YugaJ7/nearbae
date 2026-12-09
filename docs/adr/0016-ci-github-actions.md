# 0016. CI: GitHub Actions

- **Status:** Accepted
- **Date:** 2026-12-08

## Context
SPEC §2 and §16 call for a public repo, so Actions minutes are free. The checks are format, analyze or lint, tests and goldens, an OpenAPI→client diff, the l10n check, and a debug APK build. A `v*` tag produces a signed AAB.

## Decision
- **`ci.yml`** runs on every PR to `main`, with these jobs:
  1. **Dart:** Flutter 3.50.x. `melos bootstrap`, `dart format --set-exit-if-changed`, `melos run analyze` (zero warnings), `melos run test` (with goldens), `flutter gen-l10n` plus a git diff check, and a check for string literals in `Text(...)`.
  2. **Server:** Node 26 and pnpm 12. `pnpm -r lint`, `pnpm -r test`, and `pnpm audit --prod`.
  3. **Contract:** Redocly lint of `docs/api/openapi.yaml`. Regenerate `packages/api_client` with swagger_parser and check the diff.
  4. **Build:** a release-mode APK, signed with the debug key (see the amendment below).
- **`release.yml`** runs on tag `v*`. It builds a release AAB signed from GitHub secrets and runs a 16 KB alignment check (ADR 0002). *Superseded by ADR 0027: a manual button now creates the tag and a GitHub Release with the APK.*
- Dependency report: `dart pub outdated` is uploaded as an artifact.
- Concurrency groups cancel superseded runs.

## Consequences
- Signing secrets live only in GitHub Actions secrets, which the human adds. Claude never handles them.
- Patrol E2E needs an emulator. It runs as a manual (`workflow_dispatch`) job, not on every PR.

## Alternatives considered
- Codemagic or Bitrise: their free tiers are smaller, and they are another vendor.

## Sources
- docs/SPEC.md §16

## Amendment (2026-12-09, Phase 1)
- **Release APK instead of debug APK (human request).** The PR build job (`android-release`) now builds `flutter build apk --release` with `config/release.example.json`, which points at the public Render URL. A release build also runs R8 shrinking and AOT compilation, which a debug build skips. PRs have no upload keystore, so `android/app/build.gradle.kts` signs the APK with the debug key. The artifact (`nearbae-release-apk-debug-signed`) is for installing on a test phone, never for Play. Play builds still come only from `release.yml` on `v*` tags. The job no longer waits for the Dart job, so a failing Dart check no longer hides the Android result.
- **Exact Flutter version.** `ci.yml` pins Flutter once, in `env.FLUTTER_VERSION` (3.50.2), and `release.yml` uses the same version. It must equal the local toolchain. Committed generated files (`apps/mobile/lib/l10n/gen`, `packages/api_client/lib/src`) are checked for drift, and another Flutter or Dart patch release can generate different output: CI on 3.50.1 failed the l10n check against files generated with 3.50.2. Upgrade Flutter locally and in both workflows in the same PR.
- **CI goldens tolerate anti-aliasing noise only.** The same CI golden rendered on Windows and on the Linux runner differed on 0.08 % of its pixels by at most 10/255 (curved icon strokes, shapes at fractional positions). `packages/design_system/test/helpers/nb_golden_comparator.dart` passes a CI golden when every differing pixel is within 24/255 per channel and at most 0.5 % of pixels differ; anything else fails. Alchemist's built-in `diffThreshold` was rejected because it only counts pixels: a visible 36-pixel change kept the same 0.08 % and would have passed. Failure images are uploaded as the `dart-test-failures` artifact.
- **Java 21 for Android builds.** Both workflows set up Temurin 21, the same major version as Android Studio's bundled JBR. With Java 17, AGP 9.3's release lint (`lintVitalAnalyzeRelease`) crashed with `NoSuchMethodError: List.removeLast()`, a Java 21 API. The app still compiles to Java 17 bytecode (`build.gradle.kts`).
- **Dependabot PRs** get no Actions secrets, so `GOOGLE_SERVICES_JSON_BASE64` must also be added as a Dependabot secret for the APK job to run on them.
