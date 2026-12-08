# 04 — Request Lifecycle

Sends a 60-second join request to a nearby user, delivers `request.incoming` via Socket.IO and high-priority FCM, and handles accept (creating a group and auto-cancelling other pending requests), decline, or 60-second expiry via `request.expire`.

```mermaid
sequenceDiagram
    autonumber
    participant Sender as User (Sender)
    participant App as App (Flutter)
    participant API as API (NestJS on Render)
    participant DB as MongoDB
    participant Jobs as Jobs (in-process scheduler)
    participant SIO as Socket.IO
    participant FCM as FCM
    participant Other as Other user's App

    Sender->>App: Tap person on radar & send request
    App->>API: POST /v1/requests (Idempotency-Key)
    API->>DB: Verify guards (< 3 pending, < 20/h, visible, no activeGroupId), insert request (expiresAt = now + 60 s)
    API->>Jobs: Schedule request.expire (expiresAt)
    DB-->>API: Request (status: pending)
    API-->>App: 201 Request

    par Deliver incoming request
        API->>SIO: Emit request.incoming to user:{receiverId} (expiresAt, distanceM, item, cart impact)
        SIO-->>Other: request.incoming
    and High-priority FCM fallback (always sent)
        API->>FCM: Send request_incoming (HIGH priority, ttl: 60s, route: /requests/incoming/{requestId})
        FCM-->>Other: Push notification
    end

    opt Receiver opens from FCM tap when socket was down
        Other->>API: GET /v1/requests/{requestId}
        API-->>Other: 200 Request
    end

    alt Receiver accepts
        Other->>API: POST /v1/requests/{requestId}/accept
        API->>DB: Guard pending & now < expiresAt, create group (or add joiner), intents -> matched, cancel other pending requests (group_joined)
        API->>Jobs: Cancel request.expire
        API->>SIO: Join sockets to group:{groupId} and emit group.updated {created/member_joined}
        API->>SIO: Emit request.updated {status: accepted, groupId} to sender & receiver
        API->>SIO: Emit request.updated {status: cancelled, cancelReason: group_joined} for other pending requests
        API->>SIO: Emit intent.updated {matched} & nearby.changed {removed}
        API->>FCM: Send request_accepted push to sender
        API-->>Other: 200 Group
        App->>API: GET /v1/groups/{groupId}
        API-->>App: 200 Group
    else Receiver declines
        Other->>API: POST /v1/requests/{requestId}/decline
        API->>DB: Update request -> declined and hide receiver from sender's nearby for this intent
        API->>Jobs: Cancel request.expire
        API->>SIO: Emit request.updated {status: declined} to user:{senderId}
        API->>SIO: Emit nearby.changed {removed} to user:{senderId}
        API->>FCM: Send request_declined push to sender
        API-->>Other: 200 / 204
    else 60 s timeout (request.expire job)
        Jobs->>DB: Guard status == pending & expiresAt <= now -> status = expired and hide receiver for this intent
        Jobs->>SIO: Emit request.updated {status: expired} to sender & receiver
        Jobs->>SIO: Emit nearby.changed {removed} to user:{senderId}
        Jobs->>FCM: Send request_expired push to sender
    else Sender cancels before response
        Sender->>App: Cancel outgoing request
        App->>API: POST /v1/requests/{requestId}/cancel
        API->>DB: Update request -> cancelled (sender_cancelled)
        API->>Jobs: Cancel request.expire
        API->>SIO: Emit request.updated {status: cancelled, cancelReason: sender_cancelled} to sender & receiver (no FCM)
        API-->>App: 200 / 204
    end
```

## References

- **OpenAPI paths:**
  - `POST /v1/requests`
  - `GET /v1/requests/{requestId}`
  - `POST /v1/requests/{requestId}/accept`
  - `POST /v1/requests/{requestId}/decline`
  - `POST /v1/requests/{requestId}/cancel`
  - `GET /v1/groups/{groupId}`
- **Realtime events:**
  - `request.incoming`
  - `request.updated` (`accepted`, `declined`, `expired`, `cancelled`)
  - `group.updated` (`created`, `member_joined`)
  - `intent.updated` (`matched`)
  - `nearby.changed` (`removed`)
- **State transitions:**
  - Request: `— → pending`, `pending → accepted | declined | expired | cancelled` (`docs/state-machines.md` §2)
  - Intent: `active → matched` (`docs/state-machines.md` §1)
  - Group: `— → open` or `— → host_needed` (`docs/state-machines.md` §3)
