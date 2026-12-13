# 0030. Phase 3: circles and location decisions

- **Status:** Accepted
- **Date:** 2026-12-14
- **Extends:** SPEC §1.5, §6.3 (Circles), §12 (circles, location), ADR 0024, ADR 0028 item 1

## Context
Phase 3 builds circle search and join (invite code, college email domain), new circles, invite links,
women-only circles and the location step. The spec, the contract and the Figma frames disagree or are silent on
several points. The human answered them on 2026-12-14.

## Decision
1. **Location stays on the device.** The app keeps the last fix, rounded to 4 decimals (~10 m), plus the landmark.
   It is sent only as `near=` on circle search and, from Phase 4, with intents. The server stores no user location.
   "Has a location" (Phase 3 done-criterion) means a saved location on the device.
2. **The circle step can be skipped** ("Skip, use location only"). The skip is remembered on the device. A skipped
   user reaches Home unverified, and Home shows a "Join a circle" prompt. The onboarding order is
   legal → profile → circle (skippable) → location → home.
3. **Invite codes stay 8-character Crockford base32** (contract, ADR 0025 #11). The 6-character examples in the
   designs are replaced with 8-character ones.
4. **Request a new circle** adds a **City** field and an optional **Landmark** field to the Figma form. The circle's
   location comes from "use current location" on that screen. The contract is unchanged.
5. **The "Women-only search" toggle** on the Women-only circle screen writes `settings.womenOnlyRadar` through
   `PUT /v1/me/settings` (female users only, `WOMEN_ONLY_NOT_ALLOWED` otherwise).
6. **Circle creation limit:** 3 circles per user per rolling 24 h; the 4th returns 429 `THROTTLED`.
7. **Join by email domain runs automatically** at `POST /v1/auth/session` (fills `autoJoinedCircleIds`), and also on
   `POST /v1/circles/join-by-email`. *(Default chosen by Claude, stated to the human.)*
8. **`/join/CODE` web fallback** is a static page with "Open in Nearbae" and "Get it on Google Play".
   *(Default chosen by Claude, stated to the human.)*
9. **Location can be skipped.** When location is unavailable (permission denied, services off or a timeout), the
   Location off view offers "Skip for now", which goes to Home. The skip is remembered on the device, and the app
   asks for location again when a feature needs it (Phase 4 intents). Nobody is stuck in onboarding.
   *(Human, 2026-12-14, after the Phase 3 security review.)*

## Consequences
- No new server PII: coordinates exist on the server only inside circles (rounded) and, later, live intents.
- Unverified users can use the app; circle-only features stay hidden for them.
- Hosting must be redeployed once for the `/join/CODE` page.
- The creation limit narrows (but does not close) the "self-verified" gap accepted in ADR 0024.
- The webmail denylist (ADR 0024 #2, `appConfig.freeMailDomains`) ships as a server constant
  (`FREE_MAIL_DOMAINS`); making it admin-editable waits for the admin tooling.
- Invite preview hides a women-only circle from users who are not `female` (403 `WOMEN_ONLY_NOT_ALLOWED`).

## Alternatives considered
- Server-side user location with a 30-minute TTL, or a permanent home point: more PII at rest for no Phase 3 gain.
- A mandatory circle step: conflicts with the design and blocks users whose hostel has no circle yet.
- 6-character codes: shorter, but needs a contract change and weakens brute-force margin.
