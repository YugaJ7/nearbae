# Nearbae — Complete Build Specification

> **Nearbae** helps people in the same hostel, PG, flat or society join each other's quick-commerce orders (Blinkit, Zepto, Swiggy Instamart, Flipkart Minutes, BigBasket, Amazon Now), so small orders cross the free-delivery limit and nobody pays the ₹30–50 fee.
>
> **Tagline:** Your ₹50 craving, without the ₹30 fee.

This document is the **single source of truth** for building Nearbae. It is written for Claude Code. Read all of it before doing anything.

---

## Table of contents

0. Working agreement (how Claude Code must work, incl. ECC tooling)
1. Product overview
2. Locked technical decisions
3. Cost constraint: near ₹0
4. Starting folder and target repository structure
5. Phase 0: system design deliverables
6. Backend specification (NestJS + MongoDB)
7. Realtime specification (Socket.IO + FCM)
8. Flutter app architecture
9. Design system (tokens, components, motion, pixel accuracy)
10. Brand assets (logo, icons, splash)
11. Signature experiences
12. Features, screens and states
13. Business rules (single list)
14. Notifications
15. Legal and compliance
16. Engineering standards
17. Environments, configuration and secrets
18. Developer tooling (seed data, mock location)
19. Analytics events
20. Roadmap (phases and acceptance criteria)
21. Human action checklist
22. Open items

---

## 0. Working agreement

### 0.1 Order of work

1. **Phase 0 = system design only.** Produce the documents in §5. No feature code. **Stop and wait for human review.**
2. After approval, build **one phase at a time** in the order of §20. Each phase is finished end to end (backend + app + tests) before the next starts.
3. **Stop at the end of every phase** with a short report: what was built, how to run it, test results, screenshots of new screens (light + dark), known issues, questions.

### 0.2 Rules

- **Never guess product behaviour.** If this spec does not answer a question, ask. Record answers as ADRs in `docs/adr/`.
- **Verify, don't assume, current APIs.** Before using any package, check its latest stable version and current API on pub.dev / npm / official docs. Several APIs used here changed recently (e.g. `google_sign_in`, Firebase email-link sign-in, Android target SDK requirements). If the docs contradict this spec on an API detail, follow the docs and note it in an ADR.
- **Human actions:** when a step needs something only the human can do (create a Firebase project, add a SHA key, create an Atlas cluster, set a Render env var), stop and print a block titled `HUMAN ACTION NEEDED` with exact numbered steps. **Never ask for secrets in chat** — tell the human which git-ignored file or dashboard field to put them in.
- **No secrets in git.** Use `.env` (server) and `config/*.json` with `--dart-define-from-file` (app); commit only `*.example` files.
- **Small, focused commits** using Conventional Commits: `feat(nearby): …`, `fix(auth): …`, `chore(ci): …`.
- **Keep `CLAUDE.md` short** (≤ 150 lines): commands, architecture rules, conventions, definition of done, and a pointer to `docs/SPEC.md`. This spec stays in `docs/SPEC.md`.

### 0.3 Definition of done (every feature)

- [ ] Matches the reference PNG in `/design` at 390×844 (if the PNG exists; if not, match §9 tokens exactly and list the screen as "awaiting design reference").
- [ ] Light and dark themes both correct.
- [ ] Loading (skeleton), empty, error, offline and server-waking states implemented.
- [ ] All user-facing text in ARB files. No string literals in widgets.
- [ ] Purposeful motion added (§9.6) and disabled when the system "reduce motion" setting is on.
- [ ] Accessibility: semantic labels, 48 px minimum tap targets, contrast ≥ 4.5:1, works at 1.3× text scale without overflow.
- [ ] Tests: unit (domain + BLoC), widget (pages), golden (new design-system components and key screens); server unit + e2e for every endpoint.
- [ ] `melos run analyze`, `melos run test`, `pnpm -r lint`, `pnpm -r test` all pass with zero warnings. CI green.
- [ ] Docs updated (README, OpenAPI, realtime events, ADRs as needed).

### 0.4 Tooling: Everything Claude Code (ECC)

The human has **ECC** installed (skills, agents, commands, hooks). Use it to work faster and with higher quality. ECC changes often and names differ by install type (plugin commands are namespaced, e.g. `/ecc:plan`; manual installs use `/plan`), so:

1. **At the start of Phase 0, inventory what is actually installed** (ECC agents, skills, commands, rule packs, hooks, MCPs) and write `docs/tooling.md` mapping each workflow step below to the real names. Use only what exists; never invent a command.
2. **Rule packs:** use ECC `common` + `typescript` rules for the server. ECC has no Dart/Flutter pack, so Dart rules come from this spec, `very_good_analysis` and the project rules you create (step 5).

**Workflow mapping (use the installed equivalents):**

| Step                                 | ECC tool                                                                                   | When                                                                      |
| ------------------------------------ | ------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------- |
| Plan a phase/feature                 | `planner` agent / `/plan` (or `/ecc:plan`)                                                 | Start of every phase and every feature                                    |
| Architecture & data design           | `architect` agent, `database-reviewer` agent                                               | Phase 0; any schema change (Mongo indexes, TTLs, 2dsphere)                |
| Check library APIs before using them | `docs-lookup` agent, `search-first` skill                                                  | Before adding any package or using an unfamiliar API                      |
| Write tests first                    | `tdd-workflow` skill, `tdd-guide` agent                                                    | Domain, BLoC and server business rules (§13)                              |
| Backend conventions                  | `backend-patterns`, `coding-standards` skills; `typescript-reviewer` agent                 | Every server change                                                       |
| App conventions                      | `coding-standards` skill + project `flutter-reviewer` agent (step 5)                       | Every app change                                                          |
| Fix broken builds                    | `build-error-resolver` agent / `/build-fix`                                                | Gradle, Flutter, TS build failures                                        |
| Review                               | `code-reviewer` agent / `/code-review` (fresh context)                                     | End of every feature, before commit                                       |
| Security                             | `security-reviewer` agent / `/security-scan`, `security-review` skill                      | Phases 2 (auth), 4 (location), 5–6 (requests, payments), 9 (deletion), 10 |
| Coverage                             | `/test-coverage`                                                                           | End of every phase (targets in §16)                                       |
| E2E                                  | `e2e-testing` skill for planning; **implement with patrol** (Flutter), not browser tools   | Phases 6 and 10                                                           |
| Clean up                             | `refactor-cleaner` agent / `/refactor-clean`                                               | Phase 10 and when dead code builds up                                     |
| Docs                                 | `doc-updater` agent / `/update-docs`                                                       | End of every phase                                                        |
| Context                              | `/context-budget`; `/save-session` at the end of each phase, `/resume-session` to continue | Long sessions, phase boundaries                                           |
| Learning                             | `continuous-learning-v2` / `/learn-eval`                                                   | End of each phase: save project patterns and mistakes to avoid            |

**Speed rules:**

- **Contract first, then parallel.** Once `docs/api/openapi.yaml` and `docs/realtime-events.md` for a phase are final, build the server and the app side **in parallel using separate subagents** (one backend, one Flutter), then integrate. Run independent reviewers (code, security, database) in parallel.
- **Generate, don't hand-write:** API client from OpenAPI, freezed/json/injectable/l10n via codegen, launcher icons and splash via their packages.
- **Keep context lean:** load only the spec sections a task needs; enable only the MCPs the phase needs; save session at each phase end.
- Use git worktrees only if running truly independent features at the same time; otherwise stay on one feature branch per phase.

**Project-level Claude Code config (create in Phase 0, commit to `.claude/`):**

- `agents/flutter-reviewer.md` — reviews Dart code against §8 (architecture, BLoC conventions), §9 (tokens only, no raw colors/sizes, responsive rules, motion + reduce-motion), §8.7 (no string literals), accessibility.
- `agents/design-fidelity-checker.md` — compares screens with `/design/*.png` and golden outputs; reports spacing/color/typography mismatches against §9 tokens.
- `agents/spec-guardian.md` — checks a change against §13 business rules and §15 legal rules; flags any drift from the spec.
- `commands/phase-start.md` — reads §20 for the phase, runs planner, lists human actions, produces a task list.
- `commands/phase-report.md` — runs analyze, tests, coverage, code + security review, updates docs, saves session, prints the end-of-phase report.
- `commands/dod-check.md` — runs the §0.3 Definition of Done checklist on the current feature.
- `settings.json` hooks (only if ECC does not already provide them): format edited files (`dart format` for `.dart`, Prettier for `.ts`), and block commits containing `.env` or service-account files.

---

## 1. Product overview

### 1.1 Problem

Quick-commerce apps charge ₹30–50 in delivery and small-cart fees on orders below ₹149–199, so a ₹50 item can cost ₹100. Someone nearby is often ordering at the same moment, but there is no easy way to find them beyond your roommate.

### 1.2 Users

- Primary: 18–28-year-old students and young professionals in hostels, PGs and shared flats (Delhi NCR pilot first). Late-night use is common.
- Secondary: apartment and society residents.
- **18+ only.**

### 1.3 Core loop

1. User posts a live **intent**: "I need an item" or "I'm ordering", platform, item, amount. It stays live for 30 minutes.
2. The **Nearby radar** shows other live intents within 50 m (default) or 100 m (max), closest first.
3. User taps a person to send a **request**. The other person has **60 seconds** to accept or decline.
4. On accept, a **match** moment plays and a temporary **group chat** opens (max 4 people).
5. Group agrees who is **host**. Joiners **pay the host** (UPI link or cash). Host confirms each payment.
6. Host places the order in the official app and taps **Order placed**.
7. Items are handed over at a **public meeting point**. Everyone taps **Received**.
8. Chat becomes read-only, both sides **rate** each other, chat is deleted 48 hours later.

### 1.4 Order runs

Scheduled shared orders for a circle (e.g. "Evening snack run · 9:00 PM"). Members join with their item in advance and get a reminder 10 minutes before. At run time the run becomes a group. Runs solve the "empty radar" problem.

### 1.5 Circles

A verified group of residents: a hostel, PG, tower or society. Join by **invite code** or automatically by **college email domain** (e.g. signing in with `@abes.ac.in` verifies membership of circles linked to that domain). Circles can be **women-only**.

### 1.6 What Nearbae is not

- Not a delivery service; does not place orders inside platform apps; **never holds money**.
- Not affiliated with any quick-commerce platform. Platform names are shown as **text labels only — no platform logos**.

---

## 2. Locked technical decisions

| Area                  | Decision                                                                                                                |
| --------------------- | ----------------------------------------------------------------------------------------------------------------------- |
| App framework         | Flutter (latest stable), Dart 3                                                                                         |
| Platforms             | **Android first.** iOS later from the same codebase (code must stay iOS-compatible)                                     |
| Android               | `minSdk 31` (Android 12). `targetSdk` = the level Google Play currently requires (verify)                               |
| iOS (later)           | iOS 15+                                                                                                                 |
| Application ID        | `com.nearbae.app` (dev flavor: `com.nearbae.app.dev`)                                                                   |
| State management      | `flutter_bloc` (Bloc for flows, Cubit for simple state)                                                                 |
| App architecture      | Feature-first + clean architecture; **atomic design** in a separate `design_system` package                             |
| Backend               | Node.js (current LTS) + **NestJS** + TypeScript (strict)                                                                |
| Database              | **MongoDB Atlas M0 (free), Mumbai region**, accessed with Mongoose                                                      |
| Realtime              | Socket.IO server → `socket_io_client` in app. **Server-to-client events only; all mutations via REST**                  |
| Auth                  | **Firebase Auth**: Google Sign-In + passwordless **email link**. Apple Sign-In in the iOS phase                         |
| Push                  | Firebase Cloud Messaging                                                                                                |
| Crash/analytics       | Firebase Crashlytics + Firebase Analytics                                                                               |
| API hosting           | **Render free web service** (Docker)                                                                                    |
| Web hosting           | **Firebase Hosting** at `nearbae-in.web.app`: legal pages, account-deletion page, email-link landing, `assetlinks.json` |
| Payments              | UPI deep links + "Cash on handover". **No payment gateway**                                                             |
| Localization          | `flutter gen-l10n` with ARB. **English only** at launch; structure ready for more languages                             |
| Theme                 | System (default) / Light / Dark, switchable in Settings                                                                 |
| Firebase environments | **2 projects: `nearbae-dev` and `nearbae-prod`**                                                                        |
| Repo                  | Public GitHub monorepo, MIT licence. **Melos** (Dart, with pub workspaces) + **pnpm workspace** (server)                |
| CI                    | GitHub Actions (free for public repos)                                                                                  |

---

## 3. Cost constraint: near ₹0

The only paid item is the Google Play developer account (already owned). Everything else must stay inside free tiers.

| Need                 | Free solution                                      | Rules                                                                                                                                                                                                              |
| -------------------- | -------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| API server           | Render free                                        | It sleeps after ~15 min idle. Provide `GET /health`. Human sets up a free pinger (cron-job.org) every 10 min. App must handle cold starts: show "Connecting…" skeleton, retry with exponential backoff up to ~60 s |
| Realtime reliability | Socket.IO + FCM                                    | Every important event is **also** delivered by FCM, so nothing is lost if the socket is down                                                                                                                       |
| Database             | Atlas M0 (512 MB)                                  | Small documents; TTL indexes for all temporary data; no files in Mongo                                                                                                                                             |
| Rate limiting        | `@nestjs/throttler` in memory                      | No Redis                                                                                                                                                                                                           |
| Scheduled jobs       | `jobs` collection + in-process scheduler           | Jobs persisted in Mongo; re-scheduled on boot; idempotent handlers                                                                                                                                                 |
| Avatars              | Coloured initials + built-in avatar set            | No photo upload in v1 (Firebase Storage needs a paid plan)                                                                                                                                                         |
| Email                | Firebase Auth sends sign-in emails                 | No paid email provider                                                                                                                                                                                             |
| Domains              | `*.onrender.com` (API), `nearbae-in.web.app` (web) | No custom domain needed                                                                                                                                                                                            |

Atlas network access will be open (`0.0.0.0/0`) because Render free has no static IP; compensate with a strong DB password, a least-privilege DB user, and TLS.

---

## 4. Folder structure

### 4.1 Starting folder (what the human provides)

```
nearbae/
├─ NEARBAE_SPEC.md            # this file
├─ brand/                     # logo + icon assets (see §10)
└─ legal/                     # terms.md, privacy.md drafts (see §15)
```

`/design` (Figma PNG exports) will be added by the human later.

### 4.2 Target repository structure

```
nearbae/
├─ apps/
│  ├─ mobile/                 # Flutter app
│  └─ server/                 # NestJS API
├─ packages/
│  ├─ design_system/          # Flutter package: tokens → atoms → molecules → organisms → templates
│  │  └─ widgetbook/          # Widgetbook catalog app
│  └─ api_client/             # Dart client GENERATED from docs/api/openapi.yaml (never hand-edit)
├─ web/                       # Firebase Hosting site
│  ├─ legal/terms.md, privacy.md
│  ├─ public/                 # built pages, .well-known/assetlinks.json, delete-account page
├─ brand/                     # moved here unchanged
├─ design/                    # Figma PNG exports (human adds)
├─ docs/
│  ├─ SPEC.md                 # this file, moved
│  ├─ architecture.md
│  ├─ data-model.md
│  ├─ api/openapi.yaml
│  ├─ realtime-events.md
│  ├─ state-machines.md
│  ├─ threat-model.md
│  ├─ sequences/*.md          # Mermaid sequence diagrams
│  └─ adr/NNNN-title.md
├─ scripts/                   # dev scripts (seed, mock location helpers, codegen)
├─ .github/workflows/
├─ melos.yaml
├─ pubspec.yaml               # pub workspace root
├─ pnpm-workspace.yaml
├─ package.json
├─ CLAUDE.md
├─ README.md, LICENSE (MIT), CONTRIBUTING.md, CODE_OF_CONDUCT.md, SECURITY.md
└─ .gitignore, .editorconfig
```

---

## 5. Phase 0: system design deliverables

Produce all of these, then **stop for review**:

1. **`CLAUDE.md`** — short rules file (see §0.2). Move this spec to `docs/SPEC.md`, keep `brand/` and `legal/` (copy legal to `web/legal/`).
   1b. **`docs/tooling.md` + `.claude/` project config** — ECC inventory and workflow mapping, project agents, commands and hooks (§0.4).
2. **`docs/architecture.md`** — component diagram (Mermaid): app, Render API, Atlas, Firebase Auth/FCM/Hosting/Crashlytics. Request flow, auth flow, realtime + FCM fallback, cold-start handling, failure modes and how each is shown to the user.
3. **`docs/data-model.md`** — every collection, fields, types, indexes, TTLs, relationships, estimated document sizes vs the 512 MB limit (start from §6.4).
4. **`docs/api/openapi.yaml`** — every REST endpoint from §6.3 with schemas, error codes, auth requirements and examples.
5. **`docs/realtime-events.md`** — every Socket.IO event (§7), payload schema, room, and its FCM fallback.
6. **`docs/state-machines.md`** — state diagrams for intent, request, group, member payment and run (§13).
7. **`docs/sequences/`** — Mermaid sequence diagrams: sign-in (Google + email link), first-time onboarding, post intent → radar, request → accept/decline/timeout, payment (UPI + cash), order placed → handover → close → rating, order run lifecycle, block/report, account deletion.
8. **`docs/threat-model.md`** — abuse cases (spam requests, fake payment claims, stalking via location, impersonation, underage users, scraping) and mitigations.
9. **`docs/adr/`** — one ADR per decision in §2 plus any decision made during design.
10. **Repository skeleton only** (folders, root config files, empty packages) — no feature code.

---

## 6. Backend specification

### 6.1 Modules

`auth`, `users`, `circles`, `intents`, `nearby`, `requests`, `groups`, `runs`, `ratings`, `safety`, `notifications`, `legal`, `jobs`, `realtime`, `admin`, `health`, `dev` (dev-only).

### 6.2 Cross-cutting concerns

- **Auth guard:** every REST request and socket connection carries a Firebase ID token; verify with `firebase-admin`. Resolve `firebaseUid` → `users` document. Reject suspended/deleted users.
- **App Check:** verify Firebase App Check tokens (Play Integrity) in prod; log-only in dev.
- **Validation:** `class-validator` DTOs with whitelist + forbid unknown properties.
- **Error format:** `{ "error": { "code": "REQUEST_LIMIT_REACHED", "message": "…", "details": {} } }`. Stable codes listed in OpenAPI.
- **Security:** `helmet`, strict CORS, body size limits, throttling per user and per IP, no tokens or precise locations in logs, `pino` structured logging with request IDs.
- **Config:** `@nestjs/config` with schema validation; fail fast on missing env.
- **API versioning:** prefix `/v1`.
- **Swagger UI:** dev only.
- **Admin access:** Firebase custom claim `admin: true`.
- **Tests:** Jest unit tests; Supertest e2e using `mongodb-memory-server`; Socket.IO tests with a real client.
- **Docker:** multi-stage Dockerfile; `render.yaml` blueprint.

### 6.3 REST endpoints (starting list — refine in Phase 0)

**Auth & users**
| Method | Path | Purpose |
|---|---|---|
| POST | `/v1/auth/session` | Verify Firebase token; create user on first login; return profile + `needsOnboarding` flags |
| GET | `/v1/me` | Current profile, stats, settings |
| PATCH | `/v1/me` | Update name, avatar, gender, UPI ID |
| DELETE | `/v1/me` | Delete account (soft-delete now, purge job) |
| POST | `/v1/me/legal-acceptance` | Record accepted terms/privacy version + age confirmation |
| PUT | `/v1/me/settings` | Notification categories, women-only radar, theme (theme also stored locally) |
| POST | `/v1/me/devices` · DELETE `/v1/me/devices/:token` | Register/unregister FCM token |
| GET | `/v1/me/orders` | Order history (closed groups, savings) |

**Circles**
| Method | Path | Purpose |
|---|---|---|
| GET | `/v1/circles?query=&near=lat,lng` | Search circles |
| POST | `/v1/circles` | Request a new circle (creator becomes admin; generates invite code) |
| POST | `/v1/circles/:id/join` | Join with invite code |
| POST | `/v1/circles/join-by-email` | Auto-join circles matching verified email domain |
| DELETE | `/v1/circles/:id/membership` | Leave circle |
| GET | `/v1/circles/:id/invite-link` | Shareable invite link (`https://nearbae-in.web.app/join/CODE`) |

**Intents & nearby**
| Method | Path | Purpose |
|---|---|---|
| POST | `/v1/intents` | Create intent (one active intent per user) |
| PATCH | `/v1/intents/:id` | Edit |
| POST | `/v1/intents/:id/renew` | Extend another 30 minutes |
| DELETE | `/v1/intents/:id` | Stop searching |
| GET | `/v1/intents/me` | Current live intent |
| GET | `/v1/nearby` | People near my live intent, sorted (§13) |

**Requests**
| Method | Path | Purpose |
|---|---|---|
| POST | `/v1/requests` | Send request to a person/intent |
| POST | `/v1/requests/:id/accept` · `/decline` · `/cancel` | Respond / withdraw |
| GET | `/v1/requests?direction=in|out&status=pending` | Lists |

**Groups (order chat)**
| Method | Path | Purpose |
|---|---|---|
| GET | `/v1/groups/:id` | Full state snapshot |
| GET | `/v1/groups/:id/messages?before=` | Paged messages |
| POST | `/v1/groups/:id/messages` | Send message (client message ID for idempotency) |
| POST | `/v1/groups/:id/host` | Become host |
| PATCH | `/v1/groups/:id/meeting-point` | Set public meeting point |
| PATCH | `/v1/groups/:id/members/me/item` | Edit my item and share |
| POST | `/v1/groups/:id/members/me/payment` | Joiner: `{method: "upi"|"cash", status: "sent"}` |
| POST | `/v1/groups/:id/members/:userId/payment/confirm` | Host confirms received / cash agreed |
| POST | `/v1/groups/:id/items/:userId/unavailable` | Host marks item out of stock |
| POST | `/v1/groups/:id/order-placed` | Host (allowed only when all payments settled) |
| POST | `/v1/groups/:id/received` | Member marks received |
| POST | `/v1/groups/:id/leave` | Leave group |
| POST | `/v1/groups/:id/find-more` | Restart search to add a member (if < 4) |
| POST | `/v1/groups/:id/ratings` | Rate members after close |

**Runs**
| Method | Path | Purpose |
|---|---|---|
| GET | `/v1/runs?circleId=` | Upcoming runs |
| POST | `/v1/runs` | Create run (creator is host) |
| POST | `/v1/runs/:id/join` | Join with item + share |
| POST | `/v1/runs/:id/leave` | Leave |
| DELETE | `/v1/runs/:id` | Host cancels |

**Notifications, safety, admin, system**
| Method | Path | Purpose |
|---|---|---|
| GET | `/v1/notifications` · POST `/v1/notifications/read` | Inbox |
| POST | `/v1/blocks` · DELETE `/v1/blocks/:userId` · GET `/v1/blocks` | Block list |
| POST | `/v1/reports` | Report user/group |
| GET | `/v1/legal/current` | Current terms/privacy versions + URLs |
| GET | `/v1/app/config` | Min supported app version, feature flags, platform list |
| GET | `/v1/admin/reports` · PATCH `/v1/admin/reports/:id` · POST `/v1/admin/users/:id/suspend` | Admin |
| GET | `/health` | Liveness (no auth) |
| POST | `/v1/dev/seed` | Dev only: seed fake users/intents near a point (§18) |

### 6.4 Collections (starting point)

| Collection      | Key fields                                                                                                                                                                                                                                                                         | Indexes / TTL                                                                 |
| --------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------- |
| `users`         | firebaseUid, name, email, emailDomain, gender (`female`/`male`/`other`/`prefer_not`), avatar {type, value}, upiId?, stats {ratingUp, ratingDown, ordersPooled, feesSaved}, settings, legal {version, acceptedAt, ageConfirmed}, status (`active`/`suspended`/`deleted`), createdAt | unique firebaseUid; unique email                                              |
| `circles`       | name, type (`hostel`/`pg`/`society`/`flat`/`office`), city, location (Point), landmark, inviteCode, emailDomains[], womenOnly, adminIds[], memberCount                                                                                                                             | 2dsphere location; unique inviteCode; text index on name                      |
| `memberships`   | userId, circleId, role (`member`/`admin`), verifiedBy (`code`/`email`/`admin`)                                                                                                                                                                                                     | unique (userId, circleId)                                                     |
| `intents`       | userId, circleIds[], mode (`need_item`/`ordering`), platform, itemName, amount, cartValue?, radius (50/100), location (Point, rounded ~10 m), landmark, circleOnly, womenOnly, status, expiresAt                                                                                   | 2dsphere location; **TTL on expiresAt**; unique active intent per user        |
| `requests`      | fromUserId, toUserId, fromIntentId, toIntentId, item, share, status, expiresAt                                                                                                                                                                                                     | (toUserId, status); TTL cleanup 1 day after expiry                            |
| `groups`        | platform, hostId, members [{userId, role, item, share, payment {method, status, confirmedAt}, itemUnavailable, receivedAt}], status, meetingPoint, origin (`match`/`run`), closedAt, purgeAt                                                                                       | members.userId; **TTL on purgeAt (closedAt + 48 h)**                          |
| `messages`      | groupId, senderId, clientMessageId, body, type (`text`/`system`), createdAt                                                                                                                                                                                                        | (groupId, createdAt); unique (groupId, clientMessageId); TTL with group purge |
| `runs`          | circleId, hostId, platform, title, scheduledAt, maxPeople (4), participants [{userId, item, share}], status, groupId?                                                                                                                                                              | (circleId, scheduledAt)                                                       |
| `ratings`       | groupId, fromUserId, toUserId, positive (bool), tags[]                                                                                                                                                                                                                             | unique (groupId, fromUserId, toUserId)                                        |
| `blocks`        | userId, blockedUserId                                                                                                                                                                                                                                                              | unique pair                                                                   |
| `reports`       | reporterId, targetUserId, groupId?, reason, details, status, resolution                                                                                                                                                                                                            | status                                                                        |
| `notifications` | userId, type, title, body, data, readAt, createdAt                                                                                                                                                                                                                                 | (userId, createdAt); TTL 30 days                                              |
| `deviceTokens`  | userId, token, platform, updatedAt                                                                                                                                                                                                                                                 | unique token                                                                  |
| `jobs`          | type, runAt, payload, status, attempts, lockedUntil                                                                                                                                                                                                                                | (status, runAt)                                                               |

### 6.5 Jobs

`request.expire` (60 s), `intent.expiry-notice`, `group.delivery-reminder` (×3, 30 min apart), `run.reminder` (T−10 min), `run.start` (convert run → group), `group.purge` (48 h after close, plus TTL backup), `account.purge` (7 days after deletion).

---

## 7. Realtime specification

- Socket.IO namespace `/v1`, authenticated with Firebase ID token on connect.
- Rooms: `user:{userId}`, `group:{groupId}`.
- **All mutations go through REST.** Sockets only push events. After any reconnect, the app refetches the relevant snapshot (`GET /v1/groups/:id`, `GET /v1/nearby`).

| Event (server → client) | Room  | Payload (summary)                                                  | FCM fallback                                             |
| ----------------------- | ----- | ------------------------------------------------------------------ | -------------------------------------------------------- |
| `nearby.changed`        | user  | intent appeared/updated/removed within radius                      | Only "someone nearby started ordering" (if enabled)      |
| `request.incoming`      | user  | request summary, expiresAt                                         | Yes (high priority)                                      |
| `request.updated`       | user  | id, status (`accepted`/`declined`/`expired`/`cancelled`), groupId? | Yes                                                      |
| `group.updated`         | group | full or partial group state, version number                        | For payment, order placed, item unavailable, member left |
| `message.created`       | group | message                                                            | Yes, if app in background                                |
| `run.updated`           | user  | run summary                                                        | Reminder only                                            |
| `notification.created`  | user  | inbox item                                                         | — (it is the push)                                       |

Every group state change increments `version`; the client ignores out-of-order versions.

---

## 8. Flutter app architecture

### 8.1 App structure

```
apps/mobile/lib/
├─ app/          # App widget, router, theme wiring, flavor bootstrap
├─ core/         # DI, network (dio), socket, storage, errors, logging, l10n, connectivity, permissions
└─ features/
   └─ <feature>/
      ├─ data/          # DTO mapping, remote/local data sources, repository implementations
      ├─ domain/        # entities, repository contracts, use cases
      └─ presentation/  # blocs/cubits, pages, feature-only widgets
```

Features: `onboarding`, `auth`, `legal`, `profile_setup`, `circles`, `location`, `home`, `intent`, `nearby`, `requests`, `match`, `group_order`, `ratings`, `runs`, `notifications`, `safety`, `settings`.

### 8.2 Atomic design package (`packages/design_system`)

- `tokens/` — colors (light/dark), typography, spacing, radius, motion, elevation, exposed as `ThemeExtension`s plus a `NbTheme.light()` / `NbTheme.dark()` builder.
- `atoms/` — `NbButton` (primary/secondary/text, loading state), `NbIconButton`, `NbChip`, `NbToggle`, `NbInput`, `NbAvatar`, `NbBadge` (host/paid/unpaid/verified), `NbIcon`, `NbDivider`, `NbSkeleton`, `NbLogo`.
- `molecules/` — `PersonCard`, `ChatBubble` (incoming/outgoing/system), `NbToast`, `StatusStepper`, `CountdownRing`, `SettingsRow`, `DetailRow`, `MeetingPointCard`, `LiveIntentStrip`, `SavingsCounter`, `EmptyHint`.
- `organisms/` — `RadarView`, `IntentSheet`, `OrderSplitCard`, `ItemsToAddCard`, `NbBottomNav`, `MessageComposer`, `RunCard`.
- `templates/` — `ScreenScaffold`, `StateScreen` (illustration + title + body + actions; used for empty/error/offline/confirm screens), `SheetScaffold`, `ResponsiveBody` (§9.7).
- **Rule:** feature code composes pages from these only. No raw colors, `TextStyle`s, paddings or radii in feature code (enforce with a custom lint or CI grep).
- **Widgetbook** catalog with every component, all variants, light/dark, text-scale knob.

### 8.3 Packages (verify latest stable versions before adding)

| Purpose       | Packages                                                                                                                                     |
| ------------- | -------------------------------------------------------------------------------------------------------------------------------------------- |
| State         | `flutter_bloc`, `bloc_concurrency`, `hydrated_bloc`                                                                                          |
| Models        | `freezed`, `json_serializable`                                                                                                               |
| DI            | `get_it`, `injectable`                                                                                                                       |
| Routing       | `go_router` (+ typed routes)                                                                                                                 |
| Network       | `dio`, `retrofit` (or OpenAPI-generated client), `connectivity_plus`                                                                         |
| Realtime      | `socket_io_client`                                                                                                                           |
| Storage       | `flutter_secure_storage`, `drift` (cache + chat outbox)                                                                                      |
| Firebase      | `firebase_core`, `firebase_auth`, `google_sign_in`, `firebase_messaging`, `firebase_crashlytics`, `firebase_analytics`, `firebase_app_check` |
| Notifications | `flutter_local_notifications`                                                                                                                |
| Location      | `geolocator`, `permission_handler`                                                                                                           |
| Links         | `url_launcher` (UPI), `app_links` (invite + email-link deep links), `share_plus`                                                             |
| Animation     | `flutter_animate`, Flutter `animations` package; `CustomPainter` for radar. (`rive` optional later)                                          |
| Utils         | `intl`, `equatable`                                                                                                                          |
| Testing       | `bloc_test`, `mocktail`, `alchemist` (goldens), `patrol` (E2E)                                                                               |
| Lints         | `very_good_analysis`                                                                                                                         |
| Assets        | `flutter_launcher_icons`, `flutter_native_splash`, `flutter_svg` (logo)                                                                      |

### 8.4 BLoC conventions

- One Bloc/Cubit per screen or flow. Widgets contain no business logic.
- States and events are `freezed` unions.
- `bloc_concurrency`: `droppable` for submits, `restartable` for search/typeahead, `sequential` for chat sends.
- Repositories return `Result<T, AppFailure>`; Blocs map failures to localized messages.
- Realtime exposed as repository `Stream`s; Blocs subscribe and cancel subscriptions in `close()`.
- Global Blocs: `AuthBloc`, `SessionBloc` (profile, legal state), `ThemeCubit` (hydrated), `ConnectivityCubit`, `ServerStatusCubit` (cold start).

### 8.5 Networking and offline

- Dio interceptors: attach Firebase ID token (+ App Check token); refresh and retry once on 401; retry with backoff on network errors/5xx/timeouts (covers Render cold start); request ID header; logging in dev only.
- `ServerStatusCubit` shows a non-blocking "Connecting to Nearbae…" banner when the first request is slow.
- Chat uses an **outbox** in drift: messages appear instantly with a pending tick and send when online (idempotent `clientMessageId`).
- Cached last-known Home, profile and group state for instant start.

### 8.6 Authentication flow

- **Google:** `google_sign_in` → Firebase credential → `POST /v1/auth/session`.
- **Email link:** user enters email → `sendSignInLinkToEmail` with `ActionCodeSettings` using the Firebase Hosting domain `nearbae-in.web.app` as the link domain (Firebase Dynamic Links is discontinued — follow current Firebase docs) → "Check your email" screen with **Open mail app** button → link opens the app via Android App Links → `signInWithEmailLink`. Store the pending email locally; if the link is opened on another device, ask for the email again.
- After first session: age confirmation (18+) + terms/privacy acceptance → profile setup → circle → location → Home.
- **Apple:** deferred to iOS phase.

### 8.7 Localization

- `flutter gen-l10n`; ARB at `apps/mobile/lib/l10n/app_en.arb`. Keys `feature_screen_element` (e.g. `nearby_empty_title`). Every key has a `@description`.
- Currency: `NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0)`. Distances: `~28 m`. Relative times via `intl`.
- CI fails if a string literal appears inside `Text(...)` in `features/`.

### 8.8 Theming

- `ThemeMode` System/Light/Dark stored with `hydrated_bloc`; default System. Settings → Appearance.
- Status bar/navigation bar colors follow the theme.

---

## 9. Design system

Fonts: **Inter** (UI) and **IBM Plex Mono** (overlines, numbers). Bundle font files as assets (OFL licence; include licence files). No runtime font downloading.

### 9.1 Color tokens

| Token              | Light   | Dark    | Use                                |
| ------------------ | ------- | ------- | ---------------------------------- |
| bg/canvas          | #FFFFFF | #0B1426 | Screen background                  |
| bg/surface         | #FAFAFB | #131F36 | Cards, sheets, bottom nav          |
| bg/raised          | #F2F4F7 | #1B2B46 | Secondary buttons, default chips   |
| bg/selected        | #EAF0FF | #182C55 | Selected chips, avatars            |
| bg/inverse         | #23272F | #F5F8FF | Primary buttons                    |
| bg/accent          | #2455C5 | #8FB0FF | "You" marker, toggles, live states |
| bg/warning         | #FFF3D8 | #3A2A0C | Timers, pickup point               |
| text/primary       | #171A20 | #F5F8FF | Headings, body                     |
| text/secondary     | #23272F | #DBE4F3 | Chip and control labels            |
| text/muted         | #586171 | #A8BAD1 | Supporting text                    |
| text/on-inverse    | #FFFFFF | #0B1426 | Text on primary buttons and accent |
| text/accent        | #2455C5 | #8FB0FF | Links, names on radar              |
| text/warning       | #78520F | #FFC96E | Countdowns, pickup labels          |
| text/success       | #306747 | #9AEEBD | Savings, positive                  |
| text/danger        | #A02035 | #FFACAD | Destructive actions                |
| border/default     | #DDE1E8 | #2A3B5C | Outlines, dividers                 |
| border/strong      | #23272F | #DBE4F3 | Selected chip outline              |
| border/selected    | #DCEBFF | #22407E | Selected surfaces                  |
| border/accent      | #2455C5 | #8FB0FF | Active tab, radar rings            |
| border/warning     | #78520F | #FFC96E | Pickup/timer outlines              |
| border/danger      | #A02035 | #FFACAD | Destructive outlines               |
| border/success     | #306747 | #9AEEBD | Positive outlines                  |
| icon/primary       | #171A20 | #F5F8FF | Default icons                      |
| icon/muted         | #586171 | #A8BAD1 | Secondary icons, handles           |
| brand/blue         | #2455C5 | #2455C5 | Logo only                          |
| brand/teal         | #2DCEBE | #2DCEBE | Logo, illustration accent          |
| illustration/coral | #FF5A36 | #FF5A36 | Illustration accent                |
| illustration/ink   | #1C1F3A | #DBE4F3 | Illustration line work             |
| illustration/paper | #F5F0E6 | #1B2B46 | Illustration ground                |

### 9.2 Typography

| Style           | Font          | Weight | Size / line height (px) | Letter spacing |
| --------------- | ------------- | ------ | ----------------------- | -------------- |
| display/hero    | Inter         | 800    | 54 / 53                 | −7%            |
| display/screen  | Inter         | 700    | 42 / 43                 | −5%            |
| title/large     | Inter         | 700    | 32 / 36                 | −4%            |
| heading/section | Inter         | 600    | 19 / 25                 | −2%            |
| heading/list    | Inter         | 700    | 20 / 24                 | 0              |
| body/default    | Inter         | 400    | 15 / 22                 | 0              |
| body/strong     | Inter         | 600    | 15 / 22                 | 0              |
| label/default   | Inter         | 600    | 14 / 20                 | 0              |
| label/compact   | Inter         | 600    | 14 / 18                 | 0              |
| caption/default | Inter         | 500    | 13 / 18                 | 0              |
| caption/small   | Inter         | 500    | 12 / 17                 | 0              |
| mono/overline   | IBM Plex Mono | 500    | 11 / 16, UPPERCASE      | +5%            |
| mono/number     | IBM Plex Mono | 500    | 70 / 76                 | −8%            |

Letter spacing percentages convert to logical px as `fontSize × percent / 100`. System text scaling is respected but clamped to **0.9×–1.3×**.

### 9.3 Spacing

`2, 4, 8, 12, 16, 24, 32` logical px. Screen horizontal padding **24**. Section gap 24, item gap 8–12.

### 9.4 Radius

`xs 4` badges · `sm 8` buttons, chips, inputs · `control 9` icon buttons, compact cards · `md 10` cards · `lg 12` sheets, strips · `xl 16` map, large cards · `2xl 22` pill markers · `full 999` circles, toggles.

### 9.5 Components (from Figma "Design system" page)

Button (Primary / Secondary / Text; 52 px tall, full width by default), Chip (Default / Selected; 48 px tall), Toggle (On / Off), Input (52 px, optional leading icon), Avatar (initial, 32/42/48/64 px), Person card (avatar, name + verified badge, activity line, distance, cart gap, Ask button), Chat bubble (incoming/outgoing/system), Toast, Status stepper (Host → Paid → Ordered → Received), Countdown ring (60 s), Badge (Host / Paid / Unpaid / Verified), Bottom navigation (Home / Nearby / Runs / Profile), Map/Streets illustration, icon set (stroked, 20–24 px, 1.8 px stroke).

### 9.6 Motion

| Token          | Duration / curve            | Use                                                   |
| -------------- | --------------------------- | ----------------------------------------------------- |
| motion/fast    | 120 ms, easeOut             | taps, toggles, chip select, button press scale (0.97) |
| motion/medium  | 240 ms, easeInOutCubic      | sheets, cards, list item entrance, page elements      |
| motion/slow    | 400 ms, easeOutBack         | match celebration, avatar pop-in                      |
| motion/radar   | 2.4 s linear, loop          | radar sweep                                           |
| motion/stagger | 40 ms per item, max 8 items | list entrances                                        |

- Page transitions: shared-axis (forward/back) for flows; fade-through for tab switches; container transform for person card → request.
- Haptics: light impact on match, selection click on chips/toggles, warning on decline/timeout.
- **Reduce motion:** if `MediaQuery.disableAnimationsOf(context)` is true, skip to end states (radar shows static rings, no sweep).
- Performance: 60 fps on a mid-range Android 12 phone in profile mode; radar repaint isolated with `RepaintBoundary`.

### 9.7 Pixel accuracy and responsiveness

- Figma frames are **390×844**; Flutter logical px = Figma px. Use exact token values. On a 390-wide phone the UI must match `/design/<screen>.png`.
- **Do not** scale the whole UI by screen size (no screenutil-style multipliers).
- Breakpoints: compact < 600, medium 600–839, expanded ≥ 840.
  - Compact: full-width layout, 24 px side padding.
  - Medium/expanded (tablets, foldables): content max-width **480**, centered; bottom sheets max-width 480; two-pane only if specified later.
  - Landscape: content scrolls; nothing overflows.
- Small phones (width 360): no overflow; long names ellipsize; buttons keep 48 px height.
- **Golden tests** at 360×800, 390×844 and 412×915, light and dark, at 1.0× and 1.3× text scale, for every key screen.

---

## 10. Brand assets (already provided in `brand/`)

| File                                                  | Use                                                                                                                                                             |
| ----------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `nearbae-logo.svg`                                    | Master logo (blue #2455C5 + teal #2DCEBE with soft fold shadow). Use in-app via `flutter_svg` (`NbLogo` atom)                                                   |
| `nearbae-logo-white.svg` / `nearbae-logo-black.svg`   | Single-colour versions (ribbons separated by a cut)                                                                                                             |
| `nearbae-logo-1024.png`                               | Transparent master PNG                                                                                                                                          |
| `android/app_icon_1024.png`                           | Legacy launcher icon (logo on white) → `flutter_launcher_icons` `image_path`                                                                                    |
| `android/adaptive_foreground_1024.png`                | Adaptive icon foreground (inside safe zone); background colour `#FFFFFF`                                                                                        |
| `android/adaptive_monochrome_1024.png`                | Android 13+ themed icon layer                                                                                                                                   |
| `android/splash_icon_1152.png`                        | Android 12+ splash icon (`flutter_native_splash`, `android_12` section). Splash background: `#FFFFFF` light, `#0B1426` dark                                     |
| `android/notification/drawable-*/ic_stat_nearbae.png` | FCM small notification icon (white silhouette). Copy into `android/app/src/main/res/drawable-*/`; set as default FCM notification icon; accent colour `#2455C5` |
| `play/play_icon_512.png`                              | Play Store hi-res icon                                                                                                                                          |
| `play/feature_graphic_1024x500.png`                   | Play Store feature graphic                                                                                                                                      |

Rules: never recolor, stretch, rotate or add effects to the logo; minimum size 24 px; keep clear space of ¼ logo width.

---

## 11. Signature experiences (polish these most)

1. **Radar (Nearby):** faded street illustration, three accent rings, rotating sweep, crosshair, "You" pill in the centre. Neighbours appear as name tags with a soft pop-in pulse, closest largest; positions are **approximate** (spread by bearing/distance with jitter, never exact). Tap → request. Inspired by the feel of old file-sharing radars — do not copy any third-party assets.
2. **Match found:** two avatars slide together, check badge pops, light haptic, "It's a match!" then auto-open chat (with a button to open immediately).
3. **Request countdown:** 60-second `CountdownRing` on both sender and receiver screens, synced to server `expiresAt`.
4. **Savings counter:** "₹ saved" animates up on Home, Profile and after an order completes.
5. **Skeletons everywhere:** no full-screen spinners.

---

## 12. Features, screens and states

Reference PNGs (when provided) live in `/design/` named after these screens. **Note:** the Figma "Phone sign-in" and "Verify phone" screens are outdated — sign-in is Google + email link (§8.6); design those screens from the design system.

| Feature       | Screens and states                                                                                                                                                                                                                                                                                                                                                                                                                                                      |
| ------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| onboarding    | Splash (animated logo + radar ping), Onboarding 1–3: "Save the fee", "Find neighbours", "Pool safely" (skip available)                                                                                                                                                                                                                                                                                                                                                  |
| auth          | Sign in (Continue with Google, Continue with email), Enter email, Check your email (Open mail app, resend in 30 s), Link expired/invalid                                                                                                                                                                                                                                                                                                                                |
| legal         | Age confirmation (18+) + Terms/Privacy acceptance, Terms viewer, Privacy viewer, Re-accept on version change                                                                                                                                                                                                                                                                                                                                                            |
| profile_setup | Set up your profile: name, avatar (initial colours / built-in set), gender (Woman / Man / Other / Prefer not to say), UPI ID (optional, validated format)                                                                                                                                                                                                                                                                                                               |
| circles       | Choose a circle (search, nearby suggestions), Request a new circle, Verify your circle (invite code; auto via college email), Women-only circle, Invite friends (share link)                                                                                                                                                                                                                                                                                            |
| location      | Set your location (permission rationale, landmark field, "use current location"), Location off state                                                                                                                                                                                                                                                                                                                                                                    |
| home          | Home (greeting, ₹ saved, Start searching, live intent, active chats, next run), first-time Home, loading, error, offline                                                                                                                                                                                                                                                                                                                                                |
| intent        | "What do you need?" sheet: mode (Need an item / I'm ordering), platform chips (Blinkit, Zepto, Swiggy Instamart, Flipkart Minutes, BigBasket, Amazon Now), item name, share/cart value, distance (50 m / 100 m), circle-only toggle, women-only toggle (women only)                                                                                                                                                                                                     |
| nearby        | Radar + list + live-intent strip (Edit / Stop, minutes left), Searching, Empty (wait in background / widen to 100 m / see runs), Background waiting, Intent expired (Renew), Declined/timed out, Request limit (3 pending), Offline, Location off, Server waking, Error                                                                                                                                                                                                 |
| requests      | Request sent (countdown, cancel), Incoming request (who, distance, item, share, cart before/after, "₹X over free delivery", Accept/Decline, countdown)                                                                                                                                                                                                                                                                                                                  |
| match         | Match found                                                                                                                                                                                                                                                                                                                                                                                                                                                             |
| group_order   | Chat (new group), Pay (UPI button / Pay in cash), Did your payment go through?, Host: confirm payment, Payment pending (remind), Paid, Host: place the order (items to add list, Open app button, Mark order placed), Item unavailable (replace / leave with refund), Ordered, Handover (meeting point, quick replies "On my way", "I'm at the gate"), Received, Read-only (48 h), Leave group, Host dropped out (become host / close), Group full, Find another person |
| ratings       | Rate the order (thumbs up/down per member + tags: Paid on time, Easy handover, Friendly)                                                                                                                                                                                                                                                                                                                                                                                |
| runs          | Order runs list, Create an order run (circle, date, time, platform, title), Add your item to a run, Joined (Leave run), Run starting → group                                                                                                                                                                                                                                                                                                                            |
| notifications | Inbox (grouped by day), empty state                                                                                                                                                                                                                                                                                                                                                                                                                                     |
| safety        | Report or block (reasons + details), Blocked users                                                                                                                                                                                                                                                                                                                                                                                                                      |
| settings      | Profile & settings (stats), Edit profile, Order history, Notification settings, Privacy settings (women-only radar, verified-only), Appearance (System/Light/Dark), Help & safety, Open-source project (GitHub link), Terms, Privacy, Delete account (confirmation), Log out                                                                                                                                                                                            |

"Open app" buttons for platforms open the platform's Play Store / app via Android intent by package name when installed; otherwise open Play Store. Text labels only.

---

## 13. Business rules (enforced on the server; mirrored in the app)

**Intents**

- One active intent per user. Lives **30 minutes**; renewable. On expiry the location is deleted (TTL).
- Location stored rounded to ~10 m. Other users only ever see an approximate distance (`~28 m`, rounded to 5 m) and the landmark/circle — never coordinates.
- Radius **50 m default, 100 m max**.

**Nearby ordering and visibility**

- Sort: same platform first → closest → most recent.
- Exclude: blocked users (both directions), users already in a group with me, users I declined/timed out in this search session.
- Circle-only intents visible only to verified members of that circle. Women-only intents visible only to verified women.
- Mode compatibility: `need_item` sees `ordering` and `need_item` (two "need item" users can agree one hosts).

**Requests**

- Max **3 pending outgoing** requests per user.
- Expire after **60 seconds** (`expired`); requester is notified; that person is hidden for the rest of this search.
- Declining is silent beyond "couldn't take it" (no reason shown).
- Throttle: max 20 requests per user per hour.

**Groups**

- Max **4 people**. Created on accept; the person who was "ordering" is default host (changeable).
- Payment per joiner: `pending` → `sent` (joiner) → `confirmed` (host). Or `cash` (agreed) → confirmed by host.
- **Order placed** allowed only when every joiner is `confirmed` or `cash`.
- Item unavailable → joiner chooses replacement (edit item) or leave; host must refund outside the app (shown as reminder).
- Host leaves before ordering → group offered "Become host" to others; if none within 10 min, group closes.
- Each member marks received; when all received (or host closes after 2 h with reminders sent), group closes → read-only → ratings prompt → purge after **48 hours**.
- Delivery reminder push: max **3**, 30 min apart, starting 30 min after "Order placed".
- Fees saved per member = platform fee estimate (configurable, default ₹30) credited when group closes.

**Runs**

- Max 4 participants including host. Reminder **10 min** before. At `scheduledAt`, run converts into a group with participants; if only the host joined, run is cancelled with a notification.

**Safety and accounts**

- Blocked users never see or contact each other.
- Auto-hide a user from nearby after 3 open reports pending admin review.
- Account deletion: immediate soft-delete (hidden everywhere), personal data purged within **7 days**; anonymised order counts may remain.
- Users under 18 are not allowed (age confirmation required).

**UPI**

- Link format: `upi://pay?pa={upiId}&pn={name}&am={amount}&cu=INR&tn=Nearbae%20order`.
- If no UPI app handles the link, or the payer returns without confirming, show fallback: copy UPI ID + amount.
- Never claim a payment succeeded; only the host's confirmation marks it confirmed.

---

## 14. Notifications

| Category (toggle) | Trigger                                           | Copy (ARB)                                                          | Opens            |
| ----------------- | ------------------------------------------------- | ------------------------------------------------------------------- | ---------------- |
| Nearby orders     | Someone nearby starts ordering (max 1 per 15 min) | "{name} is ordering on {platform}, {distance} away. Need anything?" | Nearby           |
| Requests          | Incoming request                                  | "{name} wants to add 1 item ({amount}) to your order"               | Incoming request |
| Requests          | Accepted                                          | "Match found! Chat with {name} now"                                 | Group            |
| Requests          | Declined / expired                                | "{name} couldn't take it. Still searching nearby…"                  | Nearby           |
| Order updates     | Payment sent / confirmed                          | "{name} paid {amount}"                                              | Group            |
| Order updates     | Order placed                                      | "{host} placed the order"                                           | Group            |
| Order updates     | Item unavailable                                  | "{item} is out of stock. Choose what to do"                         | Group            |
| Order updates     | Delivery reminder (max 3)                         | "Has your order arrived? Tap to mark received"                      | Group            |
| Order runs        | Reminder                                          | "{circle} order run starts in 10 minutes"                           | Run              |
| Messages          | New message (app in background)                   | "{name}: {message}"                                                 | Group            |

Android notification channels per category. Default icon `ic_stat_nearbae`, accent `#2455C5`. Every notification is also stored in the inbox.

---

## 15. Legal and compliance

- Drafts are provided in `legal/terms.md` and `legal/privacy.md` (YAML front-matter: `version`, `effective_date`). Move to `web/legal/`. **Do not edit legal wording**; only render it. Placeholders in `[brackets]` are filled by the human.
- Render both in-app (Markdown renderer, themed) and on `nearbae-in.web.app/terms` and `/privacy`.
- Sign-up: age confirmation (18+) checkbox + "I agree to the Terms and Privacy Policy" with links. Store version + timestamp. Re-ask when `GET /v1/legal/current` returns a newer version.
- **Google Play requirements:** privacy policy URL; Data safety form (document data types from the privacy policy in `docs/play-data-safety.md`); in-app account deletion; **web page to request account deletion** at `nearbae-in.web.app/delete-account` (form that emails the grievance address or signs in and deletes).
- India DPDP Act 2023: consent, purpose limitation, retention as in the privacy policy, user rights (access/correct/erase), grievance contact, 18+.
- Grievance contact: `nearbae.help@gmail.com` (human creates it), shown in Help & safety, legal pages and Play listing.
- Trademark: platform names as plain text only; add a footer line "Nearbae is not affiliated with any delivery platform."

---

## 16. Engineering standards

- **Lints:** `very_good_analysis` (zero warnings), ESLint + Prettier (strict TS, no `any`).
- **Coverage targets:** app domain + BLoC ≥ 90%, app overall ≥ 80%, server ≥ 80%.
- **Tests:** unit, widget, golden (alchemist), integration/E2E with patrol for: sign-in → profile → circle → post intent → request → accept → pay → order placed → received → rating. Server e2e covers every endpoint and rule in §13.
- **CI (GitHub Actions, on every PR):** format check, analyze/lint, app tests + goldens, server tests, OpenAPI → client regeneration diff check, l10n check, debug APK build. **On tag `v*`:** release AAB (signing via GitHub secrets).
- **Branching:** `main` protected; feature branches; PR template with the Definition of Done checklist.
- **Security:** App Check, server-side validation of everything, rate limits, no PII in logs or analytics, dependency audit in CI (`pnpm audit`, `dart pub outdated` report), `SECURITY.md`.
- **Performance budgets:** cold start < 2.5 s (mid-range device, prod build); 60 fps on radar and lists; APK per ABI < 30 MB.
- **Observability:** Crashlytics (fatal + non-fatal), Analytics events (§19), server request logs with request IDs.
- **Versioning:** semantic versioning; `GET /v1/app/config` returns minimum supported version → app shows "Update required" screen when below.
- **Docs:** README with setup steps for a new contributor (< 15 min), public APIs documented.

---

## 17. Environments, configuration and secrets

| Env  | Firebase project | API                                                  | Notes                         |
| ---- | ---------------- | ---------------------------------------------------- | ----------------------------- |
| dev  | `nearbae-dev`    | local server or Render dev service                   | dev tools enabled, Swagger on |
| prod | `nearbae-prod`   | `https://nearbae-api.onrender.com` (name may differ) | dev tools disabled            |

**Server env (`apps/server/.env.example`)**
`NODE_ENV`, `PORT`, `MONGODB_URI`, `FIREBASE_PROJECT_ID`, `FIREBASE_SERVICE_ACCOUNT_BASE64`, `CORS_ORIGINS`, `APP_CHECK_ENFORCE`, `DEFAULT_FEE_SAVED_INR`, `ENABLE_DEV_ROUTES`, `LOG_LEVEL`.

**App config (`apps/mobile/config/dev.example.json`, `prod.example.json`)**
`FLAVOR`, `API_BASE_URL`, `SOCKET_URL`, `WEB_BASE_URL`, `ENABLE_DEV_TOOLS`.

Firebase Android config files (`google-services.json`) are placed per flavor by the human and git-ignored if the repo policy requires (they are not secret, but keep prod out of the public repo).

---

## 18. Developer tooling

- **Seed endpoint/script** (dev only): `POST /v1/dev/seed {lat, lng, count}` creates fake users, a circle and live intents around a point, so the radar can be tested with one phone. Fake users auto-accept/decline requests after a random delay (configurable) to exercise all flows.
- **Mock location:** document using Android emulator extended controls and a dev-only "Override location" option in a hidden Dev menu (long-press app version in Settings, dev flavor only).
- **Dev menu:** switch API URL, show socket status, trigger test notifications, clear local data, toggle reduce-motion preview.
- **Scripts:** `melos run codegen` (freezed/json/injectable/l10n), `pnpm --filter server openapi:generate-client`, `melos run goldens:update`.

---

## 19. Analytics events

No personal data in parameters (no names, emails, exact locations).

`onboarding_completed`, `sign_in` (method), `circle_joined` (method), `intent_posted` (mode, platform, radius), `intent_renewed`, `nearby_empty_shown`, `request_sent`, `request_accepted`, `request_declined`, `request_expired`, `match_created`, `payment_marked` (method), `order_placed`, `order_completed` (group_size, fee_saved), `run_created`, `run_joined`, `rating_submitted`, `report_submitted`, `theme_changed`, `account_deleted`.

Funnel: `intent_posted → request_sent → match_created → order_placed → order_completed`.

---

## 20. Roadmap

| Phase                         | Scope                                                                                                                                                                                                                                                                                                                                                         | Done when                                                                                                                                            |
| ----------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------- |
| **0. System design**          | §5 deliverables + repo skeleton                                                                                                                                                                                                                                                                                                                               | Human approves. **STOP.**                                                                                                                            |
| **1. Foundation**             | Melos + pnpm workspace, CI, flavors (dev/prod), Firebase wiring, NestJS skeleton (health, config, logging, Mongo connection, Dockerfile, `render.yaml`), design_system tokens + atoms + molecules + Widgetbook, theme switching, l10n, router, DI, error handling, launcher icons + splash + notification icon from `brand/`, legal pages on Firebase Hosting | App runs in both flavors with themed placeholder Home; Widgetbook shows all components light/dark; server live on Render `/health`; legal pages live |
| **2. Auth + legal + profile** | Splash, onboarding, Google + email-link sign-in, age + terms acceptance, profile setup, session API, App Check                                                                                                                                                                                                                                                | New user signs in both ways, accepts terms, creates profile; server verifies tokens                                                                  |
| **3. Circles + location**     | Search/join (code, email domain), request new circle, invite link, women-only, set location                                                                                                                                                                                                                                                                   | User is verified in a circle and has a location                                                                                                      |
| **4. Intent + Nearby radar**  | Intent sheet, live strip, geo query, radar + list, all nearby states, background waiting, seed tool                                                                                                                                                                                                                                                           | Two users (or seed data) 50 m apart see each other within 2 s; all states reachable in dev menu                                                      |
| **5. Requests + match**       | Send/accept/decline/cancel, 60 s countdown, limit 3, expiry job, match screen, FCM fallback                                                                                                                                                                                                                                                                   | Full request lifecycle works in foreground and via push                                                                                              |
| **6. Group order**            | Chat with outbox, split, UPI + cash, payment confirm, items to add + Open app, order placed, item unavailable, handover + quick replies, received, leave, host dropout, find more, read-only, ratings, purge                                                                                                                                                  | Two users complete an order end to end; all rules in §13 covered by tests                                                                            |
| **7. Order runs**             | List, create, join with item, leave, reminder, run → group                                                                                                                                                                                                                                                                                                    | Scheduled run reminds and converts into a group                                                                                                      |
| **8. Notifications**          | Inbox, channels, settings toggles, deep links from every notification                                                                                                                                                                                                                                                                                         | Every trigger in §14 works and opens the right screen                                                                                                |
| **9. Settings + safety**      | Edit profile, history, privacy, appearance, help, open-source, blocked users, report/block, delete account (in-app + web), update-required screen, admin endpoints                                                                                                                                                                                            | Play policy checklist passes                                                                                                                         |
| **10. Polish + release**      | Motion pass, accessibility audit, performance profiling, goldens at all sizes, Play listing assets, `docs/play-data-safety.md`, release signing, **closed testing track**                                                                                                                                                                                     | Release AAB on closed testing                                                                                                                        |
| **11. iOS (later)**           | iOS build, Apple Sign-In, APNs, App Store                                                                                                                                                                                                                                                                                                                     | —                                                                                                                                                    |

**Play Store note:** if the Play developer account is a personal account created after 13 Nov 2023, production access requires a closed test with at least 12 testers opted in for 14 continuous days. Plan the hostel pilot users as these testers during Phase 10.

---

## 21. Human action checklist (Claude Code will prompt for these at the right phase)

- [ ] Create GitHub repo `nearbae` (public), push the starting folder.
- [ ] Firebase: create `nearbae-dev` and `nearbae-prod`; enable Google + Email link sign-in; add Android apps (`com.nearbae.app.dev`, `com.nearbae.app`) with SHA-1/SHA-256; download `google-services.json`; enable Firebase Hosting (`nearbae-in.web.app`), App Check (Play Integrity), Crashlytics, Analytics, FCM.
- [ ] MongoDB Atlas: M0 cluster in Mumbai, DB users for dev/prod, network access, connection strings into server `.env` / Render env.
- [ ] Render: account, connect repo, create service from `render.yaml`, set env vars.
- [ ] cron-job.org: ping `/health` every 10 minutes.
- [ ] Gmail: `nearbae.help@gmail.com`.
- [ ] Fill legal placeholders (name, city, dates, email) and get a legal review.
- [ ] Export Figma screens as PNG @2x into `/design` (names matching §12).
- [ ] Play Console: create app, upload signing key setup, store listing, recruit ≥ 12 closed testers.

---

## 22. Open items

- Final copy review for onboarding and empty states (Claude Code drafts in ARB; human approves).
- Admin dashboard (v1 uses admin API only).
- Hindi/Hinglish localization (post-launch).
- Rive animations to replace code-drawn radar/match (optional, post-launch).
- Phone OTP sign-in (post-launch; requires DLT registration for Indian SMS).
