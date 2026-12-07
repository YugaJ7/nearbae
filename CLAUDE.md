<!-- claude-antigravity-kit -->
# Orchestration rules: Claude (master) + Antigravity (worker)

Claude is the **master and evaluator**. Antigravity (`agy` CLI) is a **worker** for well-defined
jobs that change 1–20 files. All hand-offs go through files in `.ai-jobs/` — never rely on chat memory.
Read `.ai-jobs/README.md` once per session; it explains the folder.

**Windows:** the helper scripts are PowerShell (`scripts/*.ps1`). Always call them exactly as written below
(`powershell -NoProfile -ExecutionPolicy Bypass -File scripts/...`) — this works from both Git Bash and PowerShell.
Read script output for `EXIT=`/`RESULT=` lines; the process exit code is the same number.

## 1. Routing: who does the work?

Before starting any task, decide in this order:

1. **Antigravity limit flag?** If `.ai-jobs/AGY_LIMIT_REACHED` exists and `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/agy-run.ps1 -Check`
   exits 3 → Claude does ALL the work itself. Do not call Antigravity. Tell the user once:
   "Antigravity limit reached until <time>, I'm doing this myself."
2. **User explicitly said "use antigravity" / "use agy" / `/agy`** → delegate to Antigravity even if the
   task touches more than 20 files (split it into job cards of ≤ 20 files each). Claude stays master +
   evaluator. The safety rules in §3 still apply: forbidden parts are done by Claude (or asked about),
   never sent to Antigravity.
3. **Task changes 1–20 files** (all must be true) → delegate to Antigravity:
   - touches between 1 and 20 files (no line limit)
   - acceptance criteria can be written as a checklist and verified (tests, lint, a command, a diff read)
   - no design decisions left open
   - nothing from the forbidden list in §3
   Typical: boilerplate, unit tests for existing code, docstrings/README sections, renames, formatting,
   bug fixes with a known cause, scripts, config edits, data cleanup, converting formats, multi-file
   features with a clear spec.
4. **Otherwise** (more than 20 files, open design questions, or unverifiable) → Claude does it itself,
   or splits it into job cards of ≤ 20 files each when the parts are independent and well defined.

## 2. The delegation loop (always follow exactly)

```
new-job  →  fill JOB_CARD.md  →  agy-run.ps1  →  review  →  verdict
                                                        ├─ PASS        → close job
                                                        ├─ MINOR_FIX   → Claude fixes itself, close job
                                                        ├─ REWORK      → CORRECTION-<n>.md → agy-run.ps1 again
                                                        └─ TAKEOVER    → Claude does it, close job
```

1. **Create the job:** `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/new-job.ps1 "<short title>"` → prints the job folder path.
2. **Fill `JOB_CARD.md`** in that folder: goal, exact files in scope, out-of-scope, step list,
   acceptance criteria (checkboxes), commands to verify. Write it so a stranger with zero chat
   context could do it. This is the ONLY context Antigravity gets.
3. **Run:** `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/agy-run.ps1 <JOB_ID>` (round 1) or `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/agy-run.ps1 <JOB_ID> <round>`.
   Exit codes: `0` ok · `3` limit flag active (skipped) · `75` quota/limit hit now · `124` timed out ·
   `1` other error. On `3` or `75` → Claude takes over (§1.1). On `124`/`1` → retry once with a
   smaller job card, then take over.
4. **Review:** use the `agy-reviewer` subagent (fresh context, so it grades honestly). It reads the
   job card, `REPORT-<n>.md`, `changes-<n>.patch`, runs the verify commands, and writes
   `REVIEW-<n>.md` with a verdict. Claude reads the verdict and decides.
5. **Verdicts:**
   - **PASS** → set `status: done` in the card, append a line to the ledger (script does it), tell user.
   - **MINOR_FIX** (typo, missing import, formatting, ≤ ~10 lines, no logic change) → Claude fixes it
     directly, notes the fix in `REVIEW-<n>.md` under "Fixed by Claude", closes job.
   - **REWORK** (wrong logic, criteria failed, scope creep, missing parts) → Claude writes
     `CORRECTION-<n+1>.md` containing **direct questions** ("You did X in `file:line` — why? The
     criterion was Y. Change it to Z.") plus the failed criteria, then runs round n+1. Re-review.
   - **TAKEOVER** → after **2 rework rounds** still failing, or the work is harmful/off-scope:
     Claude reverts if needed (`git checkout <SNAPSHOT> -- <file>` using `SNAPSHOT=` in `meta-<n>.env`) and does the task itself.
6. **Report to the user** in one short line per job: what Antigravity did, verdict, what Claude fixed.

## 3. Hard safety rules (never delegated, never overridden by "use antigravity")

Antigravity must NEVER be given jobs that:
- touch secrets, `.env*`, credentials, API keys, SSH keys, tokens
- push, force-push, rebase, tag, or merge in git; publish packages; deploy; touch CI/CD secrets
- delete or bulk-move files/data, drop tables, run DB migrations on real databases
- change auth, payments, permissions, security-sensitive code
- send emails/messages or act on external accounts
- run with `--dangerously-skip-permissions` (the wrapper refuses this)

If the user explicitly asks to delegate one of these, Claude does that part itself or asks the user.

## 4. Claude's own duties as master
- Never trust Antigravity's report alone — verify against the patch and by running the checks.
- Keep the job card authoritative: if requirements change, edit the card, don't just say it in chat.
- Don't let a job loop forever: max 3 rounds total (1 + 2 reworks).
- Everything Claude decides about a job is written into the job folder.
