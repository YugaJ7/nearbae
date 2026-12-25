# Nearbae

Nearbae helps neighbours in hostels, PGs, shared flats, and apartment societies pool quick-commerce orders within 50–500 m to split delivery and small-cart fees. Users post what they need, scan nearby (auto-widening 50 → 100 → 200 → 500 m every 20 s when nobody is visible), connect in a temporary group chat, coordinate who hosts the order, pay the host via UPI, and hand over items at a public meeting point; once everyone marks received, the group is deleted at once and a rating prompt follows. (Circles and scheduled order runs are switched off in v1 and planned for v2.)

**Status:** Phase 10 — polish and release (ADR 0037): analytics without personal data, list, tab and match animations, screen-reader fixes, key screens checked at three phone sizes, an admin tool, and the Google Play texts and screenshots. Next: the closed test on Google Play.

## Repository layout

```
nearbae/
├─ apps/
│  ├─ mobile/                 # Flutter 3.50 app (package:material_ui, com.nearbae.app)
│  └─ server/                 # NestJS 12 API (Node 26, TypeScript 6, MongoDB)
├─ packages/
│  ├─ design_system/          # Tokens → atoms → molecules → organisms → templates
│  │  └─ widgetbook/          # Widgetbook component catalog
│  └─ api_client/             # Dart client GENERATED from docs/api/openapi.yaml
├─ web/                       # Firebase Hosting site (nearbae-in.web.app)
├─ brand/                     # Logo and icon source assets
├─ design/                    # Figma PNG exports
├─ docs/                      # SPEC.md, ADRs, OpenAPI, design-map.md, tooling.md
├─ .github/workflows/         # ci.yml and release.yml
├─ pubspec.yaml               # Melos 8 / Dart pub workspace
├─ pnpm-workspace.yaml        # pnpm 12 workspace (apps/server, web)
└─ render.yaml                # Render Blueprint for nearbae-api
```

## Getting started

**Prerequisites:** Flutter 3.50.2 (the exact version CI pins, because generated files are checked for drift), Node 26, pnpm 12, Melos 8 (`dart pub global activate melos 8.10.2`).

```bash
melos bootstrap
pnpm install
```

## Common commands

```bash
melos bootstrap                              # Bootstrap Dart/Flutter workspace
melos run analyze                            # Static analysis (very_good_analysis, zero warnings)
melos run test                               # Unit + widget + local platform golden tests
melos run test:ci                            # Same, CI goldens only (what GitHub Actions runs)
melos run codegen:api                        # swagger_parser + build_runner → packages/api_client
melos run codegen                            # build_runner (freezed/json/injectable/router) + gen-l10n
melos run goldens:update                     # Regenerate Alchemist goldens
pnpm install                                 # Install server & web workspace dependencies
pnpm -r lint && pnpm -r test                 # ESLint/Prettier + Jest/Supertest
pnpm --filter @nearbae/server openapi:generate-client  # Regenerate Dart API client
npx @redocly/cli lint docs/api/openapi.yaml  # Lint OpenAPI contract
pnpm --filter @nearbae/web build             # Build web/public/ for Firebase Hosting
python apps/mobile/tool/gen_launcher_icons.py  # Launcher + notification icons from brand/
```

## Environments & secrets

- One Firebase project (`nearbae-in`), one Android app (`com.nearbae.app`), no flavors (ADR 0014).
- Secrets are never committed — only `*.example` templates live in git:
  - `apps/server/.env.example` → copy to git-ignored `apps/server/.env`
  - `apps/mobile/config/local.example.json` → copy to git-ignored `apps/mobile/config/local.json`
  - `apps/mobile/config/release.example.json` → git-ignored `apps/mobile/config/release.json`
  - `apps/mobile/android/app/google-services.json` (git-ignored, downloaded from Firebase)
- **GitHub Actions secrets:**
  - `ci.yml` & `release.yml`: `GOOGLE_SERVICES_JSON_BASE64`
  - `release.yml` only: `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`, `RELEASE_CONFIG_JSON_BASE64`

## Seed data and dev menu

1. In your local `apps/server/.env`, set `ENABLE_DEV_ROUTES=true` and add your Firebase UID to `ADMIN_UIDS`. (The server refuses to start with `ENABLE_DEV_ROUTES=true` in production or when `RENDER` is set.)
2. Start the local server and run the mobile app in **debug** or **profile** mode (the dev menu is compiled out of release builds).
3. On **Home**, **long-press the title** to open the dev menu (debug and profile builds only; it moves to Settings → version once Settings exists).
4. Use the dev menu to inspect every Nearby state, set a location override, check the API URL and socket status, or tap the seed button.
5. `POST /v1/dev/seed` creates fake users and live intents around a point, and `DELETE /v1/dev/seed` removes all seed data. Both endpoints require a staff admin (`admin` claim and UID in `ADMIN_UIDS`).

Passing `autoRespond` to `POST /v1/dev/seed` makes seeded users automatically accept or decline incoming requests after a random delay between `minDelayS` and `maxDelayS` according to `acceptRatio`. The `autoRespond` configuration is held in memory and cleared by `DELETE /v1/dev/seed`. Since Phase 6 the app can leave (before ordering) and close (`host_needed`) groups; the dev-only `POST /v1/dev/groups/{groupId}/close` route (same guard as `/v1/dev/seed`) still closes any group directly so matched users can post again.

## Push notifications (local)

1. Set `FIREBASE_SERVICE_ACCOUNT_BASE64` in your git-ignored `apps/server/.env` (base64-encoded Firebase service account JSON; never commit or paste secret values).
2. In the Firebase console for `nearbae-in`, ensure the **Cloud Messaging API (V1)** is enabled.
3. Run your local MongoDB instance as a replica set because accepting a request uses a multi-document transaction (MongoDB Atlas already is; locally, e.g. `mongod --replSet rs0` then `rs.initiate()`).
4. On Android 13+, the app requests notification permission right after onboarding completes (and once on next launch for users who already finished onboarding).
5. On physical test phones, disable battery optimisation for Nearbae so background FCM pushes are not delayed or suppressed.

## Releasing

Releases are made by hand from GitHub (ADR 0027):

1. Merge everything for the release into `main`.
2. Actions → **release** → **Run workflow** → branch `main` → enter the version, for example `0.1.0`.
3. Approve the `release` environment when GitHub asks.

The workflow builds the signed APK, then creates tag `v0.1.0` and a GitHub Release with the APK attached and notes from the merged PRs. `0.x` versions are marked **Pre-release**; `1.0.0` and later are **Latest** (stable).

**When:** no releases until all phases are built (Phase 7 moved to v2, ADR 0035). `0.1.0` is the first closed-test build in Phase 10, then `0.2.0`, `0.3.0`, … for each later one, `0.x.1` for fixes in between, and `1.0.0` when the app is live on Play. `/phase-report` reminds you when a release is due.

## Live

- **API health:** <https://nearbae-api.onrender.com/health> (Render free tier; cold start ~1 min)
- **Web:** <https://nearbae-in.web.app>

## Documentation

- [Build Specification](docs/SPEC.md)
- [Architecture Decision Records](docs/adr/README.md)
- [Architecture](docs/architecture.md)
- [Tooling](docs/tooling.md)
- [Google Play data safety](docs/play-data-safety.md) and [store listing](docs/play-store-listing.md)
- [Admin tool](apps/server/README.md#admin-tool)

---

Nearbae is not affiliated with any delivery platform.
