# Nearbae — Threat model

Status: **Phase 0 draft, awaiting review**. Scope: the Flutter app, the NestJS API on Render, MongoDB Atlas, Firebase project `nearbae-in`, and the Hosting site `nearbae-in.web.app`.

Method: assets → trust boundaries → abuse cases (STRIDE-tagged). Each threat lists its likelihood (L) and impact (I) on a 1–3 scale, its mitigations, and the residual risk. Mitigations reference spec rules (`SPEC §x`), ADRs and the companion docs. Phase owners are noted so the security-reviewer can check them at the phase gates in spec §0.4: Phases 2, 4, 5–6, 9 and 10.

## 1. Assets

| Asset | Why it matters |
|---|---|
| A1 Live location (intent Point, rounded about 10 m) | Physical safety; stalking risk |
| A2 Identity (name, email, gender, avatar) | Impersonation, harassment, DPDP personal data |
| A3 UPI ID | Payment redirection, spam |
| A4 Money in flight between users (outside the app) | Fraud; Nearbae never holds money (ADR 0011) |
| A5 Chat messages | Harassment evidence; privacy (48 h retention) |
| A6 Firebase ID tokens, App Check tokens, FCM tokens | Account takeover, push spoofing |
| A7 Server secrets (`MONGODB_URI`, service-account JSON) | Full data compromise |
| A8 Admin claim | Moderation powers (suspend, read reports) |
| A9 Circle membership and invite codes | Access to circle-only and women-only intents |
| A10 Reputation (ratings, report counts) | Trust signals; auto-hide after 3 reports |
| A11 Service availability (free tiers) | Abuse can exhaust Render hours or Atlas 512 MB / 100 ops/s |

## 2. Trust boundaries

```mermaid
flowchart LR
  U["User device (untrusted client)"] -- "TB1: HTTPS/WSS + ID token + App Check" --> API["NestJS API (trusted)"]
  API -- "TB2: TLS, DB user" --> DB[("Atlas, 0.0.0.0/0")]
  API -- "TB3: service account" --> FB["Firebase Admin (Auth, FCM, App Check)"]
  U -- "TB4: App Links" --> WEB["Hosting nearbae-in.web.app / .firebaseapp.com"]
  U -- "TB5: UPI intent" --> UPI["Third-party UPI app"]
  U <-. "TB6: people meet in person" .-> U2["Other user"]
```

The client is **always untrusted**. Every rule in spec §13 is enforced on the server (spec §13 header, ADR 0019).

## 3. Abuse cases

### T1 Spam requests (STRIDE: DoS / abuse)

| | |
|---|---|
| Asset | A11, user attention |
| Threat | Mass requests to everyone nearby; request bombing of one user; scripted accounts |
| L / I | 3 / 2 |
| Mitigations | Max **3 pending outgoing** and **20 requests per hour** per user (SPEC §13, domain errors `REQUEST_LIMIT_REACHED` / `REQUEST_RATE_LIMITED`); 60 s expiry; declined or timed-out people are hidden for the rest of that search; global throttler per user and per IP (SPEC §6.2); App Check enforced in release (ADR 0008); block (both directions, immediate `nearby.changed {removed}`); report → auto-hide from nearby after 3 **qualifying** open reports (distinct reporters who shared a group or request with the target in the last 30 days, so sockpuppets cannot brigade; resolving reports unhides, state-machines §8); per-IP throttle runs **before** auth (`trust proxy = 1`), per-user throttle after (ADR 0025) |
| Residual | Low. Multiple Google accounts on one rooted device can bypass the per-user limits. Accepted for v1 and monitored through reports. |

### T2 Fake payment claims (Tampering / Repudiation)

| | |
|---|---|
| Asset | A4 |
| Threat | A joiner marks "sent" without paying; a host claims non-payment after receiving money; a forged UPI success screen |
| L / I | 2 / 2 |
| Mitigations | The app **never** claims success. Only the **host's confirmation** sets `confirmed` (SPEC §13 UPI). `sent` is informational. The host can reject (`payment/reject`, state-machines §4). **Order placed** requires every joiner to be `confirmed` or `cash_agreed`. Amounts are shown in whole rupees from server state. UPI links use the host's UPI ID from the server, never from the client. Ratings tag "Paid on time"; reports have the reason `payment_issue`. |
| Residual | Medium. The disputes happen outside the app (amounts are small, ₹50–300). Terms state that Nearbae is not party to payments. |

### T3 Stalking through location (Information disclosure)

| | |
|---|---|
| Asset | A1 |
| Threat | (a) Reading coordinates from the API; (b) **trilateration** from distances rounded to 5 m by moving a spoofed location and re-querying; (c) learning someone's routine from repeated intents; (d) following a person to the meeting point |
| L / I | 2 / 3 |
| Mitigations | (a) **Device-only user location (ADR 0030 #1):** the app keeps the user's last location on the device (rounded to 4 dp, plus landmark) and sends it only as `near=` on circle search and, from Phase 4, with intents; the server stores no user location. Coordinates are **never** returned or emitted; only `distanceM` rounded to 5 m, the landmark and the circle name (SPEC §13; realtime §5.6). The radar position is synthetic with jitter (SPEC §11). The location is rounded to about 10 m on write and deleted when the intent ends (TTL plus `$unset`, data-model §5). (b) Requires an **active intent** to query nearby; per-user throttling of `GET /v1/nearby`; nearby events are coalesced (2 s) and capped at 30 per minute per viewer. (c) Intents last only 30 minutes; there is no location history; `orderHistory` holds no location. (d) Meeting points must be **public** (SPEC §1.3); women-only and circle-only visibility; block hides both directions. |
| **Accepted risk** | **The 5 m distance rounding is kept as the spec states. The user accepted the trilateration risk on 2026-12-08 (ADR 0019).** The only residual mitigation is the existing rate limiting and throttling above. There is no extra noise, no bucketing and no mock-location detection in v1. Revisit if a report of type `unsafe_behaviour` cites location. |
| Residual | Medium (accepted). |

### T4 Impersonation (Spoofing)

| | |
|---|---|
| Asset | A2, A9 |
| Threat | Using a real person's name or avatar; claiming membership of a circle; a fake "admin" in chat |
| L / I | 2 / 2 |
| Mitigations | Identity comes from Firebase Auth (a verified Google account or email link). Circle verification only by invite code, a **verified** email domain (`email_verified` true) or an admin (data-model `memberships.verifiedBy`). Email domains use **exact equality** (so `evil-abes.ac.in` and `abes.ac.in.evil.com` never match `abes.ac.in`), and public webmail domains (`FREE_MAIL_DOMAINS`, plus any `yahoo.*` prefix; ADR 0024 #2) are denied on both join and admin update (`EMAIL_DOMAIN_NOT_ALLOWED`). The verified badge reflects circle membership only. There are no photo uploads (built-in avatars only, SPEC §3). System messages are server-generated with `type: system` and styled differently. Invite codes are 8-character Crockford base32, compared in constant time (`timingSafeEqual`), regenerable by circle admins. Circle creation is limited to **3 per user per rolling 24 h** (`circleCreations`, failed attempts count; 4th → 429 `THROTTLED`, ADR 0030 #6). The report reason is `fake_profile`. |
| Residual | Low–medium. Display names are free text, so name impersonation is possible inside a circle. Handled by reports. |

### T5 Underage users (legal / DPDP)

| | |
|---|---|
| Asset | Compliance; minors' safety |
| Threat | Users under 18 sign up |
| L / I | 2 / 3 |
| Mitigations | A mandatory 18+ confirmation, stored with a timestamp (`users.legal.ageConfirmedAt`, SPEC §15). Protected APIs return `LEGAL_ACCEPTANCE_REQUIRED` until accepted. The report reason is `underage` → admin deletes the account (privacy policy §Children). |
| Residual | Medium. Self-declaration only; no age verification in v1 (spec decision). |

### T6 Scraping and enumeration (Information disclosure)

| | |
|---|---|
| Asset | A2, A9 |
| Threat | Harvesting users or circles via `GET /v1/nearby` or `/v1/circles?query`, or enumerating ObjectIds |
| L / I | 2 / 2 |
| Mitigations | Every endpoint needs auth (except `/health` and the legal/config reads). App Check is enforced in release. Nearby works only with an active intent, within 100 m, and with block, circle-only and women-only filters. Public profiles never include email or UPI ID; the UPI ID is visible only to fellow group members (OpenAPI privacy rules). Circle search returns name, type, city and member count, never members or the invite code. Invite codes: 10 failed attempts per user per clock hour → 429 `INVITE_ATTEMPTS_LOCKED` (join and preview share an **atomic Mongo counter** in `inviteAttempts` using `$inc` with `upsert: true`, TTL at hour end). Nearby and profiles show only a circle the viewer **shares** (`verifiedCircleName`), because circle name + landmark + distance could locate a stranger's home. Non-members of a group (including members who left) get **404**, not 403, so group ids cannot be probed. Authorization is checked for every ID-based route (membership of the group, ownership of the request). Throttling per user and per IP. |
| Residual | Low. |

### T7 Token theft and session abuse (Spoofing / Elevation)

| | |
|---|---|
| Asset | A6 |
| Threat | A stolen ID token is replayed; a leaked FCM token is used to spam pushes; a socket keeps running after suspension |
| L / I | 1 / 3 |
| Mitigations | ID tokens are short-lived (1 h) and verified with `checkRevoked = true` on the socket handshake, `POST /v1/auth/session`, all admin and dev routes and `DELETE /v1/me`. A deleted or suspended UID is never re-provisioned by `/auth/session`; a suspended user who deletes the account leaves a 1-year tombstone (UID + SHA-256 of the email) that blocks re-registration (ADR 0025). Idempotency keys are scoped per user and route. App Check tokens are **consumed** (replay protection) on request create, payments and reports. TLS everywhere. Tokens never logged (pino redaction; Dio logging only in debug, redacted). Firebase manages refresh tokens; we store no tokens ourselves. FCM tokens are useless without the service account (only the server can send). Suspension or deletion → `session.revoked` + disconnect; the AuthGuard checks `users.status` on every request. App Check binds requests to the genuine app. A maximum of 3 sockets per user. |
| Residual | Low. |

### T8 Compromised admin or secrets (Elevation of privilege)

| | |
|---|---|
| Asset | A7, A8 |
| Threat | The admin's Google account is phished; the service-account JSON leaks via the public repo, a log or chat; the Render env leaks |
| L / I | 1 / 3 |
| Mitigations | The admin claim is set only with the Admin SDK by the human (no API to grant it), **and** it counts only for UIDs listed in the server env `ADMIN_UIDS`; admin routes use `checkRevoked`, so removing an admin takes effect immediately (ADR 0025). The human must use **2-step verification** on the admin Google account. Secrets only in `.env` (git-ignored) and Render env vars; `.gitignore` covers `.env*`, `*service-account*.json`, keystores and `google-services.json`; the project hook `.claude/hooks/block-secret-commits.js` blocks staging them; Claude never asks for secrets in chat (SPEC §0.2). Admin actions are logged with the admin's user ID. Admin endpoints are narrow (reports, suspend); there is no bulk data export. |
| Residual | Low–medium. A single human operator, and no admin audit UI in v1 (SPEC §22). |

### T9 Malicious host takes money and doesn't order (Fraud)

| | |
|---|---|
| Asset | A4 |
| Threat | A host collects UPI payments, then never orders, leaves or goes silent |
| L / I | 2 / 2 |
| Mitigations | Small amounts (one item each). Joiners can choose **cash on handover** (`cash_proposed → cash_agreed`), paying only when the item is in hand. "Order placed" is visible to everyone. Delivery reminders (×3). The host leaving before ordering triggers `host_needed`, and the refund reminder is shown. Thumbs-down ratings and `payment_issue` reports; 3 open reports → hidden from nearby; admin suspend. Circle membership adds social accountability. |
| Residual | Medium (outside the app's control; stated in the Terms). |

### T10 Women-only bypass (Spoofing)

| | |
|---|---|
| Asset | Safety of women-only intents and circles |
| Threat | A man sets `gender = female` to see women-only intents or join a women-only circle |
| L / I | 2 / 3 |
| Mitigations | **Per the user's decision on 2026-12-08 (ADR 0019), gender is self-declared with no extra verification.** Remaining controls: women-only intents also require a **verified circle membership** (circle-only plus invite code or email domain). **Caveat (security review):** any user can create a circle and become its verified admin, so "verified" is partly self-service. Mitigated now: `emailDomains` are set **only by a platform admin** (`admin` claim + UID in `ADMIN_UIDS`, `PATCH /v1/admin/circles/:circleId`), matched by exact equality, and public webmail domains (gmail.com, outlook.com, `yahoo.*`, …) can never auto-verify (`FREE_MAIL_DOMAINS`, ADR 0024). Circle creation is capped at **3 per user per rolling 24 h** (`circleCreations`, ADR 0030 #6), which narrows but does not close this gap. **Decided (ADR 0024, human 2026-12-08):** anyone can create a circle with **no** platform approval, and its members count as verified, so the verified badge, `verifiedOnly` and this women-only control are **self-service**. Circle admins can remove members; the report reason is `fake_profile`, with fast admin suspension; meeting points are public; gender changes are rate-limited (proposed: once per 30 days, logged). |
| Residual | **High (accepted by product decision: self-declared gender + self-service circles, ADR 0019/0024).** The app copy must not over-promise: women-only means "visible to people who say they are women". Flagged for the Phase 9 legal and copy review. |

### T11 Harassment in chat and in person (Repudiation / abuse)

| | |
|---|---|
| Asset | A5, user safety |
| Threat | Abusive messages; continuing contact after the order; showing up uninvited |
| L / I | 2 / 3 |
| Mitigations | Groups are temporary (at most 4 people). The chat goes read-only at close and is purged after 48 h. There are no direct messages outside groups. Block (both directions, permanent). Report with **evidence snapshot**: when a report is filed, the relevant messages are copied into the report and kept until resolved + 30 days (data-model §5), so the 48 h purge doesn't destroy evidence. Message length limit and throttling. Public meeting points; Help & safety page; grievance contact (SPEC §15). |
| Residual | Medium. In-person behaviour is outside the app's control. |

### T12 Exposed database, Atlas open to 0.0.0.0/0 (Information disclosure / Tampering)

| | |
|---|---|
| Asset | All data, A7 |
| Threat | Atlas is internet-reachable because Render free has no static IP (SPEC §3). Credential stuffing or a leaked URI gives full access. |
| L / I | 1 / 3 |
| Mitigations | A strong random DB password (≥ 32 characters); a **least-privilege** DB user (`readWrite` on the app database only, no `atlasAdmin`); a separate DB user and database for local development; TLS enforced (SRV URI); the URI only in Render env / `.env`; Atlas alerts on connection spikes; no PII in logs means log leaks are low value; rotate credentials on any suspicion (runbook in Phase 1 README). |
| Residual | Low–medium (inherent to the free tier). |

### T13 Additional threats

| ID | Threat | Mitigation | Residual |
|---|---|---|---|
| T13a | Injection (NoSQL operator injection such as `{"$gt": ""}`) | `ValidationPipe` with whitelist and `forbidNonWhitelisted`; DTO types; Mongoose `sanitizeFilter: true`; no raw user objects in queries | Low |
| T13b | XSS / markdown injection in the legal viewer or chat | Chat renders plain text; legal markdown is our own static content; the web pages use static hosting with CSP headers in `firebase.json` | Low |
| T13c | Deep-link hijack (another app claims `nearbae-in.web.app`) | Verified Android App Links (`autoVerify`, `assetlinks.json` with the release and upload SHA-256); the email link also requires the pending email | Low |
| T13d | Malicious invite links / phishing pages | Invite links only on `nearbae-in.web.app/join/CODE`; the app validates the code with the server | Low |
| T13e | UPI link manipulation | The UPI URI is built in the app from server data (`pa`, `pn`, `am`), with amounts as integers; `tn` is fixed text | Low |
| T13f | Resource exhaustion of free tiers | Throttling, App Check, payload limits (16 KB socket, body limits), TTLs, a storage alert above 300 MB | Medium |
| T13g | Seed/dev routes or App Check off in production | **Fail closed (ADR 0025):** the server refuses to boot if `ENABLE_DEV_ROUTES=true` or `APP_CHECK_ENFORCE=false` unless `NODE_ENV` is `development`/`test` **and** the `RENDER` env var is unset (Render sets `RENDER` on every service, so a forgotten `NODE_ENV` cannot open them). `.env.example` defaults to the safe values. Dev routes additionally require the `admin` claim plus `ADMIN_UIDS` | Low |
| T13h | Debug App Check provider in release / leaked debug token | `kDebugMode` gate; CI check that the release build does not reference `AndroidDebugProvider`. Because there is one Firebase project, debug tokens are valid against production: register them only for **named developer devices**, rotate them (at least each phase, and immediately if one leaks), and rely on token **consumption** on request create, payment and report (ADR 0025) | Low–medium |
| T13i | Lock-screen exposure of names, distance and chat text in pushes | Every push sets Android `visibility: PRIVATE`; app-rendered notifications carry a generic public version ("New activity on Nearbae"); the §14 copy shows only after unlock (realtime-events §6) | Low |
| T13j | Ex-member keeps reading a group or the host's UPI ID | Members who left get 404 on the group and its messages, and are removed from the `group:` room; `hostUpiId` is pinned per group and returned only to current active members (ADR 0025) | Low |

## 4. Data protection (DPDP Act 2023, privacy policy v1.0)

### 4.1 Retention: privacy policy ↔ implementation

| Data (privacy policy wording) | Policy retention | Implementation | Source |
|---|---|---|---|
| Name, email, avatar | Until account deletion | `users`; soft delete immediately, `account.purge` within 7 days | data-model 2.1, §5 |
| Gender (optional) | Until changed or deleted | `users.gender` | 2.1 |
| UPI ID (optional) | Until removed or deleted | `users.upiId`; shown only to group members | 2.1 |
| Circle membership | Until leaving or deletion | `memberships` | 2.3 |
| Approximate location + landmark | **Deleted 30 min** after posting, or on stop | `$unset location` on the terminal transition + TTL `intents.expiresAt` | §5 |
| Order posts | Deleted 30 min after posting | Intent TTL | §5 |
| Requests, group chats, payment status, handover details | **Deleted 48 h after the order closes** | `group.purge` job (messages → chat-derived inbox rows → requests → group) + TTL backups. There is **no** timer-based close after ordering (ADR 0023): an ordered group closes only when every active member marks received, so its data lives until then, and the 48 h clock starts at close. This is consistent with the policy wording "48 hours after the order closes". Pre-order groups still close structurally (host dropout 10 min, last joiner leaves) | ADR 0020, ADR 0023 |
| **Order history (slim)** | **Not yet in the policy: human action** | `orderHistory`, kept until account deletion | ADR 0020, ADR 0022 |
| Ratings | Until account deletion (totals shown) | `ratings` + `users.stats`. **The 90-day TTL proposed in data-model §5 conflicts with the policy and must not be applied unless the policy changes.** | data-model §4/§5 |
| Notification token | Until sign-out or deletion | `deviceTokens` + 60-day staleness TTL | 2.13 |
| Terms acceptance | Until account deletion | `users.legal` | 2.1 |
| Reports and blocks | Up to 1 year | `reports` (evidence removed 30 days after resolution, proposed); `blocks` TTL 1 year, paused while an open report links the pair; `accountTombstones` (suspended only) TTL 1 year | 2.10, 2.11, 2.17 |
| Inbox notifications | 30 days | 30-day TTL; chat-derived rows are deleted earlier, with the chat, by `group.purge` | 2.12 |

### 4.2 Rights and consent
- **Consent:** age, Terms and Privacy at sign-up, with version and timestamp stored; re-consent on a version change (SPEC §15).
- **Access and correction:** profile screens and `GET`/`PATCH /v1/me`; order history through `GET /v1/me/orders`.
- **Erasure:** in-app Delete account (`DELETE /v1/me`) or the web page `nearbae-in.web.app/delete-account`. Soft delete is immediate; personal data is purged within 7 days; only anonymised aggregate counts remain (SPEC §13).
- **Grievance:** the contact address is shown in Help & safety, the legal pages and the Play listing.

### 4.3 PII in logs and analytics
- **Server logs (pino):**
  - Redaction paths: `req.headers.authorization`, `req.headers["x-firebase-appcheck"]`, `*.email`, `*.upiId`, `*.location`, `*.coordinates`, `*.body` (messages).
  - Logs carry user ObjectIds only. Request bodies are not logged.
- **App logs:** Dio logging only in debug and redacted; no `print` of tokens.
- **Crashlytics:** the user identifier is the opaque user ID; custom keys contain no PII.
- **Analytics:** only the spec §19 events and parameters (method, platform, radius, group size, fee saved), with no names, emails or locations. Collection is off in debug builds (one Firebase project, ADR 0014).
- **FCM payloads:** they contain names and item text needed for the notification copy (SPEC §14); they never contain coordinates, email or UPI ID. They are marked `visibility: PRIVATE`, so the content is hidden on a secure lock screen (T13i).

## 5. Security checklist per phase (for security-reviewer)

| Phase | Must verify |
|---|---|
| 2 Auth | AuthGuard on every route, `checkRevoked` on the socket, App Check, legal gate, token redaction |
| 4 Location | No coordinates in any response or event; rounding on write; TTL + `$unset`; nearby throttling; filters (block, circle-only, women-only, mutual radius) |
| 5–6 Requests and payments | Limits 3 / 20; authorization on every group/member ID; payment state guards; UPI built from server data; idempotency keys |
| 9 Deletion and safety | Soft delete hides everywhere immediately; purge cascade; report evidence snapshot; admin claim checks |
| 10 Release | No secrets in the repo (`pnpm audit`, secret scan); `ENABLE_DEV_ROUTES=false`; release built without the debug provider; assetlinks SHA-256 |
