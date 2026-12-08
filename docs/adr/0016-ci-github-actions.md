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
  4. **Build:** a debug APK.
- **`release.yml`** runs on tag `v*`. It builds a release AAB signed from GitHub secrets and runs a 16 KB alignment check (ADR 0002).
- Dependency report: `dart pub outdated` is uploaded as an artifact.
- Concurrency groups cancel superseded runs.

## Consequences
- Signing secrets live only in GitHub Actions secrets, which the human adds. Claude never handles them.
- Patrol E2E needs an emulator. It runs as a manual (`workflow_dispatch`) job, not on every PR.

## Alternatives considered
- Codemagic or Bitrise: their free tiers are smaller, and they are another vendor.

## Sources
- docs/SPEC.md §16
