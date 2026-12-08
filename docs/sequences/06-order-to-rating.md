# 06 — Order Placed to Rating & Purge

Covers placing the order (guarded by all joiners settled), delivery reminders, handover and marking received, closing the group with stats/orderHistory updates, rating members, and the 48-hour group purge job.

```mermaid
sequenceDiagram
    autonumber
    participant Host as User (Host)
    participant App as App (Flutter)
    participant PApp as Platform app
    participant API as API (NestJS on Render)
    participant DB as MongoDB
    participant Jobs as Jobs (in-process scheduler)
    participant SIO as Socket.IO
    participant FCM as FCM
    participant JoinerApp as Other user's App (Joiner)

    Host->>App: Place order externally
    App->>PApp: Launch Platform app (text label only)
    PApp-->>Host: Checkout completed on platform

    Host->>App: Tap "I placed the order"
    App->>API: POST /v1/groups/{groupId}/order-placed
    API->>DB: Guard open, >= 2 active, all joiners confirmed/cash_agreed, no unresolved itemUnavailable, status -> ordered, version++
    API->>Jobs: Schedule group.delivery-reminder x3 (+30, +60, +90 min) and cancel find-more intent if any
    API->>SIO: Emit group.updated {order_placed, version} to group:{groupId}
    API->>FCM: Send order_placed push to all joiners
    API-->>App: 200 Group
    SIO-->>JoinerApp: group.updated (status: ordered)

    loop At +30, +60, +90 min while status == ordered
        Jobs->>DB: Check status == ordered & active members with receivedAt == null
        Jobs->>SIO: Emit notification.created to user:{memberId} (no group.updated)
        Jobs->>FCM: Send delivery_reminder push to members with receivedAt == null
    end

    Note over Host,JoinerApp: Physical handover at meeting point

    JoinerApp->>API: POST /v1/groups/{groupId}/received
    API->>DB: Set joiner receivedAt = now, version++
    API->>SIO: Emit group.updated {member_received, version} to group:{groupId}
    API-->>JoinerApp: 200 Group

    App->>API: POST /v1/groups/{groupId}/received
    API->>DB: Set host receivedAt = now, all active members received -> close procedure
    Note over DB: Close procedure: status = closed (completed), purgeAt = closedAt + 48 h, activeGroupId = null, increment stats & insert orderHistory
    API->>Jobs: Cancel remaining delivery reminders and schedule group.purge (closedAt + 48 h)
    API->>SIO: Emit group.updated {closed, version} then socketsLeave(group:{groupId})
    API->>FCM: Send rate_order push to all active members
    API-->>App: 200 Group

    Note over App,DB: No timer or host close after ordering (ADR 0023): the group stays open until every active member marks received

    par Members rate each other
        App->>API: POST /v1/groups/{groupId}/ratings
        API->>DB: Store ratings and update user ratingUp/ratingDown
        API-->>App: 200 / 201
    and Joiner rates
        JoinerApp->>API: POST /v1/groups/{groupId}/ratings
        API->>DB: Store ratings
        API-->>JoinerApp: 200 / 201
    end

    Note over Jobs,DB: 48 hours after closedAt
    Jobs->>DB: group.purge: delete groups doc, messages, and remaining requests (orderHistory is kept)
```

## References

- **OpenAPI paths:**
  - `POST /v1/groups/{groupId}/order-placed`
  - `POST /v1/groups/{groupId}/received`
  - `POST /v1/groups/{groupId}/ratings`
- **Realtime events:**
  - `group.updated` (`order_placed`, `member_received`, `closed`)
  - `notification.created` (`delivery_reminder`)
- **State transitions:**
  - Group: `open → ordered`, `ordered → ordered` (received), `ordered → closed (completed)`, `closed → (deleted)` via `group.purge` (`docs/state-machines.md` §3)
