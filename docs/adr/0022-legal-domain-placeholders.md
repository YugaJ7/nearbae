# 0022. Legal drafts: domain change and placeholders are edited by the human

- **Status:** Accepted
- **Date:** 2026-12-08

## Context

- SPEC §15 says: "Do not edit legal wording; only render it." Placeholders in `[brackets]` are filled by the human.
- The legal drafts link to `nearbae.web.app`, which is unavailable. The site is `nearbae-in.web.app` (ADR 0010).

## Decision

Claude does not edit `web/legal/*.md`. The human makes these changes:

1. `web/legal/terms.md` line 13: the Privacy Policy link → `https://nearbae-in.web.app/privacy`.
2. `web/legal/terms.md` line 83: the delete-account link → `https://nearbae-in.web.app/delete-account`.
3. `web/legal/privacy.md` line 82: the delete-account link → `https://nearbae-in.web.app/delete-account`.
4. Fill the placeholders `[Your full name]`, `[City]`, `[City, State]`, `[City, State, India]`, `[DD Month YYYY]` and `[grievance email]` (= `nearbae.help@gmail.com`, SPEC §15).
5. Add the order-history row (ADR 0020).
6. Get a legal review (SPEC §21).

## Consequences

- Until these are done, the legal pages are not ready for release. Phase 1 deploys them, so this must be finished before that deploy.

## Alternatives considered

- Claude making the edits: forbidden by SPEC §15.

## Sources

- docs/SPEC.md §15, §21
- ADR 0010, ADR 0020

**Progress (2026-12-09):** steps 1–3 are done; in step 4 the name, city and effective date are filled. `[City, State]`, `[City, State, India]` and `[grievance email]` are still open, as are steps 5 and 6.

**Deferred (2026-12-09, human decision):** the remaining placeholders, the legal review and the Firebase Hosting deploy of the legal pages move to the Play Store release preparation (Phase 10). Phase 1 ships the build pipeline only (`pnpm --filter @nearbae/web build`), so "legal pages live" is not met in Phase 1.
