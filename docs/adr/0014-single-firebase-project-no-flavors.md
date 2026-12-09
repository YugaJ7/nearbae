# 0014. A single Firebase project and app, no dev/prod flavors

- **Status:** Accepted
- **Date:** 2026-12-08
- **Overrides:** SPEC §2 ("2 projects: nearbae-dev and nearbae-prod", dev application ID `com.nearbae.app.dev`), SPEC §17 (env table), SPEC §18 ("dev flavor only")

## Context
The project owner decided on **no flavorization**: one Firebase project and one Android app, run only in Flutter's build modes (debug, profile and release). This keeps setup to ₹0, needs a single `google-services.json`, and keeps one Hosting / Auth / FCM configuration.

## Decision
- **Application ID:** `com.nearbae.app` only. **One Firebase project.** Its project ID is **`nearbae-in`** (given by the human, 2026-12-08), so `nearbae-in.web.app` is also the default Hosting site.
- **App config:** `--dart-define-from-file` with `apps/mobile/config/local.json` (git-ignored; `local.example.json` is committed).
  - Keys: `API_BASE_URL`, `SOCKET_URL`, `WEB_BASE_URL`, `FIREBASE_AUTH_DOMAIN`, `GOOGLE_SERVER_CLIENT_ID`, `ENABLE_DEV_TOOLS`.
  - There is **no `FLAVOR`** key.
  - Release builds use `config/release.json`, which also comes from a `.example` file.
- **Dev tools** (hidden Dev menu, location override, API URL switch) are available only when **`kDebugMode && ENABLE_DEV_TOOLS`**. They are tree-shaken from release.
- **Server environment:** the same code runs locally and on Render.
  - `ENABLE_DEV_ROUTES` (`/v1/dev/*`, seeding) is `false` on Render unless explicitly turned on for a test window.
  - Swagger UI is only on when `NODE_ENV !== 'production'`.
- **App Check:** the debug provider in debug builds and Play Integrity in profile/release (ADR 0008). Debug tokens are registered per device.
- **Seed data:** seeding is allowed only when `ENABLE_DEV_ROUTES=true`. Every seeded document is tagged `seed: true` and can be removed with `DELETE /v1/dev/seed`.
- Local development can point at a separate local MongoDB, or at a separate database name on the same cluster.

**Note (2026-12-09):** the committed templates are `apps/mobile/config/local.example.json` and `release.example.json` (the Phase 0 `app.example.json` was renamed). The local API URL is `http://localhost:3000`, reached from a USB phone with `adb reverse tcp:3000 tcp:3000` (or `10.0.2.2` from the emulator).

## Consequences
- Test users and real users share one Firebase Auth and FCM project. Seeding on the live API must be deliberate and must clean up after itself.
- A single `google-services.json` is kept out of the public repo (SPEC §17).
- Fewer moving parts in CI and Play Console. One SHA set (debug, upload and app-signing keys).

## Alternatives considered
- Two projects plus flavors (the original spec): double the console setup, and rejected by the owner.

## Sources
- Decision by the project owner, 2026-12-08 (Phase 0 Q&A)
