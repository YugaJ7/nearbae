# 01 — Sign-in (Google & Email Link)

Authenticates the user with Firebase Auth (either via `google_sign_in` v7 or passwordless email link) and exchanges the Firebase ID token for a backend session at `POST /v1/auth/session`. Legal acceptance and profile setup are shown when `needsOnboarding` flags are set (see [02-onboarding.md](02-onboarding.md)). FCM device registration and Socket.IO `/v1` connect are planned for later phases.

```mermaid
sequenceDiagram
    autonumber
    participant U as User
    participant App as App (Flutter)
    participant FA as Firebase Auth
    participant API as API (NestJS on Render)
    participant DB as MongoDB
    participant SIO as Socket.IO

    App->>API: GET /v1/app/config (X-App-Version)
    API-->>App: 200 AppConfig (minSupportedVersion, webUrls)

    alt Google sign-in (google_sign_in 7)
        Note over App: GoogleSignIn.instance.initialize(serverClientId) lazily on first sign-in
        U->>App: Tap "Continue with Google"
        App->>App: GoogleSignIn.instance.authenticate() -> idToken
        App->>FA: signInWithCredential(GoogleAuthProvider.credential(idToken))
        FA-->>App: Firebase User + ID token
    else Email-link sign-in
        U->>App: Enter email and tap "Continue with email"
        App->>FA: sendSignInLinkToEmail(url: https://nearbae-in.web.app/auth/email-link, handleCodeInApp: true)
        FA-->>U: Email with link (served from nearbae-in.firebaseapp.com/__/auth/links)
        App->>App: Store pending email (PendingEmailCubit / secure storage)
        U->>App: Tap link -> Android App Link opens App
        App->>FA: isSignInWithEmailLink(link)
        alt Invalid or expired link
            App-->>U: Show link expired / invalid screen
        else Valid link
            alt Pending email present on device
                App->>App: Read pending email from PendingEmailCubit
            else Opened on another device (no pending email)
                App-->>U: EmailLinkNeedsEmail -> ask for email again
                U->>App: Re-enter email
            end
            App->>FA: signInWithEmailLink(email, link)
            FA-->>App: Firebase User + ID token
        end
    end

    App->>API: POST /v1/auth/session (Bearer Firebase ID token, X-Firebase-AppCheck)
    API->>FA: verifyIdToken(token, checkRevoked: true)
    FA-->>API: Decoded token (uid, email, email_verified, sign_in_provider)
    API->>DB: Find or create user by firebaseUid (requires verified email; rejects suspended/deleted)
    DB-->>API: User doc + needsOnboarding flags
    API-->>App: 200 (existing) / 201 (new) SessionResponse (user, needsOnboarding, isNewUser, autoJoinedCircleIds: [])

    Note over App: Phase 2 stops here; needsLegal/needsProfile drive onboarding (02-onboarding.md).<br/>FCM registration (POST /v1/me/devices) and Socket.IO /v1 are wired in later phases.
```

## References

- **OpenAPI paths:**
  - `GET /v1/app/config`
  - `POST /v1/auth/session`
  - `GET /v1/legal/current`
  - `POST /v1/me/devices`
- **Realtime events:**
  - Socket.IO connection to `/v1` (`user:{userId}`, `group:{groupId}`)
- **State transitions:**
  - Account: `— → active` on first `POST /v1/auth/session` (`docs/state-machines.md` §6)
