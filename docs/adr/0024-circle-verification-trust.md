# 0024. Circle verification: who can make someone "verified"

- **Status:** Accepted (human decision on circle approval, 2026-12-08)
- **Date:** 2026-12-08
- **Extends:** SPEC §1.5, §6.3 (Circles), ADR 0019 #10–#11

## Context
"Verified" means "verified member of at least one circle" (ADR 0019 #11). It drives the badge, the verified-only privacy toggle, circle-only intents and is the main compensating control for women-only spaces (threat model T10). The security review found that this is partly **self-service**: any user can create a circle and becomes its verified admin, and if the creator could set `emailDomains`, a circle with `gmail.com` would auto-verify everyone.

## Decision
1. **Accepted:** only a **platform admin** (custom claim `admin` + `ADMIN_UIDS`, ADR 0025) can set a circle's `emailDomains`, through `PATCH /v1/admin/circles/{circleId}`. `POST /v1/circles` no longer accepts `emailDomains`.
2. **Accepted:** public webmail domains can never auto-verify. The list lives in `appConfig.freeMailDomains` (gmail.com, googlemail.com, yahoo.*, ymail.com, rediffmail.com, outlook.com, hotmail.com, live.com, msn.com, icloud.com, me.com, proton.me, protonmail.com, aol.com, zoho.com, gmx.com, mail.com, yandex.com; admin-editable). `join-by-email` treats them as no match; the admin endpoint rejects them (`EMAIL_DOMAIN_NOT_ALLOWED`).
3. **Accepted (human, 2026-12-08): anyone can create a circle, with no platform approval.** The creator becomes its admin and a verified member immediately; members who join by invite code are verified as before.

## Consequences
- Email-domain verification is now trustworthy (admin-curated institutional domains only).
- Invite-code verification remains as strong as the circle admin's discretion; brute force is limited by the invite lockout (ADR 0025).
- **"Verified" is self-service.** The verified badge, the `verifiedOnly` privacy toggle and the women-only control (threat model T10) can be obtained by creating a circle and inviting oneself or friends. The residual risk is **higher** and is accepted by product decision; app copy must describe "verified" as "member of a circle", not as an identity check.
- If abuse appears in the pilot, the rejected option can be added later: `circles.status = pending`, an admin approve endpoint and a "pending" state on the circle screens.

## Alternatives considered
- New circles stay pending until a platform admin approves them: rejected by the human (manual admin work in v1, slows the pilot).

## Sources
- Security review (HIGH #1), 2026-12-08
