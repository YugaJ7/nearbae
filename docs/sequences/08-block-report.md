# 08 — Block, Report, Auto-hide & Admin Review

Shows user-initiated blocking and reporting (including `alsoBlock` and chat evidence snapshotting), automatic hiding from Nearby after 3 open reports from distinct reporters, and admin moderation review/suspension.

```mermaid
sequenceDiagram
    autonumber
    participant U as User (Reporter)
    participant App as App (Flutter)
    participant API as API (NestJS on Render)
    participant DB as MongoDB
    participant FA as Firebase Auth
    participant SIO as Socket.IO
    participant TargetApp as Other user's App (Target)
    participant Admin as Admin

    alt Block a user directly
        U->>App: Tap "Block user"
        App->>API: POST /v1/blocks {userId}
        API->>DB: Insert block (idempotent) and cancel pending requests between pair (cancelReason: blocked)
        API->>SIO: Emit nearby.changed {op: removed} to both users
        API->>SIO: Emit request.updated {status: cancelled, cancelReason: blocked}
        API-->>App: 204 No Content
    else Report a user (optionally with groupId and alsoBlock)
        U->>App: Submit report (targetUserId, groupId?, reason, details, alsoBlock)
        App->>API: POST /v1/reports
        API->>DB: Insert report and if groupId set, snapshot last <= 50 chat messages
        opt alsoBlock is true
            API->>DB: Insert block & cancel pending requests (blocked)
            API->>SIO: Emit nearby.changed {op: removed} to both users
        end
        API->>DB: Count open QUALIFYING reports for targetUserId (distinct reporters who shared a group or request with the target in the last 30 days)
        opt Qualifying open reports >= 3
            API->>DB: Set target moderation.hiddenFromNearby = true
            API->>SIO: Emit nearby.changed {op: removed} for target's active intent to viewers
        end
        API-->>App: 201 Report
    end

    Note over Admin,DB: Admin moderation review (requires Firebase custom claim admin)
    Admin->>API: GET /v1/admin/reports (status: open)
    API->>DB: Query reports queue
    API-->>Admin: 200 AdminReport[]

    Admin->>API: PATCH /v1/admin/reports/{reportId} {status, action, note}
    API->>DB: Update report status & resolution
    opt Report actioned or dismissed
        API->>DB: Decrement target moderation.openReportCount
        opt Count < 3 and target not suspended
            API->>DB: Clear moderation.hiddenFromNearby (unhide)
        end
    end
    API-->>Admin: 200 AdminReport

    opt Admin suspends the reported user
        Admin->>API: POST /v1/admin/users/{userId}/suspend {reason}
        API->>FA: Revoke Firebase refresh tokens
        API->>DB: User status -> suspended, active intent -> cancelled, pending requests -> cancelled (account_closed), leave open group
        API->>SIO: Emit session.revoked {reason: suspended} to user:{userId} & disconnect(true)
        API->>SIO: Emit nearby.changed {removed} / group.updated {member_left} as needed
        API-->>Admin: 204 No Content
        SIO-->>TargetApp: session.revoked (suspended) -> show suspended screen
    end
```

## References

- **OpenAPI paths:**
  - `POST /v1/blocks`
  - `POST /v1/reports`
  - `GET /v1/admin/reports`
  - `PATCH /v1/admin/reports/{reportId}`
  - `POST /v1/admin/users/{userId}/suspend`
- **Realtime events:**
  - `nearby.changed` (`removed`)
  - `request.updated` (`cancelled`)
  - `group.updated` (`member_left`)
  - `session.revoked` (`suspended`)
- **State transitions:**
  - Request: `pending → cancelled (blocked | account_closed)` (`docs/state-machines.md` §2)
  - Account: `active → suspended` (`docs/state-machines.md` §6)
