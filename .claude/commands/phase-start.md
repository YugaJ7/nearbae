---
description: Start a Nearbae roadmap phase — branch, plan, human actions, task list
argument-hint: <phase number, e.g. 2>
---

Start **Phase $ARGUMENTS** of Nearbae.

1. **Context.** Read `docs/SPEC.md` §20 (scope and "Done when" for Phase $ARGUMENTS), plus only the spec sections that phase needs. Read `docs/adr/README.md` and the ADRs relevant to it. Read `docs/tooling.md`. Run `/ecc:resume-session` if a saved session exists.
2. **Branch.** Make sure the working tree is clean, then create the branch from `main`: `git switch main && git pull --ff-only` (skip the pull if there is no remote), then `git switch -c feat/phase-$ARGUMENTS-<topic>`. Naming is `<type>/<kebab-topic>`. Never commit, push, open PRs or merge. The human does that.
3. **Plan.** Run the `ecc:planner` agent with the phase scope and the relevant ADRs. Ask for:
   - the order of features;
   - the contract-first steps: update `docs/api/openapi.yaml` and `docs/realtime-events.md` first, then regenerate `packages/api_client` with swagger_parser;
   - the backend and Flutter work that can run in parallel;
   - test-first targets for every §13 rule touched (`ecc:tdd-guide`).
4. **Antigravity routing.** For each task, apply `CLAUDE.md` § "Antigravity orchestration":
   - Check the limit with `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/agy-run.ps1 -Check`.
   - Mark each task as Claude / Antigravity / human. The hard safety rules are never delegated.
5. **Library check.** For every new package or unfamiliar API, use the `ecc:search-first` and `ecc:documentation-lookup` skills, with web fetch of pub.dev / npm / the official docs. Context7 is not configured. Record version or API surprises as ADRs.
6. **Human actions.** List everything only the human can do in this phase (§21) in a `HUMAN ACTION NEEDED` block with exact numbered steps. Never ask for secrets in chat; name the git-ignored file or dashboard field instead.
7. **Output** a task list (checkboxes) grouped by: contracts → server → app → tests → docs. Then **wait for the human's go-ahead** before writing code.
