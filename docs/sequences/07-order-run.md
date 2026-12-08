# 07 — Scheduled Order Run

Creates a scheduled order run for a verified circle, lets circle members join, sends the T−10 minute reminder, and at `scheduledAt` either converts the run into a group (if ≥ 2 eligible participants including the host) or cancels it.

```mermaid
sequenceDiagram
    autonumber
    participant Host as User (Host)
    participant App as App (Flutter)
    participant API as API (NestJS on Render)
    participant DB as MongoDB
    participant Jobs as Jobs (in-process scheduler)
    participant SIO as Socket.IO
    participant FCM as FCM
    participant Other as Other user's App

    Host->>App: Create order run (circleId, title, platform, scheduledAt)
    App->>API: POST /v1/runs
    API->>DB: Guard verified circle member & scheduledAt valid, insert run (status: scheduled, host = participant #1)
    API->>Jobs: Schedule run.reminder (scheduledAt - 10 min) & run.start (scheduledAt)
    API->>SIO: Emit run.updated {op: created} to connected circle members' user: rooms
    API-->>App: 201 Run
    SIO-->>Other: run.updated (created)

    opt Circle member joins (up to maxPeople: 4)
        Other->>API: POST /v1/runs/{runId}/join
        API->>DB: Guard scheduled, circle member, participants < 4 and add participant
        API->>SIO: Emit run.updated {op: joined} to participants' user: rooms
        API-->>Other: 200 Run
        SIO-->>App: run.updated (joined)
    end

    Note over Jobs: T - 10 min before scheduledAt
    Jobs->>DB: Guard run status == scheduled and set reminderSentAt
    Jobs->>SIO: Emit run.updated {op: reminder} & notification.created to participants
    Jobs->>FCM: Send run_reminder push ("order run starts in 10 minutes")
    FCM-->>App: Push notification
    FCM-->>Other: Push notification

    Note over Jobs: At scheduledAt (run.start job)
    Jobs->>DB: Guard run status == scheduled and check eligible participants (activeGroupId == null & account active)

    alt Host eligible AND >= 2 eligible participants
        Jobs->>DB: Create group (origin: run, status: open, host = run host, joiner payments: pending), eligible intents -> matched, run status -> converted
        Jobs->>SIO: Join eligible users' sockets to group:{groupId} and emit group.updated {created}
        Jobs->>SIO: Emit run.updated {op: converted, groupId} to participants (ineligible get notEligibleReason: already_in_group)
        Jobs->>SIO: Emit intent.updated {matched} & nearby.changed {removed} for matched intents
        Jobs->>FCM: Send run_started push to eligible participants
    else Only host joined (< 2 eligible) OR host unavailable
        Jobs->>DB: Update run status -> cancelled (not_enough_people or host_unavailable)
        Jobs->>SIO: Emit run.updated {op: cancelled, cancelReason} to participants
        Jobs->>FCM: Send run_cancelled push to participants
    end
```

## References

- **OpenAPI paths:**
  - `POST /v1/runs`
  - `POST /v1/runs/{runId}/join`
- **Realtime events:**
  - `run.updated` (`created`, `joined`, `reminder`, `converted`, `cancelled`)
  - `group.updated` (`created`)
  - `intent.updated` (`matched`)
  - `nearby.changed` (`removed`)
  - `notification.created` (`run_reminder`)
- **State transitions:**
  - Order run: `— → scheduled`, `scheduled → scheduled` (join, reminder), `scheduled → converted`, `scheduled → cancelled` (`docs/state-machines.md` §5)
  - Group: `— → open` (`docs/state-machines.md` §3)
