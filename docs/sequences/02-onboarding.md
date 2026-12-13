# 02 — First-time Onboarding

Guides a new user through legal acceptance (18+ and Terms/Privacy) and profile setup (implemented in Phase 2). Circle verification, location permission, notification registration, and Socket.IO connect are planned for later phases before reaching the full Home experience.

```mermaid
sequenceDiagram
    autonumber
    participant U as User
    participant App as App (Flutter)
    participant API as API (NestJS on Render)
    participant DB as MongoDB
    participant SIO as Socket.IO

    Note over U,App: Triggered when POST /v1/auth/session returns needsOnboarding flags

    Note over U,App: Phase 2 implemented steps (needsLegal, needsProfile)

    App->>API: GET /v1/legal/current
    API-->>App: 200 LegalCurrent (termsVersion, privacyVersion)
    U->>App: Confirm 18+ and accept Terms & Privacy
    App->>API: POST /v1/me/legal-acceptance {termsVersion, privacyVersion, ageConfirmed: true}
    API->>DB: Update users.legal + ageConfirmedAt
    DB-->>API: Updated user
    API-->>App: 200 Me

    U->>App: Enter name, avatar, gender, optional UPI ID
    App->>API: PATCH /v1/me {name, avatar, gender, upiId}
    API->>DB: Update user profile
    DB-->>API: Updated user
    API-->>App: 200 Me

    Note over U,SIO: Planned for later phases (not yet wired in Phase 2)

    alt Join via email domain auto-join (when email_verified is true)
        App->>API: POST /v1/circles/join-by-email
        API->>DB: Match verified email domain -> create memberships
        DB-->>API: Joined circles
        API-->>App: 200 joined circles
    else Join via invite link / code (https://nearbae-in.web.app/join/CODE)
        App->>API: GET /v1/circle-invites/{code}
        API->>DB: Lookup invite code
        DB-->>API: Circle summary
        API-->>App: 200 CircleInvitePreview
        U->>App: Confirm join
        App->>API: POST /v1/circles/{circleId}/join {inviteCode}
        API->>DB: Create verified membership, increment memberCount
        DB-->>API: Membership
        API-->>App: 200 / 201 joined
    else Search or create a circle
        App->>API: GET /v1/circles (query / near)
        API-->>App: 200 Circle list
        opt Create new circle
            App->>API: POST /v1/circles {name, type, city, location, landmark, emailDomains, womenOnly}
            API->>DB: Insert circle + creator membership
            API-->>App: 201 CircleDetail
        end
    end

    U->>App: Grant OS location permission (GPS)
    Note over App: Location is kept on-device during onboarding, sent only transiently in GET /v1/circles or later in POST /v1/intents

    U->>App: Grant POST_NOTIFICATIONS permission
    App->>API: POST /v1/me/devices {token, platform}
    API->>DB: Upsert deviceTokens
    API-->>App: 204 No Content

    App->>SIO: Connect WSS /v1
    SIO-->>App: Connected (user:{userId})
    App->>API: GET /v1/intents/me
    API-->>App: 200 null / Intent (Home ready)
```

NOTE: gap — There is no dedicated endpoint in `docs/api/openapi.yaml` to save a user's location during onboarding; location is only requested via OS permission and later sent when posting an intent (`POST /v1/intents`) or searching nearby circles (`GET /v1/circles`).

## References

- **OpenAPI paths:**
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
