<!-- claude-antigravity-kit -->
# Nearbae — Claude Code rules

Nearbae lets people in the same hostel/PG/flat pool quick-commerce orders so small carts skip the
₹30–50 delivery fee. Flutter app (Android first, iOS-compatible) + NestJS/MongoDB API on Render free,
Firebase Auth/FCM/Hosting. **Source of truth:** `docs/SPEC.md` (load only the sections a task needs).
**Decisions:** `docs/adr/` — ADRs override the spec. Key overrides: **no dev/prod flavors** (one
Firebase project, one app `com.nearbae.app`; build modes debug/profile/release only); web host
**`nearbae-in.web.app`**; email-link sign-in on `nearbae-in.firebaseapp.com`. Tooling map: `docs/tooling.md`.
Screens ↔ Figma PNGs: `docs/design-map.md`.

## Commands (available from Phase 1)
```
melos bootstrap                 # Dart workspace (melos 8 config lives in root pubspec.yaml)
melos run analyze               # very_good_analysis, zero warnings
melos run test                  # unit + widget + golden tests
melos run test:ci               # same, CI goldens only (what GitHub Actions runs)
melos run codegen:api           # swagger_parser + build_runner → packages/api_client
melos run codegen               # build_runner (freezed/json/injectable/router) + gen-l10n
melos run goldens:update        # regenerate alchemist goldens
pnpm install                    # server workspace
pnpm -r lint && pnpm -r test    # ESLint/Prettier + Jest/Supertest
pnpm --filter @nearbae/server openapi:generate-client   # swagger_parser → packages/api_client (never hand-edit)
npx @redocly/cli lint docs/api/openapi.yaml
pnpm --filter @nearbae/web build # legal/delete-account/404 pages → web/public (deploy: firebase deploy --only hosting from web/)
python apps/mobile/tool/gen_launcher_icons.py   # launcher + notification icons from brand/ (ADR 0018)
```
Run the app: `flutter run --dart-define-from-file=config/local.json` from `apps/mobile` (copy `local.example.json`; on a USB phone run `adb reverse tcp:3000 tcp:3000` first).

## Architecture rules
- Monorepo: `apps/mobile`, `apps/server`, `packages/design_system` (+ `widgetbook/`), `packages/api_client`, `web/`.
- App: feature-first + clean architecture — `features/<f>/{data,domain,presentation}`; `core/` for DI, network,
  socket, storage, errors, l10n. `domain/` has no Flutter/dio/Firebase imports.
- Pages are composed **only** from `design_system` atoms → molecules → organisms → templates.
- Server: NestJS modules per spec §6.1; `/v1` prefix; DTOs with class-validator (whitelist + forbid unknown);
  error body `{ "error": { "code", "message", "details" } }`; all business rules (§13) enforced server-side.
- Realtime: Socket.IO pushes server→client only; **all mutations via REST**; every important event also via FCM;
  refetch snapshots after reconnect; ignore out-of-order `group.updated` versions.
- Contract first: change `docs/api/openapi.yaml` / `docs/realtime-events.md` → regenerate client → implement.
- Responsive (§9.7): logical px = Figma px, no screen-size scaling; content max-width 480 at ≥ 600;
  no overflow at 360 wide or 1.3× text scale; text scale clamped 0.9–1.3×.
- Android: minSdk 31, **targetSdk 36** (edge-to-edge enforced — no status/nav bar colors; `PopScope` for back).
- Flutter 3.50: import widgets from `package:material_ui` / `package:cupertino_ui`.

## Conventions
- **Strings:** ARB only (`apps/mobile/lib/l10n/app_en.arb`, keys `feature_screen_element`, each with `@description`).
- **Styling:** design tokens only — no raw colors, `TextStyle`s, paddings, radii or durations in feature code.
- **BLoC:** one Bloc/Cubit per screen/flow; freezed unions for states/events; `droppable` submits,
  `restartable` search, `sequential` chat; cancel subscriptions in `close()`; no logic in widgets.
- **Errors:** repositories return `Result<T, AppFailure>`; Blocs map failures to localized messages.
- **Privacy:** no PII or coordinates in logs/analytics; users only ever see approximate distance.
- **Server:** strict TS (no `any`), pino logging (no `console.log`), TypeScript pinned to 6.x (ADR).
- **Commits:** Conventional Commits (`feat(nearby): …`, `fix(auth): …`, `chore(ci): …`), small and focused.
- **Git (user rule):** create a branch from `main` named `<type>/<kebab-topic>` (e.g. `feat/system-design`)
  before editing. **Claude never runs `git commit`, `git push`, `gh pr` or merges** — it ends work with
  proposed commit messages + file lists; the human reviews, commits, opens the PR and merges.
- Never guess product behaviour: ask, then record the answer as an ADR. Verify package APIs before use.

## Definition of Done (spec §0.3 — run `/dod-check <feature>`)
1. Matches `design/<Screen>.png` at 390×844, or uses §9 tokens and is listed "awaiting design reference".
2. Light + dark correct. 3. Skeleton, empty, error, offline and server-waking states.
4. All text in ARB. 5. Motion tokens; disabled under reduce-motion.
6. A11y: semantic labels, 48 px targets, contrast ≥ 4.5:1, no overflow at 1.3×.
7. Tests: unit (domain + Bloc), widget (pages), golden (components, key screens); server unit + e2e per endpoint.
8. `melos run analyze`, `melos run test`, `pnpm -r lint`, `pnpm -r test` green with zero warnings.
9. Docs updated (README, OpenAPI, realtime events, ADRs).

## Phases, human actions, secrets
- One phase at a time (spec §20): `/phase-start <n>` → build → `/phase-report <n>` → **STOP for approval**.
- When something needs the human (accounts, console settings, SHA keys, env vars), print a
  **`HUMAN ACTION NEEDED`** block with exact numbered steps.
- **Never ask for secrets in chat.** Name the git-ignored file or dashboard field instead
  (`apps/server/.env`, `apps/mobile/config/local.json` / `release.json`, Render env vars). Commit only `*.example` files.
- The `block-secret-commits` hook blocks staging `.env*`, keys, keystores, service accounts, `google-services.json`.

## Antigravity orchestration (Claude = master + evaluator, `agy` = worker)
Hand-offs go only through `.ai-jobs/` files — never chat memory. Details: `.ai-jobs/README.md` (read once per session).
Scripts are PowerShell; call them exactly as written; read `EXIT=`/`RESULT=` lines.

**Routing — decide in this order:**
1. `.ai-jobs/AGY_LIMIT_REACHED` exists and
   `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/agy-run.ps1 -Check` exits 3 → Claude does all
   the work; tell the user once: "Antigravity limit reached until <time>, I'm doing this myself."
2. User said "use antigravity" / "use agy" / `/agy` → delegate (split into job cards of ≤ 20 files); safety rules still apply.
3. Task changes 1–20 files, has a verifiable checklist, no open design decisions, nothing forbidden → delegate.
4. Otherwise → Claude does it, or splits independent well-defined parts into ≤ 20-file job cards.

**Loop:** new-job → fill `JOB_CARD.md` → run → review → verdict.
1. `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/new-job.ps1 "<short title>"` → job folder.
2. Fill `JOB_CARD.md`: goal, exact files in scope, out of scope, steps, acceptance checkboxes, verify commands —
   written for a stranger with zero chat context.
3. `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/agy-run.ps1 <JOB_ID>` (or `<JOB_ID> <round>`).
   Exit `0` ok · `3` limit flag · `75` quota hit · `124` timeout · `1` error. `3`/`75` → Claude takes over;
   `124`/`1` → retry once with a smaller card, then take over.
4. Review with the `agy-reviewer` subagent (fresh context) → `REVIEW-<n>.md`.
5. Verdicts: **PASS** → `status: done`, tell user · **MINOR_FIX** (≤ ~10 lines, no logic) → Claude fixes, notes it
   under "Fixed by Claude" · **REWORK** → `CORRECTION-<n+1>.md` with direct questions + failed criteria, next
   round · **TAKEOVER** after 2 reworks or harmful work → revert via `SNAPSHOT=` in `meta-<n>.env`
   (`git checkout <SNAPSHOT> -- <file>`) and do it. Max 3 rounds total.
6. Report one line per job: what Antigravity did, verdict, what Claude fixed. Never trust its report alone.

**Never delegated (even if asked):** secrets / `.env*` / credentials / keys / tokens; git push, rebase, tag, merge,
publishing, deploys, CI secrets; deleting or bulk-moving files/data, DB migrations on real databases;
auth, payments, permissions or other security-sensitive code; sending messages or acting on external accounts;
running with `--dangerously-skip-permissions`. Claude does those parts or asks the user.
