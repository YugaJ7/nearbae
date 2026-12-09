# 0009. API hosting: Render free web service and the cold-start strategy

- **Status:** Accepted
- **Date:** 2026-12-08

## Context
- A free Render web service **spins down after 15 minutes** without inbound traffic. HTTP requests and WebSocket messages count as traffic. **Spin-up takes about 1 minute.**
- 750 free instance hours per workspace per month.
- Outbound SMTP is blocked. There are no persistent disks and no one-off jobs. Sockets close when the instance is replaced.
- Whether **Docker** works on the free tier is **not stated** on the free-tier page; the docs have a Docker deploys section.

## Decision
- Deploy `apps/server` as **one** free Render web service defined in `render.yaml`.
  - Prefer a **multi-stage Docker** image (SPEC §6.2).
  - If Render refuses Docker on the free plan, fall back to the **native Node runtime**: build `pnpm --filter server build`, start `node dist/main.js`. Both are kept in the repo.
- `GET /health` has no auth and no database access. The human sets up cron-job.org to ping it every 10 minutes. One always-on instance fits within the 750 hours.
- The app handles cold starts:
  - `ServerStatusCubit` shows a non-blocking "Connecting to Nearbae…" banner plus skeletons.
  - Dio retries with exponential backoff for up to about 60 seconds.
- Scheduled jobs stay in the in-process scheduler backed by the Mongo `jobs` collection. They are rescheduled on boot and are idempotent, because the instance can restart at any time.
- No email is sent from the server; Firebase Auth sends the sign-in emails.

## Consequences
- Jobs can fire up to about 1 minute late after a cold start. That is acceptable for reminders. The 60-second request expiry is computed from `expiresAt`, not from timers.
- One instance means in-memory throttling and Socket.IO rooms need no adapter.

## Alternatives considered
- Fly.io / Railway: no comparable ₹0 tier.
- Cloud Run: needs billing enabled.
- Firebase Functions: needs the Blaze plan.

## Amendment (2026-12-09, Phase 1)
- **`/health` never queries the database.** `db` is read from Mongoose `connection.readyState` (`1` → `up`, else `down`); the endpoint answers `200` even when `db` is `down`, so a slow Atlas never makes Render restart a healthy process. `503 SERVICE_UNAVAILABLE` is returned only while the process is shutting down gracefully. `openapi.yaml` was changed to match.
- **Region:** Render has no India region; the service runs in **Singapore** (closest to Atlas Mumbai, about 40 ms extra per query).

## Sources
- https://render.com/docs/free
- https://render.com/docs/websocket
