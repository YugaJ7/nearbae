# Nearbae — Realtime events (Socket.IO + FCM)

Status: **Phase 0 draft, awaiting review.**

- It extends `docs/SPEC.md` §7 and §14.
- Enums are the canonical values from `docs/data-model.md` §1.
- Triggers link to the transitions in `docs/state-machines.md`.
- REST payload shapes such as `Group` and `Message` are defined in `docs/api/openapi.yaml`. Where this file repeats them, it does so only for readability, and **OpenAPI wins if the two differ**.

---

## 1. Principles

1. **Server → client only.**
   - Sockets carry notifications that state changed. **Every mutation goes through REST** (`/v1/...`).
   - The server registers no custom client → server events. Any custom event a client emits is dropped and logged (rate-limited). Only Socket.IO's built-in ping/pong is accepted.
2. **REST snapshots are the source of truth.**
   - An event is a hint plus a convenience payload.
   - After any reconnect, gap or doubt, the client refetches the snapshot (§5.3).
3. **Every important event also goes out as FCM** (§6). Sockets are lost when Render sleeps, the network changes, or the app is backgrounded, so FCM is the safety net.
4. **Emit only after commit.**
   - The server emits after the database write (or transaction) has committed, never inside it.
   - A failed emit is logged and ignored, because the snapshot and FCM still converge.
5. **No PII beyond need.**
   - Payloads never contain coordinates, bearings, emails, Firebase UIDs or tokens.
   - The `upiId` of the host appears only inside a `group:` room snapshot (`hostUpiId`, pinned when the host is set), and only current active members are in that room.
   - `verifiedCircleName` is only ever a circle the recipient **shares** with that user, otherwise `null` (circle name + landmark + distance would locate a stranger's home).

---

## 2. Connection

### 2.1 Endpoint and transport

| Item | Value |
|---|---|
| Server | `socket.io` **4.8.x** on the same NestJS process as the API (`@nestjs/platform-socket.io`, gateway namespace `/v1`) |
| Client | `socket_io_client` **3.1.x** (Dart). It speaks Engine.IO v4 / Socket.IO v5, which is compatible with servers **4.7 and later**. |
| URL | `${SOCKET_URL}/v1`. `SOCKET_URL` comes from app config, e.g. `https://<render-service>.onrender.com`. Default path `/socket.io/`. |
| Transport | **WebSocket only**: client `setTransports(['websocket'])`, server `transports: ['websocket']`. There is no long-polling, so there are no sticky-session issues, and one fewer request on cold start. |
| Heartbeat | Server defaults `pingInterval 25 s`, `pingTimeout 20 s` |
| Compression | `perMessageDeflate: false` (payloads are small; saves CPU on the free instance) |
| Max payload | `maxHttpBufferSize: 16 KB` (clients send nothing but the handshake) |

### 2.2 Handshake and authentication

The client connects with:

```json
{ "auth": { "token": "<Firebase ID token>", "appCheck": "<App Check token or null>" } }
```

Server connection middleware (`io.of('/v1').use(...)`) runs in this order:
0. **Per-IP handshake limit, before any token work**: **60 connection attempts per minute per IP** (in-memory counter; sized for campus/hostel NAT where many users share one IP). The client IP comes from `X-Forwarded-For` as trusted by Express `trust proxy = 1` (exactly one proxy hop: Render). Over the limit → `connect_error` `THROTTLED`.
1. **Verify the ID token**: `firebase-admin` `getAuth().verifyIdToken(token, /* checkRevoked */ true)`.
2. **Verify App Check**: `getAppCheck().verifyToken(appCheck)`.
   - **Enforced in production.** The server refuses to boot with `APP_CHECK_ENFORCE=false` unless `NODE_ENV` is `development`/`test` and `RENDER` is unset (ADR 0025), so log-only mode exists only on a developer machine.
   - Debug builds use the App Check debug provider; debug tokens are registered only for named developer devices and rotated (ADR 0025).
3. **Resolve the user**: `firebaseUid → users`. Reject unless `status == active`.
4. **Per-user connection limit**: at most **3 concurrent sockets per user** (the oldest is disconnected with `session.revoked {reason: replaced}`).

On failure the client receives `connect_error` with `err.message = <code>` and `err.data = { code, message }`:

| Code | Client action |
|---|---|
| `UNAUTHENTICATED` | Force-refresh the ID token once and retry. If it fails again, send the user to the sign-in flow. |
| `TOKEN_EXPIRED` | `getIdToken(true)`, update `socket.auth`, reconnect. |
| `APP_CHECK_FAILED` | Retry with a fresh App Check token. After 3 failures, show the "Update / device not supported" state. |
| `ACCOUNT_SUSPENDED` / `ACCOUNT_DELETED` | Stop reconnecting. Show the suspended state, or sign out. |
| `TOO_MANY_CONNECTIONS` | Back off (normal reconnection schedule). |

### 2.3 Token expiry during a connection

Firebase ID tokens live **1 hour**, and Socket.IO authenticates only at handshake, so the server keeps a timer per socket:

1. At connect, the server stores `exp` from the verified token.
2. At `exp`, it emits `session.revoked { reason: "token_expired" }`, then calls `socket.disconnect(true)`.
3. A server-initiated disconnect disables Socket.IO auto-reconnect. The client therefore handles `session.revoked`:
   - for `token_expired`, it calls `getIdToken(true)`, sets `socket.auth = {token, appCheck}`, then calls `socket.connect()` and resyncs (§5.3);
   - for other reasons, see §3.9.
4. **To avoid the gap**, the client proactively reconnects with a fresh token when `idTokenChanges()` fires, or about 5 minutes before `exp`, whichever comes first.

Admin suspension and account deletion also emit `session.revoked` and disconnect immediately (§3.9).

### 2.4 Rooms

| Room | Joined by | When the server joins sockets | When it removes them |
|---|---|---|---|
| `user:{userId}` | the server only | at connect | at disconnect |
| `group:{groupId}` | the server only | at connect, if `users.activeGroupId` is set; when a group is created or a member joins (`io.in('user:{uid}').socketsJoin('group:{gid}')`, **then** `group.updated` is emitted; ADR 0034 #14) | when a member leaves (`socketsLeave`), or when the group closes (group room is removed and the close event is emitted to each member's `user:` room; ADR 0034 #1) |

- Only current active members are joined to `group:{groupId}`. Clients cannot join or leave rooms.
- Circle-wide fan-out (a new run in a circle) is done by iterating the connected members' `user:` rooms. There are no `circle:` rooms, because circle membership is not needed on the socket.
- Groups are deleted at close (ADR 0034 #1); no socket events are sent to `group:{groupId}` after close.

### 2.5 App lifecycle

- **Foreground (`resumed`):** connect if signed in and onboarding is complete, then resync (§5.3).
- **Background (`paused`):** disconnect after a **10 s grace period**. While the app is backgrounded, delivery is FCM only.
  - "Has a live socket" therefore roughly means "the app is in the foreground". The server uses this for message pushes (§3.6).
  - It also stops idle phones keeping the Render instance awake.
- **Background waiting** (the Nearby "wait in background" state) does **not** keep a socket and uses no foreground service. The intent stays live. It relies on `request.incoming` FCM, which is high priority and ships in Phase 5 (ADR 0031 #10).

### 2.6 Render free tier

- **One instance.** Rooms live in memory, and there is no adapter (no Redis). Scaling out later would need `@socket.io/redis-adapter`, which means a paid tier; that is out of scope.
- **Sleep.** Render spins the service down after **15 minutes with no inbound traffic** and takes about **1 minute** to wake.
  - Open WebSockets count as traffic, so a connected foreground app keeps the instance awake. The cron pinger (§3 of the spec) covers the rest.
  - **Redeploys, restarts and wake-ups drop every socket.**
- **Reconnection schedule** (client):
  - `reconnectionDelay 1 s`, `reconnectionDelayMax 30 s`, `randomizationFactor 0.5`, unlimited attempts while in the foreground.
  - After about 5 s without a connection, `ServerStatusCubit` shows the non-blocking "Connecting to Nearbae…" banner.
  - The REST interceptors' backoff (up to about 60 s) covers the same cold start.
- **Monthly hours.** One always-on free service uses about 744 of the 750 free hours a month. Do not run a second free service on the same account.

---

## 3. Event catalogue

### 3.0 Envelope

Every event payload uses the same envelope:

```ts
interface RtEnvelope<T> {
  eventId: string;   // UUID (v4 today). The same id is used in the FCM data for the same domain event (§5.4)
  v: 1;              // payload schema version. Only additive changes within v1
  sentAt: string;    // ISO-8601 server time. Used for countdown clock-skew correction
  data: T;
}
```

Shared shapes:

```ts
type Platform = 'blinkit'|'zepto'|'swiggy_instamart'|'flipkart_minutes'|'bigbasket'|'amazon_now';

interface PublicUser {          // never includes email, gender, UPI ID or uid
  id: string;
  name: string;
  avatar: { type: 'initial'|'preset'; value: string };
  ratingUp: number;
  ratingDown: number;
  verifiedCircleName: string | null;   // a verified circle the recipient SHARES with this user; null if none
}
```

Summary:

| # | Event | Room | Spec §7 | FCM fallback |
|---|---|---|---|---|
| 1 | `nearby.changed` | `user:` | yes | only "someone nearby started ordering" |
| 2 | `intent.updated` | `user:` | **new** | expiring and expired only |
| 3 | `request.incoming` | `user:` | yes | yes, high priority |
| 4 | `request.updated` | `user:` | yes | yes (not for `sender_cancelled` or system cancels) |
| 5 | `group.updated` | `group:` | yes | selected changes only |
| 6 | `message.created` | `group:` | yes | yes, if the recipient has no live socket |
| 7 | `run.updated` | `user:` | yes | reminder, cancelled and started |
| 8 | `notification.created` | `user:` | yes | — (it is the inbox mirror of a push) |
| 9 | `session.revoked` | `user:` (or one socket) | **new** | no |

### 3.1 `nearby.changed`

**Room:** `user:{viewerId}`, one emit per matching viewer.

**Triggers:**
- Intent `— → active` → `added`.
- `active → active` edit → `updated`.
- `active → matched | cancelled | expired` → `removed`. See [state-machines §1](state-machines.md#1-intent).
- `removed` is also sent when an edit (`PATCH /v1/intents/{id}`: smaller radius, new location, …) drops a viewer who could see the intent before the edit; those viewers get `removed`, the others `updated`. An intent that expired before the sweeper ran and is closed when its owner posts again also sends `removed`.
- `removed` is also sent when visibility changes: a block in either direction, the author joins a group with the viewer, the viewer's request to the author ended `declined` or `expired`, or auto-hide after 3 reports.

**Fan-out:** when an intent is created or changed, the server runs `$geoNear` from the author's stored location (≤ 500 m, `status: active`, **same platform only**, ADR 0033 #2). It applies the **visibility rule** from state-machines §1 in **both** directions (mutual radius, blocks, people already in a group together, hidden targets, moderation; ADR 0031 removed circle-only, women-only, `womenOnlyRadar` and `verifiedOnly`). It emits only to viewers with a live socket. For `removed`, the viewer set is computed **before** the location is unset.

```ts
type NearbyOp = 'added'|'updated'|'removed'|'resync';

interface NearbyPerson {        // same shape as the items of GET /v1/nearby (ADR 0033)
  kind: 'person' | 'group';     // an open group (< 4 members) is ONE entry; its members never appear one by one
  intentId: string;             // the intent a request targets; for a group, one member's live intent
  platform: Platform;           // always the viewer's platform
  cartValueInr: number;         // person: their cart; group: combined cart
  freeDeliveryGapInr: number;   // person: their gap; group: max(member cart + gap) − combined cart, never < 0
  closesMyGap: boolean;         // cartValueInr ≥ the viewer's gap; these sort first
  distanceM: number;            // rounded to 5 m up to 100 m, 10 m up to 200 m, 50 m beyond (minimum 5, ADR 0031 #8); group: closest member. No coordinates or bearing, ever
  // person only (null for a group)
  user: PublicUser | null;
  landmark: string | null;
  circleName: string | null;    // always null in v1 (circles off, ADR 0031)
  // group only (null / [] / false for a person)
  groupId: string | null;
  memberCount: number | null;   // 1–3
  memberFirstNames: string[];   // up to 3, for "Riya + 2"
  hasHost: boolean;             // false → a request joins at once; true → it goes to the host
  postedAt: string;
  expiresAt: string;
}

interface NearbyChanged {
  op: NearbyOp;
  intentId?: string;            // added | updated | removed
  person?: NearbyPerson;        // added | updated
}
```

```json
{ "eventId": "0193b7c2-…", "v": 1, "sentAt": "2026-12-08T21:14:03.120Z",
  "data": { "op": "added", "intentId": "675f…a1",
    "person": { "intentId": "675f…a1",
      "user": { "id": "675e…19", "name": "Neha", "avatar": {"type":"initial","value":"teal"}, "ratingUp": 12, "ratingDown": 0, "verifiedCircleName": "ABES Girls Hostel B" },
      "kind": "person", "platform": "blinkit", "cartValueInr": 120, "freeDeliveryGapInr": 79, "closesMyGap": true,
      "distanceM": 25, "landmark": "Gate 2", "circleName": null,
      "groupId": null, "memberCount": null, "memberFirstNames": [], "hasHost": false,
      "postedAt": "2026-12-08T21:14:02Z", "expiresAt": "2026-12-08T21:44:02Z" } } }
```

**Client:**
- Upsert or remove in the list, then sort: `closesMyGap` first → closest → most recent (ADR 0033 #2).
- When a person joins an open group, viewers get `removed` for that person's entry and `updated` (or `added`) for the group entry, keyed by the group's `intentId`.
- The radar computes display positions locally from `distanceM`, plus a bearing derived from a per-intent random seed and jitter. **It is never a real direction.**
- On `resync`, call `GET /v1/nearby`.
- **Poll fallback (ADR 0031 #9):** while the Nearby screen is open and the socket is not connected, call `GET /v1/nearby` every **15 s**. Stop polling as soon as the socket connects (the connect resync replaces it).

**Rate limits:**
- Coalesce per (viewer, intent) over **2 s**, keeping the last state.
- At most **30 events per minute per viewer**. When that is exceeded, the server sends one `{op: "resync"}` and suppresses further events for 10 s.

**FCM fallback ("someone nearby is ordering", ADR 0033 #7):** only for `added` of a `kind: person` entry. It is sent to **same-platform** viewers who have an **active intent** (only they have a location), are **not in a group**, are in range, have the category `nearby_orders` enabled, and have **no live socket**. Limit **1 push per viewer per 15 min** (`users.lastNearbyPushAt`, atomic conditional update). The limit also covers inbox rows: a viewer who muted the category uses the slot and gets the row without a push (ADR 0035 #7).
- Channel `nearby_orders`.
- Type `nearby_order`.
- Route `/nearby`.
- Copy `notif_nearby_ordering_title` / `notif_nearby_ordering_body`: "{name} is ordering on {platform}, {distance} away. Need anything?"
- Data keys: `eventId`, `type`, `route`, `intentId`.

### 3.2 `intent.updated` (new)

**Room:** `user:{ownerId}`. Keeps several devices in sync and drives the live-intent strip.

**Triggers** (state-machines §1):
- `intent.expiry-notice` job → `expiring`
- `intent.expire` job → `expired`
- renew → `renewed`
- request accepted or run converted → `matched`
- system cancel (account suspended or deleted, find-more intent ended because the group filled or left `open`) → `cancelled`

A user-initiated stop (`DELETE`) gets its REST response; the event is emitted for other devices only.

```ts
interface IntentUpdated {
  op: 'renewed'|'expiring'|'expired'|'matched'|'cancelled';
  intentId: string;
  status: 'active'|'matched'|'cancelled'|'expired';
  expiresAt: string;
  groupId?: string;             // matched
  minutesLeft?: number;         // expiring
}
```

```json
{ "eventId": "…", "v": 1, "sentAt": "…", "data": { "op": "expiring", "intentId": "675f…a1", "status": "active", "expiresAt": "2026-12-08T21:44:02Z", "minutesLeft": 5 } }
```

**FCM fallback:**

| op | FCM | Channel | Type | Route | Copy |
|---|---|---|---|---|---|
| `expiring` | yes, if no live socket | `nearby_orders` | `intent_expiring` | `/nearby` | `notif_intent_expiring_body`* |
| `expired` | yes, if no live socket | `nearby_orders` | `intent_expired` | `/nearby?renew=1` | `notif_intent_expired_body`* |
| others | no | | | | |

* New copy that is not in spec §14 (wording in §7, approved by human 2026-12-08).

### 3.3 `request.incoming`

**Room:** `user:{receiverId}`. **Trigger:** request `— → pending` ([state-machines §2](state-machines.md#2-request)).

```ts
interface RequestIncoming {
  requestId: string;
  expiresAt: string;            // createdAt + 60 s. The countdown uses expiresAt − (sentAt-adjusted clock)
  from: PublicUser;
  distanceM: number;            // multiple of 5
  platform: Platform;
  fromCartValueInr: number;     // sender's cart value, snapshotted (ADR 0033); item names are shared in the group
  fromGapInr: number;           // sender's free-delivery gap, snapshotted
  groupId: string | null;       // set when the sender asks to join the receiver's group (the receiver is its host)
}
```

Not sent for an immediate join into a hostless group: that request is never `pending` (see §3.4).

```json
{ "eventId": "…", "v": 1, "sentAt": "2026-12-08T21:15:00.000Z",
  "data": { "requestId": "6760…07", "expiresAt": "2026-12-08T21:16:00.000Z",
    "from": { "id": "675e…88", "name": "Kunal", "avatar": {"type":"preset","value":"p07"}, "ratingUp": 4, "ratingDown": 0, "verifiedCircleName": null },
    "distanceM": 30, "platform": "blinkit", "fromCartValueInr": 60, "fromGapInr": 139, "groupId": null } }
```

**FCM fallback:** **always**, **high priority**, `android.ttl = 60s`, tag `request:{requestId}`.
- Channel `requests`.
- Type `request_incoming`.
- Route `/requests/incoming/{requestId}`.
- Copy `notif_request_incoming_together_body`: "{name} wants to order together on {platform}" (ADR 0033: there
  are no modes, so this is the only incoming copy; `notif_request_incoming_body` is no longer used).
- Data keys: `eventId`, `type`, `route`, `requestId`, `expiresAt`.
- The app drops the notification tap if `expiresAt` has passed and shows the "Request expired" toast.

### 3.4 `request.updated`

**Room:** `user:{senderId}`, and `user:{receiverId}` where stated. **Trigger:** request `pending → accepted | declined | expired | cancelled` ([state-machines §2](state-machines.md#2-request)).

```ts
interface RequestUpdated {
  requestId: string;
  status: 'accepted'|'declined'|'expired'|'cancelled';
  cancelReason?: 'sender_cancelled'|'intent_ended'|'group_joined'|'group_full'|'blocked'|'account_closed';
  groupId?: string;             // accepted
  counterpart: { id: string; name: string };  // the other person. No reason is ever given for a decline
}
```

```json
{ "eventId": "…", "v": 1, "sentAt": "…", "data": { "requestId": "6760…07", "status": "accepted", "groupId": "6760…f2", "counterpart": { "id": "675e…19", "name": "Neha" } } }
```

| status | Rooms | FCM (to) | Channel | Type | Route | Copy |
|---|---|---|---|---|---|---|
| `accepted` | sender, receiver | sender | `requests` | `request_accepted` | `/match/{groupId}` (match screen; its "Open group" goes to `/groups/{groupId}`, a placeholder until Phase 6) | `notif_request_accepted_body`: "Match found! Chat with {name} now" |
| `declined` | sender | sender | `requests` | `request_declined` | `/nearby` | `notif_request_declined_body`: "{name} couldn't take it. Still searching nearby…" |
| `expired` | sender, receiver | sender | `requests` | `request_expired` | `/nearby` | same as declined (spec §14 uses one copy for both) |
| `cancelled` | sender, receiver | **none** | — | — | — | the incoming screen closes over the socket, or on its next open |

**Immediate join (ADR 0033 #5).** A `POST /v1/requests` to an intent in a group **with no host** is stored straight
as `accepted` (`joinedImmediately: true`) and never emits `request.incoming`. The server emits `request.updated`
`accepted` with `groupId` to **the requester** (who also has the 201 response, for other devices) and to **the
member whose intent was targeted**, with FCM `request_accepted` to that member. Other members see the change on the
next group fetch until Phase 6 adds group rooms (known gap). A group **with a host** routes the request to the host
as a normal `pending` request (`request.incoming` to the host).

**Client:**
- `accepted` → play the match moment, then `GET /v1/groups/{groupId}`.
- `declined` or `expired` → hide that person for this search, release one of the 3 pending slots, and haptic warning.
  The server also sends the sender `nearby.changed` `removed` for that person (§3.1).
- `cancelled` → release the slot (any reason). `group_joined` on an outgoing request means I joined a group
  elsewhere, so every other outgoing request is cancelled too.

### 3.5 `group.updated`

> **Phase 5 note (ADR 0032):** group rooms and `group.updated` start in Phase 6. In Phase 5 the match screen and the group placeholder read `GET /v1/groups/{groupId}`, and the dev-only close emits nothing to the group.

**Room:** `group:{groupId}` (except `closed`, which is emitted to each active member's `user:{userId}` room after the group room is torn down; ADR 0034 #1). **Triggers:** every transition in [state-machines §3](state-machines.md#3-group) and [§4](state-machines.md#4-member-payment-per-joiner) that increments `version`, plus group creation (`version = 1`). `payment_reminder` (`POST …/payment/remind`, ADR 0034 #8) is push-only and emits no `group.updated` event.

The payload carries the **full snapshot**: one group is at most about 3 KB, and a full snapshot avoids client-side merge bugs. Its shape is identical to the `Group` response of `GET /v1/groups/{id}`.

```ts
type GroupChangeKind =
  | 'created' | 'member_joined' | 'member_left' | 'host_changed' | 'host_needed'
  | 'meeting_point_set' | 'item_updated' | 'items_changed' | 'item_unavailable'
  | 'payment_updated' | 'order_placed' | 'member_received' | 'closed';

interface GroupUpdated {
  groupId: string;
  version: number;              // see §5.2
  change: { kind: GroupChangeKind; actorId: string | null; subjectUserId: string | null };
  group: Group;                 // = OpenAPI components.schemas.Group
  deleted?: boolean;            // true on close (ADR 0034 #1)
  ratingPromptId?: string | null; // per recipient on `completed` close (ADR 0034 #6)
}

// Readability copy; OpenAPI is authoritative.
interface Group {
  id: string; origin: 'match'|'run'; platform: Platform;
  status: 'open'|'host_needed'|'ordered'|'closed';
  closeReason: 'completed'|'host_left'|'not_enough_members'|'admin_closed'|null;
  hostId: string | null; hostUpiId: string | null;   // members only
  meetingPoint: { label: string; note: string | null } | null;
  members: Array<{
    user: PublicUser; role: 'host'|'joiner'; state: 'active'|'left';
    items: Array<{ name: string; quantity: number; amountInr: number | null }>;
    cartValueInr: number; gapInr: number; shareInr: number;
    payment: { method: 'upi'|'cash'|null; status: 'not_applicable'|'pending'|'sent'|'confirmed'|'cash_proposed'|'cash_agreed' };
    itemUnavailable: boolean; receivedAt: string | null;
  }>;
  cartValueInr: number; remainingGapInr: number;
  version: number; orderPlacedAt: string | null; hostNeededSince: string | null;
  closedAt: string | null;
}
```

```json
{ "eventId": "…", "v": 1, "sentAt": "…",
  "data": { "groupId": "6760…f2", "version": 7,
    "change": { "kind": "payment_updated", "actorId": "675e…19", "subjectUserId": "675e…88" },
    "group": { "id": "6760…f2", "origin": "match", "platform": "blinkit", "status": "open", "closeReason": null,
      "hostId": "675e…19", "hostUpiId": "neha@okaxis", "meetingPoint": { "label": "Hostel B gate", "note": null },
      "members": [ { "user": {"id":"675e…19","name":"Neha","avatar":{"type":"initial","value":"teal"},"ratingUp":12,"ratingDown":0,"verifiedCircleName":"ABES Girls Hostel B"},
                     "role": "host", "state": "active", "items": [], "cartValueInr": 160, "gapInr": 39, "shareInr": 0, "payment": {"method": null, "status": "not_applicable"}, "itemUnavailable": false, "receivedAt": null },
                   { "user": {"id":"675e…88","name":"Kunal","avatar":{"type":"preset","value":"p07"},"ratingUp":4,"ratingDown":0,"verifiedCircleName":null},
                     "role": "joiner", "state": "active", "items": [{"name":"Amul milk 500 ml","quantity":1,"amountInr":30}], "cartValueInr": 30, "gapInr": 169, "shareInr": 30, "payment": {"method":"upi","status":"confirmed"}, "itemUnavailable": false, "receivedAt": null } ],
      "cartValueInr": 190, "remainingGapInr": 9,
      "version": 7, "orderPlacedAt": null, "hostNeededSince": null, "closedAt": null } } }
```

**FCM fallback:** sent to the affected members, excluding the actor, for these changes only. The tag is `group:{groupId}:{kind}`.

| change.kind (condition) | To | Channel | Type | Route | Copy |
|---|---|---|---|---|---|
| `payment_updated` → `sent` | host | `order_updates` | `payment_sent` | `/groups/{id}` | `notif_payment_sent_body`: "{name} paid {amount}" |
| `payment_updated` → `confirmed` / `cash_agreed` | joiner | `order_updates` | `payment_confirmed` | `/groups/{id}` | `notif_payment_confirmed_body`* |
| `payment_updated` → `pending` (rejected by host) | joiner | `order_updates` | `payment_rejected` | `/groups/{id}` | `notif_payment_rejected_body`* |
| `order_placed` | all joiners | `order_updates` | `order_placed` | `/groups/{id}` | `notif_order_placed_body`: "{host} placed the order" |
| `item_unavailable` | that joiner | `order_updates` | `item_unavailable` | `/groups/{id}` | `notif_item_unavailable_body`: "{item} is out of stock. Choose what to do" |
| `member_left` | remaining members | `order_updates` | `member_left` | `/groups/{id}` | `notif_member_left_body`* |
| `host_needed` | remaining members | `order_updates` | `host_needed` | `/groups/{id}` | `notif_host_needed_body`* |
| `member_left`, `host_needed` or `closed`, when a UPI payment (`sent`/`confirmed`) must be returned | the host who holds the money (also after they left) | `order_updates` | `refund_due` | `/groups/{id}`, or `/` when they are no longer in a live group | `notif_refund_due_body` (sent without a tag, so one refund never replaces another) |
| `closed` (`completed`: everyone marked received; the only close after order placed, ADR 0023) | all active members (`user:` rooms) | `order_updates` | `rate_order` | `/ratings/{promptId}` | `notif_rate_order_body`* |
| `closed` (other reasons) | all active members | `order_updates` | `group_closed` | `/groups/{id}` | `notif_group_closed_body`* |

The **delivery reminder** (`group.delivery-reminder` job, ×3) is FCM plus inbox only. Nothing in the group snapshot changes, so there is no `group.updated`.
- To: active members with `receivedAt == null`.
- Channel `order_updates`, type `delivery_reminder`, route `/groups/{id}`.
- Copy `notif_delivery_reminder_body`: "Has your order arrived? Tap to mark received".

Two more pushes have no `group.updated` either:
- **Host nudge** (+5 min without a host, once; ADR 0034 #10): type `host_nudge`, to active members, copy `notif_host_nudge_body`.
- **Payment reminder** (host taps Remind; ADR 0034 #8): type `payment_reminder`, to that joiner, copy `notif_payment_reminder_body`.

The host nudge, delivery reminders and payment reminders are sent at **normal** priority (the first two with a 15 min TTL): they are prompts, not state changes.

### 3.6 `message.created`

**Room:** `group:{groupId}`. **Trigger:** `POST /v1/groups/:id/messages` (text) or a server-generated system message (`systemCode` + `params`), emitted alongside group transitions.

```ts
interface MessageCreated {
  message: {                     // = OpenAPI components.schemas.Message
    id: string;                  // ObjectId hex. Ordering key and paging cursor
    groupId: string;
    clientMessageId: string;     // UUID v4 from the sender's outbox. The sender reconciles its pending bubble with it
    senderId: string | null;     // null for system messages
    type: 'text'|'system';
    body: string | null;         // text messages only, ≤ 1000 chars
    systemCode: string | null;   // e.g. 'payment_confirmed'. Rendered from ARB with params
    params: Record<string, string|number> | null;
    createdAt: string;
  };
}
```

**System message keys** (`systemCode`, `params`; posted by the server only after the state change commits, never with a push; ADR 0034):

| `systemCode` | `params` | Posted when |
|---|---|---|
| `group_created` | — | accept creates a new group |
| `host_changed` | `name` (new host) | a member becomes host |
| `member_joined` | `name` | an accepted request adds a member to an existing group |
| `member_left` | `name` | a member or the host leaves and the group stays alive |
| `meeting_point_set` | `label` | any member sets or changes the meeting point |
| `share_changed` | `name` | a member's `shareInr` that was already set changes, whether or not they had paid; not on the first entry |
| `payment_confirmed` | `name` (payer) | the host confirms a UPI payment or agrees to cash |
| `item_unavailable` | `name` (item owner) | the host marks a member's item unavailable |
| `order_placed` | `name` (host) | the host marks the order placed |
| `refund_reminder` | `name` (departed host) | a host who had been paid by UPI leaves; the refund happens outside the app |
| `refund_due` | `name` (departed joiner) | a joiner who had paid by UPI leaves and the group stays alive |
| `refund_item_unavailable` | `name` (item owner) | the host marks the item of a joiner who had paid by UPI unavailable; follows `item_unavailable` |

Clients render an unknown `systemCode` as a generic "Group updated" line.

```json
{ "eventId": "…", "v": 1, "sentAt": "…", "data": { "message": { "id": "6760…aa", "groupId": "6760…f2", "clientMessageId": "8f6d…", "senderId": "675e…88", "type": "text", "body": "I'm at the gate", "systemCode": null, "params": null, "createdAt": "2026-12-08T21:40:11Z" } } }
```

**Client:**
- Dedupe by `id`. The sender matches `clientMessageId` and flips its outbox tick to sent.
- A gap is detected by refetching `GET /v1/groups/:id/messages` after reconnect; messages are ordered by `id`, not `version`.

**FCM fallback:** **text messages only**, to members other than the sender who have **no live socket** (§2.5), and only when the `messages` category is enabled.
- Channel `messages`.
- Type `message`.
- Tag `message:{groupId}`, so later messages replace the earlier notification.
- Route `/groups/{groupId}`.
- Copy `notif_message_body`: "{name}: {message}", with the body truncated to 100 characters.
- System messages produce no push. Their meaningful counterparts already push through `group.updated`.
- **Delete at close:** messages and the chat-derived inbox row (`collapseKey = message:{groupId}`) are deleted immediately by the close procedure (ADR 0034 #1); chat text never outlives the group (data-model §2.12).

### 3.7 `run.updated`

**Room:** `user:{userId}` of the participants. For `created`, it also goes to every **connected** verified member of the circle (loop over `user:` rooms).

**Triggers:** [state-machines §5](state-machines.md#5-order-run): create, join, leave, `run.reminder`, host cancel, and `run.start` (converted or cancelled).

```ts
interface RunUpdated {
  op: 'created'|'joined'|'left'|'reminder'|'cancelled'|'converted';
  run: {                         // = OpenAPI components.schemas.Run (summary)
    id: string; circleId: string; circleName: string; title: string; platform: Platform;
    scheduledAt: string; hostId: string; hostName: string;
    participantCount: number; maxPeople: 4;
    joined: boolean;             // for this recipient
    status: 'scheduled'|'converted'|'cancelled';
    cancelReason: 'host_cancelled'|'not_enough_people'|'host_unavailable'|null;
    groupId: string | null;      // converted, only for eligible participants
  };
  notEligibleReason?: 'already_in_group';  // converted, for participants left out
}
```

```json
{ "eventId": "…", "v": 1, "sentAt": "…", "data": { "op": "reminder", "run": { "id": "6761…3c", "circleId": "6750…01", "circleName": "ABES Boys Hostel A", "title": "Evening snack run", "platform": "zepto", "scheduledAt": "2026-12-08T15:30:00Z", "hostId": "675e…19", "hostName": "Neha", "participantCount": 3, "maxPeople": 4, "joined": true, "status": "scheduled", "cancelReason": null, "groupId": null } } }
```

**FCM fallback:**

| op | To | Channel | Type | Route | Copy |
|---|---|---|---|---|---|
| `reminder` | participants | `order_runs` | `run_reminder` | `/runs/{runId}` | `notif_run_reminder_body`: "{circle} order run starts in 10 minutes" |
| `cancelled` | participants except the actor | `order_runs` | `run_cancelled` | `/runs` | `notif_run_cancelled_body`* |
| `converted` | eligible participants | `order_runs` | `run_started` | `/groups/{groupId}` | `notif_run_started_body`* |
| `created`, `joined`, `left` | — | | | | socket only |

### 3.8 `notification.created`

**Room:** `user:{userId}`. **Trigger:** every insert or upsert of an inbox row (`notifications`). Every push in §3.1–§3.7 creates one. For chat, one row per group is upserted on `collapseKey`; that row is deleted by the close procedure when the group closes (ADR 0034 #1; no event is emitted for the deletion, so an open inbox keeps showing the row until it is reloaded).

```ts
interface NotificationCreated {
  notification: {                // = OpenAPI components.schemas.Notification
    id: string;
    type: NotificationType;      // data-model §1
    category: 'nearby_orders'|'requests'|'order_updates'|'order_runs'|'messages'|'system';
    title: string; body: string; // rendered by the server (en)
    data: { route: string; groupId?: string; requestId?: string; runId?: string; intentId?: string };
    readAt: string | null;
    createdAt: string;
  };
  unreadCount: number;
}
```

**FCM:** — (the event *is* the inbox mirror of the push). The client updates the inbox badge and list.

### 3.9 `session.revoked` (new)

**Room:** `user:{userId}`, or a single socket for `replaced`. The server emits it, then calls `disconnect(true)`.

**Triggers:**
- the socket's token reached `exp` (§2.3);
- an admin suspended the account ([state-machines §6](state-machines.md#6-account));
- the account was deleted, in the app or on the web;
- the per-user socket limit was exceeded.

```ts
interface SessionRevoked { reason: 'token_expired'|'suspended'|'deleted'|'replaced'; }
```

**Client:**
- `token_expired` → refresh and reconnect (§2.3).
- `suspended` → stop the socket, show the suspended screen.
- `deleted` → sign out locally and clear local data.
- `replaced` → stay disconnected until next resume. Another device or tab of this user took the slot.

**FCM:** no. The device tokens of suspended or deleted users are removed. The app also learns the state from the next REST call (`ACCOUNT_SUSPENDED`/`ACCOUNT_DELETED`).

---

## 4. Event ↔ state-machine cross-reference

| state-machines § | Transition | Events |
|---|---|---|
| §1 Intent | create / edit | `nearby.changed` (added/updated) |
| §1 Intent | edit | `nearby.changed` (updated) to viewers who still qualify, (removed) to viewers the edit dropped |
| §1 Intent | renew | `intent.updated` (renewed) + `nearby.changed` (updated, new `expiresAt`) |
| §1 Intent | expiry notice | `intent.updated` (expiring) + FCM |
| §1 Intent | `→ expired` | `intent.updated` (expired) + FCM, `nearby.changed` (removed), `request.updated` (cancelled, `intent_ended`) for pending ones |
| §1 Intent | `→ cancelled` / `→ matched` | `nearby.changed` (removed), `intent.updated` |
| §2 Request | `→ pending` | `request.incoming` + FCM |
| §2 Request | `→ accepted` | `request.updated` + FCM (sender), `group.updated` (created / member_joined), `intent.updated` (matched), `request.updated` (cancelled, `group_joined`) for others |
| §2 Request | `→ declined` / `→ expired` | `request.updated` + FCM (sender), `nearby.changed` (removed) for the sender |
| §2 Request | `→ cancelled` | `request.updated` (no FCM) |
| §3 Group | any `version++` | `group.updated` (+ FCM per §3.5), and usually a system `message.created` |
| §3 Group | delivery reminder job | FCM + `notification.created` only |
| §4 Payment | each transition | `group.updated` (payment_updated) + FCM per §3.5 |
| §5 Run | create / join / leave | `run.updated` |
| §5 Run | reminder / cancel / start | `run.updated` + FCM; on convert also `group.updated` (created) |
| §6 Account | suspend / delete | `session.revoked`; side effects emit their own events (intent removed, requests cancelled, member_left) |

---

## 5. Delivery rules

### 5.1 Mutations
All state changes go through REST. A socket event never confirms the caller's own action; the REST response does. The caller also receives the resulting event (for example `group.updated` in its group room), and the version rule makes that harmless.

### 5.2 Group `version` ordering
This is the rule from [state-machines §3](state-machines.md#group-version-rule). For an incoming `group.updated`:
- `event.version == local.version + 1` → apply the snapshot.
- `event.version <= local.version` → **ignore** it (stale or duplicate).
- `event.version > local.version + 1` → a gap. **Refetch** `GET /v1/groups/{id}` and replace local state.

A REST response that contains a group (for example the result of `order-placed`) is applied with the same rule. Messages are not versioned; they are deduped by `id`.

### 5.3 Resync after (re)connect
On every `connect` event, including the first and after a cold start or token refresh, the client refetches what the current screen and global state need:

| State held | Refetch |
|---|---|
| Live intent strip / Home | `GET /v1/intents/me` |
| Nearby screen open | `GET /v1/nearby` |
| Pending outgoing / incoming requests | `GET /v1/requests?direction=out&status=pending`, `…direction=in&status=pending` |
| Active group (`activeGroupId` from `GET /v1/me`) | `GET /v1/groups/{id}`, then `GET /v1/groups/{id}/messages` (newest page). Then flush the drift outbox. |
| Runs screen | `GET /v1/runs?circleId=…` |
| Inbox badge | `GET /v1/notifications?limit=1` (unread count) |

Requests run in parallel, and each is debounced to **at most one per 5 s** per resource, so reconnect storms during a cold start stay cheap.

### 5.4 Dedupe between socket and FCM
- One domain event gets **one `eventId`** (UUID; v4 today, see §3.0). It is used in the socket envelope **and** the FCM `data.eventId`.
- The client keeps an in-memory LRU of the last **256** eventIds with a 10-minute TTL in the main isolate.
- **Foreground FCM** (`FirebaseMessaging.onMessage`):
  - Android does not display notification messages while the app is in the foreground.
  - If the `eventId` was already seen over the socket, **drop** the message.
  - Otherwise, treat it as a hint: trigger the §5.3 refetch for its resource and show an in-app `NbToast` (or the incoming-request sheet for `request_incoming`).
- **Background or terminated:**
  - The system tray shows the notification (§6).
  - A tap delivers `onMessageOpenedApp` or `getInitialMessage()`.
  - The app routes to `data.route`, after sign-in if needed, and marks the inbox row read over REST.
  - The background isolate handler only logs. It does no state work.
- **Inbox:** `notification.created` carries its **own** `eventId`, never the push's, because the app drops ids it has already seen on any channel (ADR 0035 #5). The inbox list is keyed by `notification.id`, so it cannot duplicate.

### 5.5 Foreground vs background
| App state | Socket | FCM handling |
|---|---|---|
| Foreground, on the related screen | live; the event updates the UI | suppressed by dedupe |
| Foreground, on another screen | live; the event updates global state | an in-app toast or banner. No system notification. |
| Background (> 10 s) or killed | disconnected (§2.5) | notification message shown by the system |

### 5.6 Nearby limits and privacy
- **Socket:** coalesced over 2 s per (viewer, intent); at most 30 events per minute per viewer, then `resync` (§3.1).
- **FCM "someone nearby started ordering":** at most **1 per viewer per 15 min**. Only same-platform viewers with an active intent, not in a group, in range, the category enabled and no live socket (ADR 0033 #7).
- **Privacy:**
  - `distanceM` is rounded to 5 m up to 100 m, 10 m up to 200 m, 50 m beyond (minimum 5, ADR 0031 #8). The 5 m rounding at short range is an accepted risk (ADR).
  - Payloads never include coordinates, bearing, raw distance, gender, email or UPI ID.
  - The radar position is synthetic on the client.
- Blocked users never appear in either direction. A new block immediately emits `nearby.changed {removed}` to both sides.

### 5.7 Error handling and observability
- The server logs every emit at `debug`: event, room, eventId and recipient count. It never logs payload bodies or tokens.
- Counters: connected sockets, emits per event type, FCM success and failure. FCM `UNREGISTERED` deletes the device token.
- The client reports socket state to the Dev menu (spec §18) and to `ServerStatusCubit`.

---

## 6. FCM payload contract

**Message type:** **notification + data** messages for every user-visible push.
- The system displays them reliably even when the app is killed, without the app's background isolate.
- The title and body are **rendered by the server in English** from a copy catalogue keyed by the same ARB keys as the app (§7).
- **No data-only messages** in v1. Silent sync is not needed, because the app resyncs on resume (§5.3).

**HTTP v1 shape** (`firebase-admin` `messaging().send`):

```json
{
  "token": "<device token>",
  "notification": { "title": "Nearbae", "body": "Kunal wants to add 1 item (₹30) to your order" },
  "data": {
    "eventId": "0193b7c2-…", "v": "1", "type": "request_incoming",
    "route": "/requests/incoming/6760…07", "requestId": "6760…07",
    "expiresAt": "2026-12-08T21:16:00.000Z", "notificationId": "6760…b1"
  },
  "android": {
    "priority": "HIGH",
    "ttl": "60s",
    "collapseKey": "request:6760…07",
    "notification": {
      "channelId": "requests", "icon": "ic_stat_nearbae", "color": "#2455C5", "visibility": "PRIVATE",
      "tag": "request:6760…07", "clickAction": "FLUTTER_NOTIFICATION_CLICK"
    }
  }
}
```

**Data keys** (all strings, since FCM data values must be strings):

| Key | Always | Meaning |
|---|---|---|
| `eventId` | yes | Dedupe (§5.4) |
| `v` | yes | Payload version, `"1"` |
| `type` | yes | `NotificationType` (data-model §1) |
| `route` | yes | In-app deep link (go_router path) |
| `notificationId` | when an inbox row exists (from Phase 8; absent in Phase 5) | Inbox row to mark read on open |
| `groupId` / `requestId` / `runId` / `intentId` | when relevant | Target ids |
| `expiresAt` | `request_incoming` | Drop a tap after expiry |

**Channels and Android settings** (the channels are created by the app at startup; their names and descriptions come from ARB):

| Channel ID | §14 category | Importance | Priority | TTL | Types |
|---|---|---|---|---|---|
| `nearby_orders` | Nearby orders | default | normal | 15 min | `nearby_order`, `intent_expiring`, `intent_expired` |
| `requests` | Requests | **high** | **high** | 60 s (incoming), 15 min (others) | `request_incoming`, `request_accepted`, `request_declined`, `request_expired` |
| `order_updates` | Order updates | high | high | 1 h | `payment_*`, `order_placed`, `item_unavailable`, `member_left`, `host_needed`, `host_nudge`, `delivery_reminder`, `group_closed`, `refund_due`, `rate_order` (reminders and the nudge: normal priority, §3.5) |
| `order_runs` | Order runs | default | normal | 10 min (reminder), 1 h (others) | `run_reminder`, `run_cancelled`, `run_started` |
| `messages` | Messages | high | high | 1 h | `message` |
| `system` | (not user-toggleable) | low | normal | 24 h | reserved (e.g. legal re-acceptance) |

**Common rules:**
- **Icon:** `ic_stat_nearbae`, copied from `brand/android/notification/drawable-*/` into `android/app/src/main/res/drawable-*/`. It is also declared as the default FCM icon in `AndroidManifest.xml` (`com.google.firebase.messaging.default_notification_icon`).
- **Accent colour:** `#2455C5` (`default_notification_color`).
- **Default channel:** `default_notification_channel_id` = `order_updates`.
- **Lock-screen privacy (ADR 0025):** every push sets `android.notification.visibility = "PRIVATE"`, so on a secure lock screen Android shows only "Nearbae" with the content hidden. Notifications the **app** renders itself (foreground, via `flutter_local_notifications`) also set `NotificationVisibility.private`, so the secure lock screen shows only "Nearbae" and "Contents hidden" (flutter_local_notifications 23 cannot set a custom public version; `notif_public_generic` is reserved for when it can, ADR 0032). The §14 copy (names, distance, chat text) appears only in the private version after unlock.
- **Size:** FCM rejects payloads over **4096 bytes**, so the server enforces:
  - title ≤ 80 chars;
  - body ≤ 200 chars (chat ≤ 100), truncated with `…`;
  - ids only in `data`, never snapshots;
  - a measured `JSON.stringify` size of ≤ 3.5 KB, logged as an error and then truncated if exceeded.
- **User settings:** every push checks `users.settings.notifications[category]`. A disabled category still writes the inbox row, with no push.
- **Multi-device:** the push is sent to each of the user's device tokens. A failed token with `UNREGISTERED` or `INVALID_ARGUMENT` is deleted.
- **Android 13+:** `POST_NOTIFICATIONS` runtime permission is requested at the end of onboarding, with a rationale screen. If it is denied, the inbox and sockets still work.

---

## 7. Copy keys (ARB ↔ server catalogue)

The server holds `apps/server/src/notifications/copy.en.ts`, keyed by the **same keys** as `apps/mobile/lib/l10n/app_en.arb`. A CI check (Phase 8) fails if the key sets differ. Placeholders use ARB `{name}` syntax. Amounts use `₹` with no decimals, and distances use `~25 m`.

| Key | Source | English copy |
|---|---|---|
| `notif_nearby_ordering_body` | §14 | {name} is ordering on {platform}, {distance} away. Need anything? |
| `notif_request_incoming_body` | §14 | {name} wants to add 1 item ({amount}) to your order |
| `notif_request_incoming_together_body` | **ADR 0032** | {name} wants to order together on {platform} |
| `notif_request_accepted_body` | §14 | Match found! Chat with {name} now |
| `notif_request_declined_body` | §14 | {name} couldn't take it. Still searching nearby… (also used for `request_expired`) |
| `notif_payment_sent_body` | §14 | {name} paid {amount} |
| `notif_order_placed_body` | §14 | {host} placed the order |
| `notif_item_unavailable_body` | §14 | {item} is out of stock. Choose what to do |
| `notif_delivery_reminder_body` | §14 | Has your order arrived? Tap to mark received |
| `notif_host_nudge_body` | ADR 0034 #10 | Pick a host to keep your order going |
| `notif_payment_reminder_body` | ADR 0034 #8 | {host} is waiting for your payment |
| `notif_refund_due_body` | ADR 0034, 2026-12-23 | Outside the app, please refund {name} {amount}, … |
| `notif_run_reminder_body` | §14 | {circle} order run starts in 10 minutes |
| `notif_message_body` | §14 | {name}: {message} |
| `notif_payment_confirmed_body` | **approved 2026-12-08** | {host} confirmed your payment of {amount} |
| `notif_payment_rejected_body` | **approved 2026-12-08** | {host} hasn't received your payment yet. Please check and try again |
| `notif_member_left_body` | **approved 2026-12-08** | {name} left the order |
| `notif_host_needed_body` | **approved 2026-12-08** | The host left. Become host or the group closes in 10 minutes |
| `notif_rate_order_body` | **approved 2026-12-08** | Order complete. Rate the people you pooled with |
| `notif_group_closed_body` | **approved 2026-12-08** | Your order group was closed |
| `notif_intent_expiring_body` | **approved 2026-12-08** | Your search ends in {minutes} minutes. Renew to keep looking |
| `notif_intent_expired_body` | **approved 2026-12-08** | Your search expired. Tap to renew |
| `notif_run_cancelled_body` | **approved 2026-12-08** | The {circle} order run was cancelled |
| `notif_run_started_body` | **approved 2026-12-08** | The {circle} order run has started. Open the group chat |

The default title for every push is the app name (`notif_title_default` = "Nearbae"). The 10 non-§14 texts above were **Approved by human 2026-12-08**.

---

## 8. Testing notes

**Server (Jest e2e, Phases 4–8):**
- Boot the Nest app on an ephemeral port with `mongodb-memory-server`. Replace `firebase-admin` auth, App Check and messaging with in-memory fakes:
  - the token verifier maps `token-<uid>` to a uid with a configurable `exp`;
  - the messaging fake records every `send` call.
- Connect **real** `socket.io-client` 4.8 clients with `transports: ['websocket']` and `auth: {token}`.
- Cases:
  1. The handshake rejects a missing or invalid token (`UNAUTHENTICATED`), a suspended user (`ACCOUNT_SUSPENDED`), and a failing App Check when enforced (`APP_CHECK_FAILED`).
  2. The client joins `user:` and, if `activeGroupId` is set, `group:` on connect.
  3. A REST mutation emits the expected event to the expected rooms only. Assert that another user's socket receives nothing.
  4. `group.updated.version` increases by exactly 1 per mutation. Concurrent conflicting mutations yield one success and one guard error, never two versions with the same number.
  5. Token expiry: with a fake `exp = now + 1 s`, expect `session.revoked {token_expired}` and then a disconnect.
  6. The domain socket event and the FCM fake share the same `eventId`; `notification.created` has its own. FCM is skipped when a live socket exists for the message and nearby rules.
  7. Nearby coalescing (2 s) and the 15 min push limit, using fake timers.
  8. Visibility: blocked, same-group, hidden and mutual-radius pairs never receive `nearby.changed` about each other.
  9. Leaving a group triggers the final `group.updated` and then no further group events.
- **Contract test:** every emitted payload is validated with Ajv against the JSON Schemas exported from `docs/api/openapi.yaml` components plus the `Rt*` envelope schemas.

**App (Flutter):**
- Wrap `socket_io_client` behind a `RealtimeClient` interface that exposes typed `Stream`s, and fake it in BLoC tests (`bloc_test`).
- Cases: version apply, ignore and refetch; eventId dedupe between the fake socket and the fake FCM; resync calls on `connect`; the countdown using `expiresAt` with `sentAt` skew; routing from FCM `data.route`.
- One patrol E2E (Phase 6) against a local server with seed users, covering request → accept → group events on two emulators.

---

## 9. Open questions

1. ~~Payload schemas in `openapi.yaml`?~~ **Resolved:** yes; the `Rt*` components are in `docs/api/openapi.yaml`.
2. ~~Draft notification copy~~ **Resolved:** the 10 texts were approved by the human on 2026-12-08.
3. Should `nearby_orders` pushes also reach users **without** an active intent who opted in? That would need a stored "home location", which the privacy policy does not cover. Proposed: **no**; only users with an active intent.
4. Should backgrounding disconnect after a 10 s grace (§2.5)? This saves Render hours but makes chat in split-screen or picture-in-picture rely on FCM. Proposed: **yes**.
