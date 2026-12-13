# 0029. Phase 2 report follow-ups

- **Status:** Accepted
- **Date:** 2026-12-13
- **Refines:** ADR 0028, ADR 0025 rule 2

## Context
The Phase 2 report raised six open points. The human answered them on 2026-12-13.

## Decision
1. **Legal hardening is deferred to the pre-publish phase.** These items wait until the app is complete and about to ship:
   - compare the bundled terms version with `GET /v1/legal/current`;
   - route to legal acceptance when `LEGAL_ACCEPTANCE_REQUIRED` arrives mid-session;
   - a global legal-acceptance guard;
   - whether name and avatar edits on `PATCH /v1/me` need acceptance.
2. **The per-IP throttle stays at 120 requests a minute.** If shared hostel IPs hit it in the closed test, revisit it.
3. **Write routes check revocation.** `PATCH /v1/me` and `POST /v1/me/legal-acceptance` use `@CheckRevoked()`. Reads keep the cheaper check (no revocation lookup).
4. **The Onboarding and Profile setup layouts stay.** Profile keeps the avatar colour picker. Both are polished towards the Figma frames: alignment, type scale, header and icons.

## Consequences
- A revoked or disabled account can no longer change data. It can still read for up to an hour, until its ID token expires.
- The pre-publish phase must pick up item 1 before release.
