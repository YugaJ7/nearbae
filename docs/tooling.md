# Tooling: Claude Code, ECC and Antigravity

This is the inventory as of **2026-12-08**, taken from the installed files and not from ECC docs. Re-run the inventory when ECC is updated (`/ecc:ecc-guide`, or list `~/.claude/plugins/cache/ecc/ecc/<version>/{agents,commands,skills}`).

## 1. What is installed

| Item | Value |
|---|---|
| Everything Claude Code (ECC) | **2.1.0**, installed as a **plugin**, so names are namespaced: agents `ecc:<name>`, commands `/ecc:<name>` |
| ECC inventory | 67 agents · 94 commands · 281 skills · 21 hooks |
| ECC rule packs (user level) | `~/.claude/rules/ecc/common` + `~/.claude/rules/ecc/typescript`. There is no Dart pack; Dart rules come from the spec, `very_good_analysis` and the project agents |
| ECC MCP | `chrome-devtools` (web only; not used for the Flutter app) |
| Context7 MCP | **Connected** (since 2026-12-09) — `ecc:docs-lookup` works; use it before adding any package or API |
| Other plugins | figma (Figma MCP: design reads), postman |
| Antigravity kit | `agy` 1.5.25 + `scripts/agy-run.ps1`, `scripts/new-job.ps1`, `.ai-jobs/`, agents `agy-dispatcher` / `agy-reviewer`, command `/agy`. Private, git-ignored by name |
| Project agents (`.claude/agents/`) | `flutter-reviewer`, `design-fidelity-checker`, `spec-guardian` |
| Project commands (`.claude/commands/`) | `/phase-start`, `/phase-report`, `/dod-check` |
| Project hooks (`.claude/hooks/`) | `dart-format.js` (PostToolUse) and `block-secret-commits.js` (PreToolUse Bash) |
| Toolchain | Flutter 3.50.2 / Dart 3.14.2 (CI pins the same version, `FLUTTER_VERSION` in `ci.yml`, ADR 0016), Node 26.5.0 (Active LTS line), npm 11.17, Java 21 (Android Studio's JBR locally, Temurin 21 in CI; AGP 9 release lint needs it), gh, firebase-tools 15.19, pnpm + melos (installed by the human 2026-12-08). Docker is not installed and not needed, because Render builds the image |

### ECC pieces this project uses
- **Agents:** `planner`, `architect`, `code-architect`, `code-explorer`, `database-reviewer`, `docs-lookup`, `tdd-guide`, `code-reviewer`, `typescript-reviewer`, `flutter-reviewer` (generic), `dart-build-resolver`, `build-error-resolver`, `security-reviewer`, `silent-failure-hunter`, `pr-test-analyzer`, `type-design-analyzer`, `a11y-architect`, `performance-optimizer`, `refactor-cleaner`, `doc-updater`, `e2e-runner`.
- **Commands:** `/ecc:plan`, `/ecc:feature-dev`, `/ecc:build-fix`, `/ecc:flutter-build`, `/ecc:flutter-test`, `/ecc:flutter-review`, `/ecc:code-review`, `/ecc:security-scan`, `/ecc:test-coverage`, `/ecc:quality-gate`, `/ecc:refactor-clean`, `/ecc:update-docs`, `/ecc:save-session`, `/ecc:resume-session`, `/ecc:learn-eval`, `/ecc:checkpoint`.
- **Skills:**
  - Research: `search-first`, `documentation-lookup`.
  - Design and contracts: `api-design`, `contract-first`, `architecture-decision-records`.
  - Server: `nestjs-patterns`, `backend-patterns`, `coding-standards`, `error-handling`, `docker-patterns`, `deployment-patterns`.
  - App: `dart-flutter-patterns`, `flutter-dart-code-review`, `accessibility`, `motion-foundations`.
  - Quality: `tdd-workflow`, `e2e-testing`, `security-review`, `security-scan`, `verification-loop`.
  - Sessions: `context-budget`, `strategic-compact`, `continuous-learning-v2`.

## 2. Workflow mapping (spec §0.4 → real names)

| Step | Use | When |
|---|---|---|
| Plan a phase or feature | `/phase-start <n>` → `ecc:planner` agent (or `/ecc:plan`) | Start of every phase and feature |
| Architecture and data design | `ecc:architect` / `ecc:code-architect`; `ecc:database-reviewer` (see §4) | Phase 0; any schema or index change |
| Check library APIs | `ecc:docs-lookup` agent (Context7) first; `ecc:search-first` + `ecc:documentation-lookup` + web fetch of pub.dev / npm as fallback | Before adding any package or unfamiliar API |
| Tests first | `ecc:tdd-workflow` skill, `ecc:tdd-guide` agent | Domain, Bloc, every §13 rule on the server |
| Backend conventions | `ecc:nestjs-patterns`, `ecc:backend-patterns`, `ecc:coding-standards`; review with `ecc:typescript-reviewer` | Every server change |
| App conventions | `ecc:dart-flutter-patterns`, `ecc:coding-standards`; review with the **project** `flutter-reviewer` (spec rules) plus `ecc:flutter-reviewer` / `/ecc:flutter-review` (generic) | Every app change |
| Product rules | **project** `spec-guardian` | Every contract change and feature hand-off |
| Visual fidelity | **project** `design-fidelity-checker` + `docs/design-map.md` | Every new screen |
| Fix broken builds | `ecc:dart-build-resolver` / `/ecc:flutter-build` (Flutter, Gradle); `ecc:build-error-resolver` / `/ecc:build-fix` (TypeScript) | Build failures |
| Review | `ecc:code-reviewer` / `/ecc:code-review`, fresh context | End of every feature, before proposing commits |
| Security | `ecc:security-reviewer`, `/ecc:security-scan`, `ecc:security-review` skill | Phases 2, 4, 5, 6, 9, 10 |
| Coverage | `/ecc:test-coverage` | End of every phase (targets in spec §16) |
| E2E | Plan with the `ecc:e2e-testing` skill; **implement with patrol**. `ecc:e2e-runner` is browser-based (Playwright), so it is not for the app | Phases 6 and 10 |
| Clean up | `ecc:refactor-cleaner` / `/ecc:refactor-clean` | Phase 10, and when dead code builds up |
| Docs | `ecc:doc-updater` / `/ecc:update-docs` | End of every phase |
| Context | `ecc:context-budget`, `ecc:strategic-compact`; `/ecc:save-session` at phase end, `/ecc:resume-session` to continue | Long sessions, phase boundaries |
| Learning | `/ecc:learn-eval` (`continuous-learning-v2`) | End of each phase |
| Definition of Done | `/dod-check <feature>` | Before every hand-off |
| Close the phase | `/phase-report <n>`: ends with **proposed commits**; the human commits, opens the PR and merges | End of every phase |

**Parallelism (spec §0.4).** Contracts come first: `docs/api/openapi.yaml` and `docs/realtime-events.md`. After that, the server and app work runs as separate subagents in parallel, and the reviewers (code, security, database, spec-guardian) run in parallel too.

## 3. Hooks: what runs automatically

| Hook | Source | Effect on our work |
|---|---|---|
| `pre:edit-write:gateguard-fact-force` | ECC | Blocks the **first** Edit/Write per file (and destructive or first Bash calls) until Claude states the facts: callers, schemas, the user's instruction. State them and retry. Do **not** disable it |
| `pre:config-protection` | ECC | Blocks weakening linter/formatter configs (e.g. `analysis_options.yaml`, `.eslintrc`). Fix the code, not the rules. Initial creation in Phase 1 may need the facts stated |
| `pre:write:doc-file-warning` | ECC | Warns on non-standard doc files. Warning only; `docs/**` is expected |
| `pre:bash:dispatcher` | ECC | Bash preflight: commit quality, including a secret-*pattern* scan of staged content, push checks |
| `stop:format-typecheck` | ECC | Prettier/Biome + `tsc` on edited **JS/TS only** |
| `stop:check-console-log` | ECC | Flags `console.log` (server code uses pino) |
| `session:start`, `stop:session-end`, `pre:compact`, `stop:evaluate-session`, `stop:cost-tracker` | ECC | Session memory, learning, cost notices |
| `dart-format.js` | **project** | Runs `dart format` on every edited `.dart` file (skips generated `*.g.dart` / `*.freezed.dart`); never fails the tool |
| `block-secret-commits.js` | **project** | Blocks `git add` / `git commit` that would stage `.env*` (except `.env.example`), service-account JSON, keystores and keys, `key.properties`, `google-services.json`, `GoogleService-Info.plist`. Defense in depth: Claude does not commit at all (see §5) |

## 4. Known gaps and workarounds

- **`ecc:docs-lookup` uses Context7**, connected since 2026-12-09. Fall back to `ecc:search-first` + web fetch of primary sources if Context7 has no match. Version facts verified on 2026-12-08 are recorded in ADRs.
- **`ecc:database-reviewer` is PostgreSQL-oriented.** Use it for general index and query reasoning. Check MongoDB-specific points (2dsphere, TTL monitor granularity of about 60 s, partial unique indexes, the Atlas Free cluster's 512 MB) against mongodb.com/docs.
- **No Dart rule pack in ECC.** The project `flutter-reviewer` agent and `very_good_analysis` fill the gap.
- **ECC's format hook is JS/TS only.** The project `dart-format.js` covers Dart.

## 5. Antigravity routing (summary; full rules in `CLAUDE.md` and `.ai-jobs/README.md`)

- Check the limit with `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/agy-run.ps1 -Check`. Exit 3 means Claude does the work.
- **Delegate** when a task changes 1–20 files, has verifiable acceptance criteria and no open design decision, and nothing on the forbidden list. Typical jobs: boilerplate, tests for existing code, sequence diagrams from final contracts, skeleton files.
- **Never delegate:** secrets or `.env*`, git push/merge/tag, deletes and bulk moves, auth, payments and permissions code, deploys, or acting on external accounts.
- Review every job with the `agy-reviewer` agent → PASS / MINOR_FIX / REWORK (max 2) / TAKEOVER.
- **Git rule:** Claude creates `<type>/<topic>` branches from `main` (e.g. `feat/system-design`) and **proposes** commit messages. The human commits, opens PRs and merges.

## 6. MCPs per phase (enable only what the phase needs)

| Phase | MCPs |
|---|---|
| 0 System design | none needed (Context7 optional) |
| 1 Foundation | Context7; figma (read design tokens if the human shares the Figma file) |
| 2–9 Features | Context7; figma for new screens |
| 10 Polish + release | figma; chrome-devtools only for checking the web pages (legal, delete-account) on `nearbae-in.web.app` |

Unrelated connectors (Gmail, Drive, Slack and so on) stay unused. Never send project data or personal details to them.
