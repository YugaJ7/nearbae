# Nearbae — Data model (MongoDB Atlas free cluster, Mongoose)

Status: **Phase 0 draft, awaiting review**. It extends `docs/SPEC.md` §6.4. The lifecycles are in `docs/state-machines.md`.

## 0. Conventions

- **IDs.** `_id` is an ObjectId. The API exposes it as a 24-character hex string. Every foreign key is `ObjectId` with a `ref`.
- **Timestamps.** Mongoose `timestamps: true` adds `createdAt` and `updatedAt` (BSON Date, UTC) to every collection unless a table says otherwise. The API uses ISO-8601 strings.
- **Money.** Whole rupees as `Int32`, with field names ending in `Inr`. No paise and no floats.
- **Location.**
  - GeoJSON `Point { type: "Point", coordinates: [lng, lat] }`. Longitude comes first.
  - Coordinates are rounded **on write** to 4 decimal places, which is about 11 m N–S and about 10 m E–W at 28°N.
  - Coordinates are **never** returned to other users. The API exposes only `distanceM` (rounded to 5 m up to 100 m, 10 m up to 200 m, and 50 m beyond; min 5 m, ADR 0031) and the landmark (`circleName` is `null` in v1).
  - **No user location on the server (ADR 0030 #1).** The app keeps the user's last location on the device, rounded to 4 decimal places, plus the landmark. It sends it only with an intent or a nearby query (circle search `near=` is v2).
- **Enums** are snake_case strings and are canonical for the API (§1). Mongoose schemas use `enum:` validation.
- **Strings** are trimmed. Free-text limits are enforced by DTOs and the schema (`maxlength`).
- **TTL indexes:**
  - They are single-field only, with `expireAfterSeconds: 0` on a "delete at" date unless a table says otherwise.
  - Mongo's TTL monitor runs about **every 60 s**, so deletion can lag. Queries must therefore **also filter on time** (for example `expiresAt > now`), and lifecycle jobs do the real work. TTL is the backup.
  - A document whose TTL field is missing or not a date is never TTL-deleted.
- **Geo queries.**
  - `2dsphere` indexes; nearby uses `$geoNear`, which must be the first pipeline stage.
  - `maxDistance` is in metres, set to `min(viewer.radiusM, 500)`. A later stage keeps only `distance <= author.radiusM` (both radii must cover the distance).
- **Concurrency.** Every state change is a single `findOneAndUpdate` with its guard in the filter. Group changes also `$inc: { version: 1 }`.
- **Read preference** is primary. The free tier is a 3-node replica set, so multi-document transactions are available. They are used only for **group creation** and the **close procedure**.

## 1. Canonical enums

| Enum | Values |
|---|---|
| `UserStatus` | `active`, `suspended`, `deleted` |
| `Gender` | `female`, `male`, `other`, `prefer_not` |
| `AvatarType` | `initial`, `preset` |
| `ThemePreference` | `system`, `light`, `dark` |
| `NotificationCategory` | `nearby_orders`, `requests`, `order_updates`, `order_runs`, `messages`, `system` |
| `CircleType` | `hostel`, `pg`, `society`, `flat`, `office` |
| `CircleStatus` | `active`, `archived` |
| `MembershipRole` | `member`, `admin` |
| `VerifiedBy` | `code`, `email`, `admin` |
| `IntentMode` | `need_item`, `ordering` |
| `Platform` | `blinkit`, `zepto`, `swiggy_instamart`, `flipkart_minutes`, `bigbasket`, `amazon_now` |
| `RadiusM` | `50`, `100`, `200`, `500` (integer, ADR 0031) |
| `IntentStatus` | `active`, `matched`, `cancelled`, `expired` |
| `RequestStatus` | `pending`, `accepted`, `declined`, `expired`, `cancelled` |
| `RequestCancelReason` | `sender_cancelled`, `intent_ended`, `group_joined`, `group_full`, `blocked`, `account_closed` |
| `GroupOrigin` | `match`, `run` |
| `GroupStatus` | `open`, `host_needed`, `ordered`, `closed` |
| `GroupCloseReason` | `completed`, `host_left`, `not_enough_members`, `admin_closed` |
| `MemberRole` | `host`, `joiner` |
| `MemberState` | `active`, `left` |
| `PaymentMethod` | `upi`, `cash` |
| `PaymentStatus` | `not_applicable`, `pending`, `sent`, `confirmed`, `cash_proposed`, `cash_agreed` |
| `MessageType` | `text`, `system` |
| `RunStatus` | `scheduled`, `converted`, `cancelled` |
| `RunCancelReason` | `host_cancelled`, `not_enough_people`, `host_unavailable` |
| `RatingTag` | `paid_on_time`, `easy_handover`, `friendly` |
| `ReportReason` | `harassment`, `unsafe_behaviour`, `no_show`, `payment_issue`, `fake_profile`, `underage`, `spam`, `other` |
| `ReportStatus` | `open`, `actioned`, `dismissed` |
| `ReportAction` | `none`, `warned`, `suspended`, `deleted` |
| `NotificationType` | `nearby_order`, `request_incoming`, `request_accepted`, `request_declined`, `request_expired`, `intent_expiring`, `intent_expired`, `payment_sent`, `payment_confirmed`, `payment_rejected`, `order_placed`, `item_unavailable`, `member_left`, `host_needed`, `delivery_reminder`, `group_closed`, `rate_order`, `run_reminder`, `run_cancelled`, `run_started`, `message` |
| `DevicePlatform` | `android`, `ios` |
| `JobType` | `request.expire`, `intent.expiry-notice`, `intent.expire`, `group.host-dropout`, `group.delivery-reminder`, `group.purge`, `run.reminder`, `run.start`, `account.purge` |
| `JobStatus` | `pending`, `running`, `done`, `failed`, `cancelled` |

## 2. Collections

Size estimates are BSON sizes before WiredTiger compression; the budget in §4 uses them as a conservative upper bound.

### 2.1 `users`
| Field | Type | Req | Notes |
|---|---|---|---|
| firebaseUid | String | yes* | `$unset` on soft delete |
| email | String (lowercase) | yes* | `$unset` on soft delete |
| emailDomain | String | yes | e.g. `abes.ac.in`; used for circle auto-join. Kept after soft delete until purge (no PII alone) |
| emailVerified | Boolean | yes | From the Firebase token |
| name | String ≤ 40 | yes after onboarding | |
| gender | `Gender` | yes after onboarding | Optional (`prefer_not` available); kept in v1 but unused for matching or visibility (ADR 0031) |
| avatar | `{ type: AvatarType, value: String }` | yes | `initial` → colour token id; `preset` → preset id |
| upiId | String ≤ 60 | no | Validated `^[\w.\-]{2,256}@[a-zA-Z]{2,64}$`; shown only to fellow group members |
| stats | `{ ratingUp: Int, ratingDown: Int, ordersPooled: Int, feesSavedInr: Int }` | yes | Default zeros. Updated with `$inc` |
| settings.notifications | `{ nearby_orders, requests, order_updates, order_runs, messages: Boolean }` | yes | Default all `true` |
| settings.verifiedOnly | Boolean | yes | Default `false`; v2 (switched off in v1 with circles, ADR 0031) |
| settings.theme | `ThemePreference` | yes | Default `system`; the app's local value is authoritative |
| legal | `{ termsVersion: String, privacyVersion: String, acceptedAt: Date, ageConfirmedAt: Date }` | no until accepted | |
| status | `UserStatus` | yes | Default `active` |
| activeGroupId | ObjectId → groups | no | Default `null`. **Enforces one active group per user** (conditional update `{_id, activeGroupId: null}`, except an open group host with room accepting joiners, ADR 0032) |
| moderation | `{ openReportCount: Int, hiddenFromNearby: Boolean }` | yes | `openReportCount` counts only **qualifying** open reports: distinct reporters who shared a group or a request with the target in the last 30 days (ADR 0025, anti-brigading). Hidden when `openReportCount >= 3`. When a report is actioned or dismissed the count is decremented (if it was qualifying) and `hiddenFromNearby` is cleared once the count is < 3, unless `status = suspended` |
| lastNearbyPushAt | Date | no | Throttles the "someone nearby is ordering" push to max 1 per 15 min per receiver (ADR 0032); given back when the push reached no device |
| requestLockSeq | Int | no | Bumped inside every request-send transaction for both users, so parallel sends serialise (threat model T13l) |
| deletedAt | Date | no | Set on soft delete |
| isSeed | Boolean | no | Dev seed users only (`ENABLE_DEV_ROUTES`) |

\* required while `status != deleted`.

**Indexes:**
- `{firebaseUid: 1}` unique, partial `{firebaseUid: {$type: "string"}}`
- `{email: 1}` unique, partial `{email: {$type: "string"}}`
- `{status: 1, deletedAt: 1}`

**Writes:** created on the first session; profile changes are occasional; `stats` and `moderation` use `$inc`.
**Size:** about 1.2 KB.
**Retention:** until account deletion + 7 days (`account.purge` job; no TTL because the purge must cascade).

### 2.2 `circles` *(v2 — switched off in v1 via `CIRCLES_ENABLED=false`, ADR 0031)*
| Field | Type | Req | Notes |
|---|---|---|---|
| name | String ≤ 60 | yes | |
| type | `CircleType` | yes | |
| city | String ≤ 40 | yes | |
| location | GeoJSON Point | yes | Rounded like intents. Used only for search suggestions |
| landmark | String ≤ 80 | no | |
| inviteCode | String (8 chars, Crockford base32, uppercase) | yes | Regenerable by a circle admin (v2; no circle admins in v1) |
| emailDomains | [String] | no | Lowercase; signing in with these verifies membership (v2). **Set only by a staff admin** (`PATCH /v1/admin/circles/:id`); never by the circle creator. Domains in `appConfig.freeMailDomains` are rejected (ADR 0024) |
| adminIds | [ObjectId → users] | yes | v2 (no circle admins in v1) |
| memberCount | Int | yes | `$inc` on join and leave |
| status | `CircleStatus` | yes | Default `active` |
| createdBy | ObjectId → users | yes | |

**Indexes:**
- `{location: "2dsphere"}`
- `{inviteCode: 1}` unique
- `{emailDomains: 1}` (multikey)
- text index `{name: "text", landmark: "text"}`

**Size:** about 0.8 KB.
**Retention:** permanent while `active`. It contains no personal data except `adminIds` and `createdBy`, which are scrubbed on admin account purge.

### 2.3 `memberships` *(v2 — switched off in v1 via `CIRCLES_ENABLED=false`, ADR 0031)*
| Field | Type | Req | Notes |
|---|---|---|---|
| userId | ObjectId → users | yes | |
| circleId | ObjectId → circles | yes | |
| role | `MembershipRole` | yes | |
| verifiedBy | `VerifiedBy` | yes | Every membership is "verified"; there is no unverified membership state |

**Indexes:**
- `{userId: 1, circleId: 1}` unique
- `{circleId: 1}`

**Size:** about 0.15 KB.
**Retention:** until the user leaves or the account is purged.

### 2.4 `intents`
| Field | Type | Req | Notes |
|---|---|---|---|
| userId | ObjectId → users | yes | |
| groupId | ObjectId → groups | no | Set for the host's **find-more** intent |
| circleIds | [ObjectId] | yes | v2 (always empty in v1, ADR 0031) |
| mode | `IntentMode` | yes | |
| platform | `Platform` | yes | |
| itemName | String ≤ 60 | yes | |
| amountInr | Int 1–5000 | yes | Item value / share |
| cartValueInr | Int 0–20000 | no | `ordering` mode: current cart, used for "₹X to free delivery" |
| freeDeliveryThresholdInr | Int 1–2000 | no | User-entered threshold from their delivery app (varies: ₹99/₹199/₹499); drives the free-delivery hints (ADR 0026) |
| deliveryFeeInr | Int 0–200 | no | User-entered fee they would pay alone; snapshotted as the member's `feeSavedInr` (ADR 0026) |
| radiusM | `RadiusM` | yes | Default 50 (auto-widens 50 → 100 → 200 → 500 m) |
| location | GeoJSON Point | while `active` | **`$unset` on any terminal transition** |
| landmark | String ≤ 80 | no | |
| circleOnly | Boolean | yes | v2 (switched off in v1 with circles, ADR 0031) |
| authorVerified | Boolean | yes | v2 (with circles, ADR 0031) |
| status | `IntentStatus` | yes | |
| renewCount | Int | yes | |
| expiresAt | Date | yes | `createdAt + 30 min`; on renew `now + 30 min`; on terminal transition `now` |

**Indexes:**
- `{location: "2dsphere", status: 1}`: compound 2dsphere for `$geoNear` with the `status: active` filter
- `{userId: 1}` **unique, partial `{status: "active"}`**: one active intent per user
- `{expiresAt: 1}` **TTL** `expireAfterSeconds: 0`: the document (and its location) disappears ≤ ~60 s after expiry or end
- `{groupId: 1}` partial `{groupId: {$exists: true}}`

**Writes:** about 1 create and 0–3 updates per search.
**Size:** about 0.6 KB.
**Retention:** at most 30 min per renewal (privacy policy: "Deleted 30 minutes after posting").

### 2.5 `requests`
Constants: `REQUEST_TTL_MS = 60_000` (60 s), `MAX_PENDING_OUTGOING = 3`, `MAX_SENDS_PER_HOUR = 20` (`SEND_WINDOW_MS = 3_600_000`), `REQUEST_PURGE_AFTER_MS = 24 * 3_600_000` (24 h).

| Field | Type | Req | Notes |
|---|---|---|---|
| fromUserId | ObjectId → users | yes | |
| toUserId | ObjectId → users | yes | |
| fromIntentId | ObjectId → intents | yes | Defines the sender's "search": targets declined/expired from it stay hidden from it |
| toIntentId | ObjectId → intents | yes | |
| fromMode | `IntentMode` | yes | Sender's intent mode snapshot (`need_item` \| `ordering`, ADR 0032) |
| toMode | `IntentMode` | yes | Receiver's intent mode snapshot (`need_item` \| `ordering`, ADR 0032) |
| platform | `Platform` | yes | Snapshot |
| amountInr | Int ≥ 1 | yes | Sender's amount snapshot in whole rupees (ADR 0032: no item name) |
| distanceM | Int ≥ 0 | yes | Snapshot shown on the incoming screen |
| groupId | ObjectId → groups | no | Default `null`. The group being extended (find-more), or the group created on accept |
| status | `RequestStatus` | yes | Default `pending` |
| cancelReason | `RequestCancelReason` | no | Default `null` |
| expiresAt | Date | yes | `createdAt + REQUEST_TTL_MS` (60 s) |
| respondedAt | Date | no | Default `null` |
| purgeAt | Date | yes | `expiresAt + REQUEST_PURGE_AFTER_MS` (24 h); reset to `respondedAt + 24 h` when resolved |

**Indexes:**
- `{toUserId: 1, status: 1}`: incoming list
- `{fromUserId: 1, status: 1}`: the pending-outgoing limit of 3 (`MAX_PENDING_OUTGOING`)
- `{fromUserId: 1, createdAt: -1}`: the 20 per hour throttle (`MAX_SENDS_PER_HOUR`)
- `{fromIntentId: 1, status: 1}`: hidden targets for this search
- `{toUserId: 1, toIntentId: 1, status: 1}`: incoming/pending requests for a target intent
- `{status: 1, expiresAt: 1}`: expiry sweep
- `{fromUserId: 1, toUserId: 1}` **unique, partial `{status: "pending"}`**: one pending request per ordered pair (the service also checks the reverse direction)
- `{purgeAt: 1}` **TTL** `expireAfterSeconds: 0`

**Size:** about 0.5 KB.
**Retention:** at most 24 h after expiry or resolution, which is within the privacy policy's "48 h after the order closes".

### 2.6 `groups`
Constants: `MAX_GROUP_MEMBERS = 4`.

| Field | Type | Req | Notes |
|---|---|---|---|
| origin | `GroupOrigin` (`match` \| `run`) | yes | |
| runId | ObjectId → runs | no | *(Phase 6+ / v2)* When `origin = run` |
| platform | `Platform` | yes | |
| hostId | ObjectId → users | no | Default `null` (`null` while `host_needed`; orderer is default host, ADR 0032) |
| hostUpiId | String ≤ 60 | no | Default `null`. **Pinned** from the host's profile when the host is set (creation, become-host); later profile edits do not change it. Returned only to current **active** members (ADR 0025) |
| members | [Member] (≤ 4 active) | yes | See below |
| activeCount | Int 0–4 | yes | Denormalised count of `state: "active"` members, used for the atomic max-4 (`MAX_GROUP_MEMBERS`) check |
| status | `GroupStatus` | yes | |
| version | Int | yes | Default `1`; `$inc` on every snapshot-visible change |
| freeDeliveryThresholdInr | Int | no | Default `null`. Copied from the receiving intent when the group forms (ADR 0026) |
| hostNeededSince | Date | no | Default `null` |
| findMoreIntentId | ObjectId → intents | no | Default `null` |
| closeReason | `GroupCloseReason` | no | *(Phase 6+)* |
| meetingPoint | `{ label: String ≤ 60, note: String ≤ 120, setBy: ObjectId, setAt: Date }` | no | *(Phase 6+)* Public place as **text only**, no coordinates |
| orderPlacedAt | Date | no | *(Phase 6+)* |
| remindersSent | Int 0–3 | no | *(Phase 6+)* |
| closedAt | Date | no | *(Phase 6+)* |
| purgeAt | Date | no | *(Phase 6+)* `closedAt + 48 h`; **absent while active**, so TTL ignores the document |

`Member` sub-document:

| Field | Type | Notes |
|---|---|---|
| userId | ObjectId → users | |
| role | `MemberRole` | `host` \| `joiner` |
| state | `MemberState` | Default `active`. Left members stay for refund reminders and the audit trail until purge |
| item | `{ name: String, amountInr: Int } \| null` | Default `null`; **`null` in Phase 5** (items are shared inside the group in Phase 6+, ADR 0032) |
| shareInr | Int ≥ 0 | What this joiner pays the host |
| feeSavedInr | Int ≥ 0 | Snapshot at join: the member's intent `deliveryFeeInr`, else `appConfig.defaultFeeSavedInr` (ADR 0026) |
| payment | `{ status: PaymentStatus }` | Host: `not_applicable` (`method`, `sentAt`, `confirmedAt` are Phase 6+) |
| itemUnavailable | Boolean | Default `false` *(Phase 6+)* |
| receivedAt | Date? | Default `null` *(Phase 6+)* |
| joinedAt | Date | |
| leftAt | Date? | Default `null` *(Phase 6+)* |

**Indexes:**
- `{"members.userId": 1, status: 1}`: "my active group" and the order list
- `{status: 1, orderPlacedAt: 1}` *(Phase 6+)*: admin/ops queries for long-running ordered groups (no automatic close; ADR 0023)
- `{purgeAt: 1}` **TTL** *(Phase 6+)*: a backup for the `group.purge` job

**Writes:** about 10–25 updates per group lifetime.
**Size:** about 2.5 KB.
**Retention:** active life plus 48 h after close.

### 2.7 `messages`
| Field | Type | Req | Notes |
|---|---|---|---|
| groupId | ObjectId → groups | yes | |
| senderId | ObjectId → users | no | `null` for system messages |
| clientMessageId | String (UUID v4) | yes | From the app outbox. For system messages, a server UUID |
| type | `MessageType` | yes | |
| body | String ≤ 1000 | for `text` | |
| systemCode | String | for `system` | e.g. `payment_confirmed`; the app renders it from ARB with `params` |
| params | Object (small) | no | e.g. `{ name, amountInr }` |
| purgeAt | Date | no | Set to the group's `purgeAt` by the close procedure |

**Indexes:**
- `{groupId: 1, _id: -1}`: paging (`before=` cursor = message id)
- `{groupId: 1, clientMessageId: 1}` **unique**: idempotent sends
- `{purgeAt: 1}` **TTL**

**Size:** about 0.35 KB.
**Retention:** the group's purge date (the `group.purge` job deletes them; TTL is the backup).

### 2.8 `runs` *(v2 — switched off in v1 with circles, ADR 0031)*
| Field | Type | Req | Notes |
|---|---|---|---|
| circleId | ObjectId → circles | yes | |
| hostId | ObjectId → users | yes | |
| platform | `Platform` | yes | |
| title | String ≤ 60 | yes | |
| scheduledAt | Date | yes | ≤ 7 days ahead |
| maxPeople | Int | yes | Fixed 4 |
| participants | [{ userId, item: {name, amountInr}, shareInr, joinedAt }] | yes | Includes the host |
| status | `RunStatus` | yes | |
| cancelReason | `RunCancelReason` | no | |
| groupId | ObjectId → groups | no | After conversion |
| reminderSentAt | Date | no | |
| purgeAt | Date | yes | `scheduledAt + 48 h` |

**Indexes:**
- `{circleId: 1, scheduledAt: 1}`
- `{"participants.userId": 1, status: 1}`
- `{purgeAt: 1}` **TTL**

**Size:** about 1.2 KB.

### 2.9 `ratings`
| Field | Type | Req | Notes |
|---|---|---|---|
| groupId | ObjectId | yes | Opaque after group purge |
| fromUserId / toUserId | ObjectId → users | yes | |
| positive | Boolean | yes | |
| tags | [`RatingTag`] | no | Only with `positive = true` |

**Indexes:**
- `{groupId: 1, fromUserId: 1, toUserId: 1}` unique
- `{toUserId: 1}`
- `{createdAt: 1}` **TTL 90 days** (ADR 0019 #15)

Writes are accepted only while the group is `closed` and not purged, and only between members who were active at close. Each write applies `$inc` to the target's `stats.ratingUp` or `stats.ratingDown`, and the totals stay on `users`.
**Size:** about 0.2 KB.

### 2.10 `blocks`
`userId`, `blockedUserId`, `createdAt`, `expiresAt?`.

**Indexes:**
- `{userId: 1, blockedUserId: 1}` unique
- `{blockedUserId: 1}` (reverse lookup for "never see each other")
- `{expiresAt: 1}` **TTL** (`expireAfterSeconds: 0`)

**Size:** about 0.1 KB.
**Retention:** **1 year** (privacy policy: "Reports and blocks — up to 1 year"). `expiresAt = createdAt + 365 d`. While an **open** report links the same pair, `expiresAt` is `$unset` (TTL ignores the doc) and it is set again to `max(now, createdAt + 365 d)` when the report is resolved. Also deleted when either account is purged or the user unblocks. The blocker is **not** notified when a block expires; the user can block again (ADR 0025).

### 2.11 `reports`
| Field | Type | Req | Notes |
|---|---|---|---|
| reporterId | ObjectId → users | yes | |
| targetUserId | ObjectId → users | yes | |
| groupId | ObjectId | no | |
| reason | `ReportReason` | yes | |
| details | String ≤ 1000 | no | |
| evidence | `{ messages: [{senderId, body, createdAt}] ≤ 50 }` | no | Snapshot of the group chat taken **at report time**, because the chat is purged after 48 h (privacy policy exception for active safety reports) |
| status | `ReportStatus` | yes | |
| resolution | `{ action: ReportAction, note: String, adminId: ObjectId, resolvedAt: Date }` | no | |

**Indexes:**
- `{status: 1, createdAt: -1}`: admin queue
- `{targetUserId: 1, status: 1}`: open-report count for auto-hide
- `{reporterId: 1, targetUserId: 1}` unique partial `{status: "open"}`: one open report per pair, so 3 reports means 3 distinct reporters

**Size:** about 1–15 KB with evidence.
**Retention:** proposed: `evidence` is `$unset` 30 days after resolution, the report is kept 1 year (§6).

### 2.12 `notifications` (inbox)
| Field | Type | Req | Notes |
|---|---|---|---|
| userId | ObjectId → users | yes | |
| type | `NotificationType` | yes | |
| category | `NotificationCategory` | yes | |
| title / body | String ≤ 80 / ≤ 200 | yes | Rendered English text (also used as the FCM payload) |
| data | `{ route: String, groupId?, requestId?, runId?, intentId? }` | yes | Deep-link target |
| collapseKey | String | no | e.g. `message:{groupId}`. Chat messages **upsert** one inbox row per group, not one per message. The `group.purge` job **deletes** every row with `collapseKey = message:{groupId}`, so chat text never outlives the 48 h chat retention |
| readAt | Date | no | |

**Indexes:**
- `{userId: 1, createdAt: -1}`
- `{userId: 1, collapseKey: 1}` unique partial `{collapseKey: {$type: "string"}}`
- `{createdAt: 1}` **TTL 30 days** (`expireAfterSeconds: 2592000`)

**Size:** about 0.4 KB.

### 2.13 `devices` *(was `deviceTokens` in the design)*
| Field | Type | Req | Notes |
|---|---|---|---|
| userId | ObjectId → users | yes | |
| token | String ≤ 4096 | yes | `DEVICE_TOKEN_MAX_LENGTH = 4096` |
| platform | `DevicePlatform` | yes | `android` \| `ios` |
| appVersion | String | yes | Matches `/^\d+\.\d+\.\d+$/` (`APP_VERSION_PATTERN`) |
| lastSeenAt | Date | yes | Updated on registration |

**Indexes:**
- `{userId: 1}`
- `{token: 1}` unique
- `{lastSeenAt: 1}` **TTL 60 days** (`expireAfterSeconds: 5184000`, `DEVICE_TTL_SECONDS`). The app re-registers on every launch; FCM `UNREGISTERED` errors delete the row at once, and `POST /v1/me/devices/unregister` removes it on sign-out (ADR 0032).

**Size:** about 0.3 KB.

### 2.14 `jobs`
> **Phase 5 note:** Request expiry no longer uses the `jobs` collection — it runs via an in-process timer per pending request plus a 5 s sweeper backstop (`apps/server/src/requests/request-expiry.ts`); see `docs/state-machines.md` §7 and ADR 0032.

| Field | Type | Notes |
|---|---|---|
| type | `JobType` | |
| runAt | Date | |
| payload | Object | IDs only, never PII |
| dedupeKey | String | Unique; scheduling the same timer twice is a no-op |
| status | `JobStatus` | |
| attempts / maxAttempts | Int | Default max 5 |
| lockedUntil / lockedBy | Date / String | Claim lease (60 s) |
| lastError | String ≤ 500 | |
| completedAt | Date | Set on `done`, `failed` or `cancelled` |

**Indexes:**
- `{status: 1, runAt: 1}`
- `{dedupeKey: 1}` unique
- `{completedAt: 1}` **TTL 7 days**

**Size:** about 0.3 KB.

### 2.15 `orderHistory` (new, decision 2026-12-08)
One row per **active member** of a group that closed with the order placed (`completed`, the only close reason after ordering). It is written by the close procedure, so it appears immediately and survives the 48 h purge.

| Field | Type | Notes |
|---|---|---|
| userId | ObjectId → users | |
| groupRef | String | Opaque: the hex of the old group id. Meaningless after purge; used only for dedupe |
| closedAt | Date | |
| platform | `Platform` | |
| origin | `GroupOrigin` | |
| groupSize | Int 2–4 | |
| role | `MemberRole` | |
| myItem | `{ name: String, amountInr: Int }` | This member's own item only |
| feeSavedInr | Int | |

**Indexes:**
- `{userId: 1, closedAt: -1}`: `GET /v1/me/orders`
- `{userId: 1, groupRef: 1}` unique

**Size:** about 0.2 KB.
**Retention:** until account deletion.
**Human action:** the privacy policy needs a row for it, because legal text is not edited by Claude.

### 2.16 `appConfig` (new; single document `_id: "app"`)
| Field | Type | Notes |
|---|---|---|
| minSupportedVersion | `{ android: String, ios: String }` | Semver; drives "Update required" |
| latestVersion | `{ android: String, ios: String }` | |
| featureFlags | Map<String, Boolean> | |
| platforms | [{ id: `Platform`, label: String, androidPackage: String, enabled: Boolean }] | Text labels only (no logos). Used for "Open app". No thresholds or fees: those vary and are entered by the user (ADR 0026) |
| defaultFeeSavedInr | Int | Seeded from env `DEFAULT_FEE_SAVED_INR` (default 30); fallback when a member entered no fee (ADR 0026) |
| legal | `{ termsVersion, privacyVersion, termsUrl, privacyUrl, deleteAccountUrl }` | URLs on `https://nearbae-in.web.app` |
| webBaseUrl | String | `https://nearbae-in.web.app` |

| freeMailDomains | [String] | Public webmail domains that can never auto-verify a circle (`gmail.com`, `googlemail.com`, `yahoo.com`, `yahoo.co.in`, `ymail.com`, `rediffmail.com`, `outlook.com`, `hotmail.com`, `live.com`, `msn.com`, `icloud.com`, `me.com`, `proton.me`, `protonmail.com`, `aol.com`, `zoho.com`, `gmx.com`, `mail.com`, `yandex.com`). Seeded; admin-editable |

It is seeded on boot if missing and cached in memory for 60 s. It is served by `GET /v1/app/config` and `GET /v1/legal/current`. **Size:** about 2 KB.

### 2.17 `accountTombstones` (new; ADR 0025)
Stops a **suspended** user from deleting the account and signing up again.

| Field | Type | Notes |
|---|---|---|
| firebaseUid | String | The UID at the time of deletion |
| emailHash | String | SHA-256 hex of the lowercased, trimmed email (no plain email kept) |
| reason | `"suspended"` | Only suspended accounts get a tombstone; ordinary deletions do not |
| createdAt | Date | |
| expiresAt | Date | `createdAt + 365 d` (matches "Reports and blocks — up to 1 year") |

**Indexes:** `{firebaseUid: 1}`, `{emailHash: 1}`, `{expiresAt: 1}` **TTL** (`expireAfterSeconds: 0`).
**Use:** `POST /v1/auth/session` rejects a sign-in whose UID or email hash matches (`ACCOUNT_SUSPENDED`).
**Size:** about 0.15 KB; tiny volume.

### 2.18 `idempotencyKeys` (new; ADR 0025)
Stores replies for `Idempotency-Key` POSTs (requests, payments, reports).

| Field | Type | Notes |
|---|---|---|
| userId | ObjectId → users | Keys are **scoped per user and route**; the same key from another user is a different entry |
| route | String | e.g. `POST /v1/requests` |
| key | String ≤ 64 | Client-generated UUID |
| status | Int | Stored HTTP status |
| body | Object | Stored response body (no PII beyond what the same user already received) |
| createdAt | Date | |

**Indexes:** `{userId: 1, route: 1, key: 1}` unique; `{createdAt: 1}` **TTL 24 h** (`expireAfterSeconds: 86400`).
**Size:** about 0.5 KB; short-lived.

### 2.19 `inviteAttempts` *(v2 — switched off in v1 with circles, ADR 0031)*
Counts failed invite-code attempts per user per clock hour (shared by join and preview). Source: `apps/server/src/circles/verification/verification.schemas.ts`. No Mongoose timestamps (`versionKey: false`).

| Field | Type | Req | Notes |
|---|---|---|---|
| userId | String | yes | User ID string |
| window | Number | yes | Hour index: `floor(ms / 3_600_000)`. Lockout lasts for the rest of that hour |
| failures | Number | yes | Default `0`; incremented atomically (`$inc`) on each failed attempt; locked at 10 |
| expiresAt | Date | yes | End of the hour window (`(window + 1) * 3_600_000`) |

**Indexes:**
- `{userId: 1, window: 1}` unique
- `{expiresAt: 1}` **TTL** (`expireAfterSeconds: 0`)

### 2.20 `circleCreations` *(v2 — switched off in v1 with circles, ADR 0031)*
Records one row per circle-creation attempt to enforce the 3-per-24-h limit (failed creates still count). Source: `apps/server/src/circles/verification/verification.schemas.ts`. No Mongoose timestamps (`versionKey: false`).

| Field | Type | Req | Notes |
|---|---|---|---|
| userId | String | yes | User ID string |
| createdAt | Date | yes | Timestamp of the attempt |

**Indexes:**
- `{userId: 1, createdAt: -1}`
- `{createdAt: 1}` **TTL 24 h** (`expireAfterSeconds: 86400`)

## 3. Relationships

```mermaid
erDiagram
    users ||--o{ memberships : has
    circles ||--o{ memberships : has
    users ||--o| intents : "0..1 active"
    users ||--o{ requests : sends
    intents ||--o{ requests : "from / to"
    users |o--o| groups : "activeGroupId"
    groups ||--o{ messages : contains
    groups |o--o| intents : "find-more"
    circles ||--o{ runs : schedules
    runs |o--o| groups : "converted to"
    users ||--o{ orderHistory : owns
    users ||--o{ ratings : "gives / gets"
    users ||--o{ blocks : "blocks"
    users ||--o{ reports : "files / is target"
    users ||--o{ notifications : receives
    users ||--o{ devices : registers
```

## 4. Storage budget (512 MB free-cluster limit)

**Assumptions:**
- Pilot: 5k users, 200 circles, 20 % daily active, 150 groups/day (average 2.5 members), 25 messages per group, 600 requests/day, 3 inbox items per active user per day.
- 50k column: the same ratios × 10.
- Figures are uncompressed BSON plus about 40 % for indexes, so on-disk storage will be lower thanks to compression.

| Collection | Live volume driver | Pilot 5k users | 50k users |
|---|---|---|---|
| users | 1.2 KB × users | 6 MB | 60 MB |
| circles + memberships | 200 × 0.8 KB; 1.2 × users × 0.15 KB | 1 MB | 10 MB |
| intents | peak concurrent, ≤ 30 min | < 0.2 MB | 1 MB |
| requests | per day × ~1.1 days | 0.4 MB | 4 MB |
| groups | per day × ~3 days | 1.2 MB | 12 MB |
| messages | 3,750/day × 0.35 KB × ~3 days | 4 MB | 40 MB |
| runs | ≤ 48 h | 0.1 MB | 1 MB |
| ratings | 90-day TTL (ADR 0019 #15) | 7 MB | 70 MB |
| orderHistory | 375 rows/day × 0.2 KB, **grows forever** | 27 MB / year | 270 MB / year |
| notifications | 30-day TTL, collapsed chat | 36 MB | 360 MB |
| deviceTokens, blocks, reports, jobs, appConfig | small | 6 MB | 40 MB |
| **Data subtotal** | | **≈ 89 MB (year 1)** | **≈ 870 MB (year 1)** |
| **+ indexes (~40 %)** | | **≈ 125 MB, 24 % of 512 MB** | **≈ 1.2 GB: does not fit** |

**Conclusions:**
- **The pilot fits comfortably.**
- At about **15k users** (year 1) the free cluster reaches about 70 %.
- The biggest growth comes from `notifications` and `orderHistory`. The 50k mitigations, in order:
  1. Inbox TTL of 14 days.
  2. Cap `orderHistory` at 12 months (TTL on `closedAt`), which needs a privacy policy row.
  3. Move to a paid tier.
- Phase 1 adds an alert in `GET /health` (admin only) when `dbStats.storageSize` exceeds **300 MB**.

## 5. Purge matrix: TTL vs. job

| Data | Primary mechanism | Backup | When |
|---|---|---|---|
| Intent and its location | `$unset location` on the terminal transition (job `intent.expire` or API) | TTL `intents.expiresAt` + 10 min grace (backstop; the 15 s sweeper unsets the location at expiry) | location ≤ 30 min (+ sweeper lag); document ≤ 40 min |
| Requests | — | TTL `requests.purgeAt` (`expireAfterSeconds: 0`) | expired or resolved + 24 h (`REQUEST_PURGE_AFTER_MS`) |
| Group doc | `group.purge` job | TTL `groups.purgeAt` | close + 48 h |
| Messages | `group.purge` job | TTL `messages.purgeAt` | close + 48 h |
| Inbox rows derived from chat (`collapseKey = message:{groupId}`) | `group.purge` job | — (30-day inbox TTL as last resort) | close + 48 h |
| Active groups | Never auto-closed after ordering (ADR 0023): closed only when every member marks received; the 48 h purge clock starts at close | — | until everyone marks received, then 48 h |
| Blocks | — | TTL `blocks.expiresAt` | created + 1 year (paused while an open report links the pair) |
| Account tombstones (suspended only) | — | TTL `accountTombstones.expiresAt` | 1 year |
| Idempotency keys | — | TTL `idempotencyKeys.createdAt` (24 h) | 24 h |
| Invite attempts | — | TTL `inviteAttempts.expiresAt` (`expireAfterSeconds: 0`) | end of hour window |
| Circle creations | — | TTL `circleCreations.createdAt` (24 h) | 24 h |
| Runs | — | TTL `runs.purgeAt` | scheduled + 48 h |
| Notifications | — | TTL `notifications.createdAt` (30 d) | 30 days |
| Device tokens (`devices`) | FCM `UNREGISTERED` → delete; `POST /v1/me/devices/unregister` → delete | TTL `devices.lastSeenAt` (60 d, `DEVICE_TTL_SECONDS`) | |
| Jobs | — | TTL `jobs.completedAt` (7 d) | |
| Ratings | `account.purge` job | TTL `ratings.createdAt` (90 d, ADR 0019 #15) | |
| Account (user, memberships, blocks, ratings, orderHistory, own reports, tokens, inbox) | Immediate soft delete + `account.purge` job | — | ≤ 7 days |
| Report evidence | Admin resolution job step (proposed) | — | resolved + 30 days |

The `group.purge` job deletes in the order **messages → chat-derived inbox rows → requests for the group → group**, so an interrupted purge leaves no orphaned messages. The TTL indexes catch anything left over.

## 6. Open questions (for review)
1. ~~Ratings rows: 90-day TTL?~~ **Decided 2026-12-09: yes** (ADR 0019 #15); totals kept on `users.stats`.
2. **`orderHistory`: cap at 12 months?** It is needed only near 15k+ users. Today it is unbounded, as you decided.
3. **Report retention:** evidence removed 30 days after resolution, the report kept 1 year?
4. **Inbox chat collapsing.** One inbox row per group (`collapseKey`), rather than one per message. Spec §14 says "every notification is also stored in the inbox"; collapsing keeps that true per conversation.
