# 0025. Security hardening from the Phase 0 review

- **Status:** Accepted
- **Date:** 2026-12-08
- **Extends:** SPEC §6.2, §13 (Safety), ADR 0008, ADR 0014

## Context
The Phase 0 security and spec-guardian reviews found design gaps: settings that fail open, revoked tokens accepted for up to 1 h, rate limits keyed before authentication, lock-screen exposure, group authorization leaks, report brigading and retention drift. One Firebase project (ADR 0014) also means debug App Check tokens work against production.

## Decision
1. **Fail closed at boot.** The server refuses to start if `ENABLE_DEV_ROUTES=true` or `APP_CHECK_ENFORCE=false` while `NODE_ENV` is not `development`/`test`, **or** while the `RENDER` env var is set. Dev routes also require the admin claim. `.env.example` ships the safe values.
2. **Revocation.** `verifyIdToken(token, checkRevoked = true)` on `POST /v1/auth/session`, `/v1/admin/*`, `/v1/dev/*`, `DELETE /v1/me` and the socket handshake.
3. **Admins.** The `admin` custom claim counts only if the UID is also in the server env `ADMIN_UIDS`.
4. **No re-provisioning.** `/auth/session` never recreates a profile for a UID whose user is `deleted` or `suspended`. A suspended user who deletes the account leaves an `accountTombstones` row (UID + SHA-256 of the email, 1 year, matching "Reports and blocks: up to 1 year") that blocks re-registration.
5. **Rate limiting.** Per-IP limits run before authentication with Express `trust proxy = 1` (Render's single hop); per-user limits after. The socket handshake has an IP limit of 60/min (campus NAT) before token verification.
6. **App Check.** Debug tokens only for named developer devices, rotated; tokens are **consumed** (replay protection) on request create, payments and reports.
7. **Push privacy.** Every push uses Android `visibility: PRIVATE`; app-rendered notifications carry the generic public version "New activity on Nearbae".
8. **Circle exposure.** `verifiedCircleName` shows only a circle the viewer shares with that user, else `null`.
9. **Group authorization.** Non-members, including members who left, get **404** (not 403). `hostUpiId` is pinned on the group when the host is set and is returned only to current active members. `Idempotency-Key` is scoped per user and route and kept 24 h (`idempotencyKeys`). The `NOT_GROUP_MEMBER` error code is removed.
10. **Report brigading.** Only reports from users who shared a group or a request with the target in the last 30 days count toward the 3-report auto-hide. Resolving a report decrements the count and can unhide (state-machines §8).
11. **Invite codes.** 10 failed codes per user per hour (join + preview) → `INVITE_ATTEMPTS_LOCKED`.
12. **Blocks retention.** Blocks expire after 1 year (privacy policy), paused while an open report links the pair; the blocker is not notified on expiry. Blocks apply to run joins and run start (the later joiner of a blocked pair is dropped).

## Consequences
- New collections: `accountTombstones`, `idempotencyKeys`. New error codes: `INVITE_ATTEMPTS_LOCKED`, `EMAIL_DOMAIN_NOT_ALLOWED`. New env: `ADMIN_UIDS`.
- Slightly more server work per sensitive call (revocation check, App Check consume); acceptable at pilot scale.
- Open for the human: whether a block should also take effect inside a group the two users already share (today it does not).

## Sources
- Security review and spec-guardian review, 2026-12-08; `web/legal/privacy.md`
