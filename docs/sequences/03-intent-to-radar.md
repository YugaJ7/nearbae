# 03 — Intent to Radar

Posts a 30-minute live intent (handling Render cold-start / `SERVER_WAKING` retries), queries the nearby radar without exposing coordinates to other users, and receives live `nearby.changed` and `intent.updated` events.

```mermaid
sequenceDiagram
    autonumber
    participant U as User
    participant App as App (Flutter)
    participant API as API (NestJS on Render)
    participant DB as MongoDB
    participant Jobs as Jobs (in-process scheduler)
    participant SIO as Socket.IO
    participant FCM as FCM
    participant Other as Other user's App

    U->>App: Post intent (mode, platform, itemName, amountInr, radiusM, location)
    App->>API: POST /v1/intents

    alt Render cold start (instance asleep > 15 min)
        API-->>App: 502 / 503 or timeout (> 2 s pending)
        Note over App: ServerStatusCubit -> waking ("Connecting to Nearbae...")
        Note over App: Retry interceptor backoff (1, 2, 4, 8, 16, 29 s)
        App->>API: Retry POST /v1/intents
    end

    API->>DB: Insert intent (location rounded to ~10 m, expiresAt = now + 30 min)
    API->>Jobs: Schedule intent.expiry-notice (expiresAt - 5 min) & intent.expire (expiresAt)
    DB-->>API: Intent doc (no coordinates returned)
    API-->>App: 201 Intent

    par Fan-out to matching viewers
        API->>DB: $geoNear <= 100 m + mutual visibility rules
        API->>SIO: Emit nearby.changed {op: added, person: {..., distanceM}} to user:{viewerId}
        SIO-->>Other: nearby.changed (added)
        opt mode == ordering and viewer has active intent and no live socket (max 1 per 15 min)
            API->>FCM: Send nearby_order push (no coordinates, distanceM only)
            FCM-->>Other: Notification "is ordering on {platform}, {distance} away"
        end
    and Fetch initial radar list
        App->>API: GET /v1/nearby
        API->>DB: $geoNear + bidirectional visibility filter
        DB-->>API: Matching intents (distanceM rounded to 5 m, no coordinates)
        API-->>App: 200 NearbyPerson[]
        App->>App: Render radar using distanceM + synthetic local bearing
    end

    opt Viewer updates, renews, or stops intent
        U->>App: Edit / Renew / Stop
        alt Edit
            App->>API: PATCH /v1/intents/{intentId}
            API->>SIO: Emit nearby.changed {op: updated}
        else Renew (+30 min)
            App->>API: POST /v1/intents/{intentId}/renew
            API->>Jobs: Cancel old expiry jobs, schedule new ones
            API->>SIO: Emit intent.updated {op: renewed} to other devices
        else Stop
            App->>API: DELETE /v1/intents/{intentId}
            API->>DB: $unset location, status = cancelled, cancel pending requests
            API->>SIO: Emit nearby.changed {op: removed}
        end
    end

    opt 25 min / 30 min elapsed without match
        Jobs->>DB: Check intent still active
        Jobs->>SIO: Emit intent.updated {op: expiring} -> FCM if no live socket
        Jobs->>DB: At 30 min: status = expired, $unset location, cancel pending requests
        Jobs->>SIO: Emit intent.updated {op: expired} & nearby.changed {op: removed}
        Jobs->>FCM: Send intent_expired push if no live socket
    end
```

NOTE: gap — `docs/architecture.md` §2 states the Retry interceptor only auto-retries `GET`/`PUT`/`DELETE` and `POST` requests carrying an `Idempotency-Key` or `clientMessageId`, whereas `docs/api/openapi.yaml` does not currently declare `Idempotency-Key` on `POST /v1/intents`.

## References

- **OpenAPI paths:**
  - `POST /v1/intents`
  - `GET /v1/nearby`
  - `PATCH /v1/intents/{intentId}`
  - `POST /v1/intents/{intentId}/renew`
  - `DELETE /v1/intents/{intentId}`
- **Realtime events:**
  - `nearby.changed` (`added`, `updated`, `removed`, `resync`)
  - `intent.updated` (`renewed`, `expiring`, `expired`, `cancelled`)
- **State transitions:**
  - Intent: `— → active`, `active → active` (edit/renew), `active → cancelled`, `active → expired` (`docs/state-machines.md` §1)
