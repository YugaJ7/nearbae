# Nearbae Server

NestJS 12 REST API for Nearbae (Node 26, TypeScript 6.0.3 strict, MongoDB via Mongoose 9).
Contract: [`docs/api/openapi.yaml`](../../docs/api/openapi.yaml). Decisions: [`docs/adr/`](../../docs/adr/).

## Setup (under 15 minutes)

1. Install **Node 26** (`nvm use` reads `.nvmrc`) and **pnpm 12.26.0** (`npm i -g pnpm@12.26.0`;
   Node 26 no longer bundles Corepack).
2. From the repo root: `pnpm install`.
3. `cp apps/server/.env.example apps/server/.env` and fill it in. The file is git-ignored — never
   commit it and never paste its values in chat. For local work set `NODE_ENV=development`,
   `LOG_LEVEL=debug` and, if you need them, `APP_CHECK_ENFORCE=false` / `ENABLE_DEV_ROUTES=true`
   (only allowed in development/test and never on Render — see ADR 0025).
   `MONGODB_URI` can point at Atlas or a local `mongod`.
4. `pnpm --filter @nearbae/server start:dev` → `http://localhost:3000/health`,
   `http://localhost:3000/v1/app/config`, Swagger UI at `http://localhost:3000/docs`
   (served whenever `NODE_ENV` is not `production`).

The server validates its environment at boot (`src/config/env.validation.ts`) and refuses to start
on a missing/invalid key or an unsafe switch; the error lists the offending keys, never values.

## Scripts (run from the repo root with `pnpm --filter @nearbae/server <script>`)

| Script | What it does |
|---|---|
| `build` | `nest build` → `dist/` |
| `start` / `start:dev` | Run from source (`start:dev` watches) |
| `start:prod` | `node dist/main.js` |
| `lint` | ESLint (typescript-eslint `strictTypeChecked` + Prettier), zero warnings allowed |
| `format` | Prettier write over `src/` and `test/` |
| `test` | Unit tests (`src/**/*.spec.ts`) |
| `test:e2e` | End-to-end tests (`test/**/*.e2e-spec.ts`) against an in-memory MongoDB |
| `test:cov` | Unit tests with coverage |
| `admin` | The admin tool, see below |
| `openapi:generate-client` | Regenerates the Dart client (`melos run codegen:api`) |

### Tests and MongoDB

- E2E tests start one `mongodb-memory-server` instance per run (`test/support/global-setup.ts`) and
  boot the real `AppModule` with the production HTTP setup (`configureApp`). The first run downloads
  the MongoDB binary (~90 MB) into the user cache; later runs are offline.
- Under Jest (`NODE_ENV=test`) the local `.env` is **ignored**; tests use the fake values in
  `test/support/test-env.ts`.
- Jest runs with `--experimental-vm-modules`, which lets it `require()` the ESM-only NestJS 12
  packages from this CommonJS project.
- `docs/api/openapi.yaml`'s `ErrorCode` enum is checked against `src/common/errors/error-code.ts`.

## What is in place (Phase 1–3)

- `GET /health` — liveness, no auth, no DB query, not throttled; `db` from the Mongoose
  `readyState`; 503 `SERVICE_UNAVAILABLE` only during graceful shutdown (ADR 0009).
- `GET /v1/app/config` — static app configuration (`src/app-config/`).
- Cross-cutting: pino JSON logs (pretty only in development), `X-Request-Id` accepted/generated and
  echoed, credential headers redacted, no IPs/query strings logged; error envelope
  `{ error: { code, message, details } }`; global `ValidationPipe` (whitelist + forbid unknown);
  helmet; CORS from `CORS_ORIGINS`; `trust proxy = 1`; per-IP throttling 120/min (ADR 0025).
- **Phase 3 routes (`src/circles/`, `src/admin/`, `src/me/`, `src/session/`):**
  - `POST /v1/auth/session` — also auto-joins matching verified email domains (`autoJoinedCircleIds`, ADR 0030 #7).
  - `PUT /v1/me/settings` — replace notification, privacy (`womenOnlyRadar`, `verifiedOnly`) and theme settings.
  - `GET /v1/circles` — search circles (`query`, `near`, `limit`).
  - `POST /v1/circles` — create a circle (max 3 per user per 24 h; `emailDomains` not accepted).
  - `GET /v1/circles/mine` — list caller's verified circles.
  - `POST /v1/circles/join-by-email` — auto-join circles matching caller's verified institutional email domain.
  - `GET /v1/circle-invites/:code` — preview a circle from an 8-char Crockford base32 invite code.
  - `POST /v1/circles/:circleId/join` — join a circle with its invite code (10 failures/hour lockout).
  - `DELETE /v1/circles/:circleId/membership` — leave a circle.
  - `GET /v1/circles/:circleId/invite-link` — get shareable `https://nearbae-in.web.app/join/<CODE>` link.
  - `PATCH /v1/admin/circles/:circleId` — set a circle's verified `emailDomains` (rejects webmail; requires `admin` claim **and** UID listed in env `ADMIN_UIDS`, ADR 0024/0025).

- **Phase 9 routes (`src/safety/`, `src/account/`, `src/admin/`, ADR 0036):**
  - `DELETE /v1/me` — delete the account; also open to suspended users and outdated apps.
  - `GET /v1/blocks`, `POST /v1/blocks`, `DELETE /v1/blocks/:userId` — list, block, unblock.
  - `POST /v1/reports` — report a person; `alsoBlock` blocks them too.
  - `GET /v1/admin/reports`, `PATCH /v1/admin/reports/:reportId` — report queue and decisions.
  - `POST /v1/admin/users/:userId/suspend`, `POST /v1/admin/users/:userId/reinstate`.
  - `POST /v1/admin/users/delete` — delete an account by its email address.
  - `AccountSweeper` finishes interrupted deletions, purges accounts deleted 6 days ago and drops old
    report evidence (1 minute after a start, then every 10 minutes).

### Environment note: `ADMIN_UIDS`

- `ADMIN_UIDS` is a comma-separated list of Firebase UIDs allowed to call `/v1/admin/*` routes.
  The caller's token must carry the `admin: true` custom claim **and** their UID must appear in
  `ADMIN_UIDS` (`src/admin/admin.guard.ts`, ADR 0025 #3).

### Admin tool

Handles reports and deletion requests against the live server from your own computer (ADR 0037). It changes real
accounts.

```
pnpm --filter @nearbae/server admin reports [open|actioned|dismissed]
pnpm --filter @nearbae/server admin resolve <reportId> dismissed [note]
pnpm --filter @nearbae/server admin resolve <reportId> actioned <warned|suspended|deleted> [note]
pnpm --filter @nearbae/server admin suspend <userId> <reason>
pnpm --filter @nearbae/server admin reinstate <userId>
pnpm --filter @nearbae/server admin delete-user <email>
```

To act on a report, run `suspend` with the user ID shown under "About" first, then `resolve`: closing a report can make
a hidden person visible again. `delete-user` is for people who asked by email to be deleted.

One-time setup:

1. Sign in to the app once with the account that should be the admin.
2. Copy its **User UID** from Firebase console → Authentication → Users.
3. Put the UID first in `ADMIN_UIDS`, both in Render → Environment and in `apps/server/.env`.
4. Put the service account in `FIREBASE_SERVICE_ACCOUNT_BASE64` in `apps/server/.env`, and make sure
   `apps/mobile/android/app/google-services.json` exists. Both files are git-ignored.
5. Run `admin reports`. The free server needs about a minute to wake up.

## Deploy (Render, ADR 0009)

- `render.yaml` (repo root) defines the free web service `nearbae-api` in Singapore, built from
  `apps/server/Dockerfile` with the **repo root** as build context
  (`docker build -f apps/server/Dockerfile .`). The root `.dockerignore` allowlists only the
  workspace manifests and `apps/server` (never `.env`).
- The image installs the server's slice of the workspace, builds, prunes with
  `pnpm deploy --prod`, and runs `node dist/main.js` as the non-root `node` user. Render injects
  `PORT`.
- Secrets (`MONGODB_URI`, `CORS_ORIGINS`, `FIREBASE_SERVICE_ACCOUNT_BASE64`, `ADMIN_UIDS`) are
  `sync: false`: enter them in the Render dashboard → service → Environment.
- If Render refuses Docker on the free plan, use the native Node fallback documented at the bottom
  of `render.yaml`.
- Keep-alive: point cron-job.org at `GET /health` every 10 minutes.
