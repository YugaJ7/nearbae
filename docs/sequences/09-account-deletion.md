# 09 — Account Deletion (In-app & Web)

Covers immediate soft deletion from either the Flutter app or the web deletion page at `https://nearbae-in.web.app/delete-account`, followed by the 7-day `account.purge` job.

```mermaid
sequenceDiagram
    autonumber
    participant U as User
    participant Client as App (Flutter) / Web (https://nearbae-in.web.app/delete-account)
    participant FA as Firebase Auth
    participant API as API (NestJS on Render)
    participant DB as MongoDB
    participant Jobs as Jobs (in-process scheduler)
    participant SIO as Socket.IO

    alt In-app deletion
        U->>Client: Tap "Delete account" and confirm
        Client->>API: DELETE /v1/me (Bearer Firebase ID token)
    else Web deletion request (https://nearbae-in.web.app/delete-account)
        U->>Client: Open https://nearbae-in.web.app/delete-account
        Client->>FA: Sign in with Google or email link to obtain fresh ID token
        FA-->>Client: Firebase ID token
        U->>Client: Confirm account deletion
        Client->>API: DELETE /v1/me (Bearer Firebase ID token)
    end

    API->>FA: Verify ID token & delete Firebase Auth user
    API->>DB: Soft-delete user: status = deleted, deletedAt = now, $unset email, firebaseUid, upiId
    API->>DB: Delete deviceTokens & inbox notifications
    API->>DB: Cancel active intent, cancel pending requests (account_closed), leave open group (stay as "Deleted user" if ordered), cancel/leave runs
    API->>Jobs: Schedule account.purge (deletedAt + 7 days)
    API->>SIO: Emit session.revoked {reason: deleted} to user:{userId} & disconnect(true)
    API->>SIO: Emit nearby.changed {removed} / group.updated {member_left} / run.updated {cancelled/left}
    API-->>Client: 204 No Content

    Client->>Client: Clear drift cache, outbox, and secure storage, then sign out locally

    Note over Jobs,DB: 7 days after deletedAt (account.purge job)
    Jobs->>DB: Guard user status == deleted
    Jobs->>DB: Delete user doc, memberships (decrement memberCount), blocks, ratings, orderHistory, and reports filed by user
    Note over DB: Open reports ABOUT the deleted user keep only targetUserId until resolved
```

## References

- **OpenAPI paths:**
  - `DELETE /v1/me`
- **Realtime events:**
  - `session.revoked` (`deleted`)
  - `nearby.changed` (`removed`)
  - `group.updated` (`member_left`)
  - `run.updated` (`cancelled`, `left`)
- **State transitions:**
  - Account: `active / suspended → deleted`, `deleted → purged` via `account.purge` (`docs/state-machines.md` §6)
