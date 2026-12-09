---
description: Close a Nearbae phase — checks, reviews, docs, session save, end-of-phase report with proposed commits
argument-hint: <phase number>
---

Finish **Phase $ARGUMENTS** and produce the end-of-phase report (spec §0.1).

1. **Checks.** Run them and paste the real output (from Phase 1 on):
   - `melos run analyze`
   - `melos run test`
   - `pnpm -r lint`
   - `pnpm -r test`
   - `/ecc:test-coverage`. Targets: app domain + Bloc ≥ 90 %, app overall ≥ 80 %, server ≥ 80 %.
   - Contract checks: `npx @redocly/cli lint docs/api/openapi.yaml`, plus a regenerate-client diff check.
   - In Phase 0, only the docs checks apply: Redocly lint and Mermaid render.
2. **Reviews.** Run these in parallel, each in a fresh context:
   - `ecc:code-reviewer` (or `/ecc:code-review`);
   - `ecc:typescript-reviewer` for server changes;
   - the project `flutter-reviewer` for app changes;
   - `ecc:security-reviewer` in Phases 2, 4, 5, 6, 9 and 10;
   - `ecc:database-reviewer` for any schema or index change. It is Postgres-oriented, so check MongoDB specifics yourself;
   - the project `spec-guardian`;
   - the project `design-fidelity-checker` for new screens.
   Fix CRITICAL and HIGH findings, then re-run the checks.
3. **Definition of Done.** Run `/dod-check` for each feature of the phase.
4. **Docs.** Run `/ecc:update-docs` and confirm that the README, OpenAPI, `docs/realtime-events.md` and ADRs (with an updated `docs/adr/README.md` index) are current.
5. **Learn and save.** Run `/ecc:learn-eval` (project patterns and mistakes), then `/ecc:save-session`.
6. **Report.** Use exactly these headings:
   - **Built:** features and endpoints.
   - **How to run:** commands.
   - **Tests:** pass/fail counts and coverage numbers.
   - **Screenshots:** golden paths for new screens, light and dark.
   - **Known issues.**
   - **Questions for the human.**
   - **HUMAN ACTION NEEDED:** if any.
   - **Proposed commits:** small Conventional Commits, each with its message and the exact file list. The human reviews, commits, opens the PR and merges; **do not run `git commit`, `git push` or `gh pr`.**
   - **Release:** check the schedule in ADR 0027, item 8. Before Phase 8, write "No release yet". From Phase 8 on, name the version due (Phase 8 → `0.1.0`, Phase 9 → `0.2.0`, each Phase 10 closed-test build → the next `0.x.0`, `1.0.0` when live on Play), plus `git tag --sort=-v:refname | head -1` as the last release. Give the human these steps, to run after the PR is merged: Actions → **release** → **Run workflow** → branch `main` → version; or `gh workflow run release.yml --ref main -f version=<version>`; then approve the `release` environment. **Never trigger the workflow or create a tag yourself.**
7. **STOP** and wait for approval before the next phase.
