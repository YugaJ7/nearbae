# 02 — First-time Onboarding

Guides a new user through the v1 onboarding order **legal → profile → location → home** (ADR 0031 #1). Circles are switched off in v1 (`CIRCLES_ENABLED=false` on the server, `circlesEnabled=false` in the app) and planned for v2. Notification registration and Socket.IO connect are planned for later phases.

```mermaid
sequenceDiagram
    autonumber
    participant U as User
    participant Web as Web (/join/CODE fallback)
    participant App as App (Flutter)
    participant API as API (NestJS on Render)
    participant DB as MongoDB
    participant SIO as Socket.IO

    Note over U,App: At sign-in, POST /v1/auth/session skips email-domain auto-join in v1<br/>(circles switched off via CIRCLES_ENABLED=false; planned for v2).

    Note over U,App: Step 1 — Legal (needsLegal)
    App->>API: GET /v1/legal/current
    API-->>App: 200 LegalCurrent (termsVersion, privacyVersion)
    U->>App: Confirm 18+ and accept Terms & Privacy
    App->>API: POST /v1/me/legal-acceptance {termsVersion, privacyVersion, ageConfirmed: true}
    API->>DB: Update users.legal + ageConfirmedAt
    DB-->>API: Updated user
    API-->>App: 200 Me

    Note over U,App: Step 2 — Profile (needsProfile)
    U->>App: Enter name, avatar, optional gender (unused in v1), optional UPI ID
    App->>API: PATCH /v1/me {name, avatar, gender, upiId}
    API->>DB: Update user profile
    DB-->>API: Updated user
    API-->>App: 200 Me

    Note over U,API: Step 3 — Circle (v2, switched off in v1; hidden when circlesEnabled=false)
    alt Skip circle step (v2)
        U->>App: Tap "Skip, use location only"
        Note over App: Skip flag saved on device; Home shows "Join a circle" prompt (v2)
    else Join by invite link (https://nearbae-in.web.app/join/CODE — deployed, unused in v1)
        alt App installed (Android App Link, v2)
            U->>App: Open /join/CODE link
            Note over App: PendingInviteCubit validates & persists 8-char Crockford base32 code<br/>across sign-in, legal, and profile (v2)
            App->>API: GET /v1/circle-invites/{code}
            API->>DB: Check inviteAttempts (10/hr) + lookup active circle
            DB-->>API: Circle summary
            API-->>App: 200 Circle
            U->>App: Confirm join
            App->>API: POST /v1/circles/{circleId}/join {code}
            API->>DB: Check inviteAttempts + create verified membership
            DB-->>API: Updated circle + membership
            API-->>App: 200 CircleDetail
        else App not installed (web fallback, ADR 0030 #8 — unused in v1)
            U->>Web: Open https://nearbae-in.web.app/join/CODE
            Web-->>U: Static page: "Open in Nearbae" and "Get it on Google Play"
        end
    else Join by invite code (manual entry, v2)
        App->>API: GET /v1/circle-invites/{code}
        API-->>App: 200 Circle (or 404 CIRCLE_CODE_INVALID / 429 INVITE_ATTEMPTS_LOCKED)
        U->>App: Confirm join
        App->>API: POST /v1/circles/{circleId}/join {code}
        API-->>App: 200 CircleDetail
    else Join by verified email domain (v2)
        App->>API: POST /v1/circles/join-by-email
        API->>DB: Exact match on verified non-webmail domain -> create memberships
        DB-->>API: Joined circles
        API-->>App: 200 {joined} (or 401 EMAIL_NOT_VERIFIED / 409 EMAIL_DOMAIN_NO_MATCH)
    else Search or create a circle (v2)
        App->>API: GET /v1/circles (query / near)
        API-->>App: 200 Circle list
        opt Create new circle (max 3 per 24 h, ADR 0030 #6 — v2)
            App->>API: POST /v1/circles {name, type, city, location, landmark}
            Note over API: emailDomains is NOT accepted here (staff admin only, ADR 0024)
            API->>DB: Record circleCreations + insert circle + creator membership
            API-->>App: 201 CircleDetail (or 429 THROTTLED)
        end
    end

    Note over U,App: Step 3 in v1 — Location (device-only, ADR 0030 #1)
    U->>App: Grant OS location permission (GPS) or handle Location off
    Note over App: Saved on device rounded to 4 dp + optional landmark.<br/>Sent only with an intent or a nearby query (circle search near= is v2).

    Note over U,SIO: Planned for later phases (Phase 4+)
    U->>App: Grant POST_NOTIFICATIONS permission
    App->>API: POST /v1/me/devices {token, platform}
    API->>DB: Upsert deviceTokens
    API-->>App: 204 No Content

    App->>SIO: Connect WSS /v1
    SIO-->>App: Connected (user:{userId})
    App->>API: GET /v1/intents/me
    API-->>App: 200 null / Intent (Home ready)
```

> Location is intentionally device-only (ADR 0030 #1); the server stores no user location.

## References

- **ADRs:** [ADR 0024](../adr/0024-circle-verification-trust.md), [ADR 0025](../adr/0025-security-hardening.md), [ADR 0030](../adr/0030-phase-3-circles-location-decisions.md)
- **OpenAPI paths:**
  - `POST /v1/auth/session` (auto-join via `autoJoinedCircleIds`)
  - `GET /v1/legal/current`
  - `POST /v1/me/legal-acceptance`
  - `PATCH /v1/me`
  - `POST /v1/circles/join-by-email`
  - `GET /v1/circle-invites/{code}`
  - `POST /v1/circles/{circleId}/join`
  - `GET /v1/circles`
  - `POST /v1/circles`
  - `POST /v1/me/devices`
  - `GET /v1/intents/me`
- **Realtime events:**
  - Socket.IO connection to `/v1` (`user:{userId}`)
- **State transitions:**
  - Account: `active` with `needsOnboarding` flags cleared (`docs/state-machines.md` §6)
