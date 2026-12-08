# 0021. Repository workflow: human-owned commits; the Antigravity kit stays private

- **Status:** Accepted
- **Date:** 2026-12-08
- **Overrides:** SPEC §0.2 ("small, focused commits", read as Claude committing), §4.2 (`scripts/` contents)

## Context
- The owner reviews every change before it enters history.
- The repo already contains a private "claude-antigravity-kit": `CLAUDE.md` orchestration rules, `AGENTS.md`, `.agents/`, `.ai-jobs/`, `scripts/agy-run.ps1`, `scripts/new-job.ps1`, `scripts/sync-plugins.ps1`, `config/`, and the `.claude/` agy agents and command.

## Decision
- **Branches:** Claude creates `<type>/<topic>` branches from `main`, such as `feat/system-design`, `fix/auth-token-refresh` or `chore/ci`, and works only there.
- **Commits:** Claude **never** commits, pushes, opens PRs or merges. At the end of the work, Claude proposes Conventional Commit messages, grouped by files. The owner commits, opens the PR and merges.
- **Antigravity kit:** it stays in place and is **git-ignored by name** in `.gitignore`. The rest of `scripts/` (Nearbae dev scripts) is committed. `CLAUDE.md` is committed, merged with the project rules plus a short orchestration section.

## Consequences
- Phase reports end with a "Proposed commits" section instead of commit hashes.
- New kit files need their own ignore lines.

## Alternatives considered
- Claude committing directly: rejected by the owner.
- Moving the kit to `tools/agy/`: the owner chose not to move it.

## Sources
- Project owner answers, 2026-12-08
