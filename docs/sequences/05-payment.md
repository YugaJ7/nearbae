# 05 — Payment (UPI & Cash)

Handles joiner-to-host settlement in an `open` group: either via a `upi://pay…` deep link (with a copy-UPI fallback if no UPI app is installed or the user returns without paying) followed by host confirmation/rejection, or via the cash proposal and agreement branch.

```mermaid
sequenceDiagram
    autonumber
    participant Joiner as User (Joiner)
    participant App as App (Flutter)
    participant UPI as UPI app
    participant API as API (NestJS on Render)
    participant DB as MongoDB
    participant SIO as Socket.IO
    participant FCM as FCM
    participant HostApp as Other user's App (Host)

    alt UPI payment branch
        Joiner->>App: Tap "Pay via UPI" (uses Group.hostUpiId + shareInr)
        App->>UPI: Launch upi://pay?... deep link
        alt UPI app launches and joiner pays
            UPI-->>App: Return to Nearbae
        else No UPI app installed or launch fails
            App-->>Joiner: Show fallback sheet (copy hostUpiId + shareInr)
            Joiner->>App: Pay manually outside app and return
        end
        Joiner->>App: Tap "I paid"
        App->>API: POST /v1/groups/{groupId}/members/me/payment {method: "upi", status: "sent"} (Idempotency-Key)
        API->>DB: Guard group open & host has UPI ID, status pending -> sent, version++
        DB-->>API: Updated Group
        API->>SIO: Emit group.updated {payment_updated, version} to group:{groupId}
        API->>SIO: Emit message.created (system) to group:{groupId}
        API->>FCM: Send payment_sent push to host
        API-->>App: 200 Group
        SIO-->>HostApp: group.updated (status: sent)

        alt Host confirms payment received
            HostApp->>API: POST /v1/groups/{groupId}/members/{userId}/payment/confirm
            API->>DB: Guard group open & status sent, sent -> confirmed, version++
            API->>SIO: Emit group.updated {payment_updated, version} to group:{groupId}
            API->>FCM: Send payment_confirmed push to joiner
            API-->>HostApp: 200 Group
            SIO-->>App: group.updated (status: confirmed)
        else Host marks not received (rejects)
            HostApp->>API: POST /v1/groups/{groupId}/members/{userId}/payment/reject
            API->>DB: Guard group open & status sent, sent -> pending, version++
            API->>SIO: Emit group.updated {payment_updated, version} to group:{groupId}
            API->>FCM: Send payment_rejected push to joiner
            API-->>HostApp: 200 Group
            SIO-->>App: group.updated (status: pending)
        end
    else Cash payment branch
        Joiner->>App: Choose "Pay in cash"
        App->>API: POST /v1/groups/{groupId}/members/me/payment {method: "cash"} (Idempotency-Key)
        API->>DB: Guard group open, status pending/sent -> cash_proposed, version++
        API->>SIO: Emit group.updated {payment_updated, version} to group:{groupId}
        API-->>App: 200 Group
        SIO-->>HostApp: group.updated (status: cash_proposed)

        alt Host agrees to cash
            HostApp->>API: POST /v1/groups/{groupId}/members/{userId}/payment/confirm
            API->>DB: Guard group open & status cash_proposed, cash_proposed -> cash_agreed, version++
            API->>SIO: Emit group.updated {payment_updated, version} to group:{groupId}
            API->>FCM: Send payment_confirmed push to joiner
            API-->>HostApp: 200 Group
            SIO-->>App: group.updated (status: cash_agreed)
        else Host rejects cash
            HostApp->>API: POST /v1/groups/{groupId}/members/{userId}/payment/reject
            API->>DB: Guard group open & status cash_proposed, cash_proposed -> pending, version++
            API->>SIO: Emit group.updated {payment_updated, version} to group:{groupId}
            API-->>HostApp: 200 Group
            SIO-->>App: group.updated (status: pending)
        end
    end
```

## References

- **OpenAPI paths:**
  - `POST /v1/groups/{groupId}/members/me/payment`
  - `POST /v1/groups/{groupId}/members/{userId}/payment/confirm`
  - `POST /v1/groups/{groupId}/members/{userId}/payment/reject`
- **Realtime events:**
  - `group.updated` (`payment_updated`)
  - `message.created` (system message)
- **State transitions:**
  - Member payment drawn here: `pending → sent`, `pending/sent → cash_proposed`, `sent → confirmed`, `sent → pending` (reject), `cash_proposed → cash_agreed`, `cash_proposed → pending` (`docs/state-machines.md` §4). Other transitions (e.g. share change resetting payment) are in the state machine only.
