# Nearbae — State machines

Status: **Phase 0 draft, awaiting review**. Source: `docs/SPEC.md` §13 plus decisions recorded on 2026-12-08 (see ADRs).
Enum values below are **canonical** (snake_case) and are used unchanged in `docs/data-model.md`, `docs/api/openapi.yaml` and `docs/realtime-events.md`.

Conventions in the tables:
- **Actor**: `user` (the owner), `sender` / `receiver`, `host`, `joiner`, `member`, `admin`, `system` (job or server rule).
- **Side effects**: `job+` schedules a job, `job−` cancels one, `ws` emits a Socket.IO event (room in brackets), `fcm` sends a push (always mirrored into the inbox as `notification.created`, §14).
- All transitions are **server-side** atomic updates (`findOneAndUpdate` with the guard in the filter). A guard that fails returns the error code shown.
- Time values: request **60 s**, intent **30 min**, host dropout **10 min**, no timer-based close after the order is placed (ADR 0023), delivery reminders **×3 every 30 min starting 30 min after order placed**, run reminder **T−10 min**, group purge **48 h after close**, account purge **7 days after deletion**.

---

## 1. Intent

One active intent per user (partial unique index). The location is removed as soon as the intent leaves `active`.

```mermaid
stateDiagram-v2
    [*] --> active : user posts intent
    active --> active : edit or renew (+30 min)
    active --> matched : group reaches 4 members (or run converted)
    active --> cancelled : user stops searching
    active --> expired : 30 min elapsed (intent.expire job)
    active --> cancelled : account deleted or suspended
    matched --> [*] : TTL deletes doc
    cancelled --> [*] : TTL deletes doc
    expired --> [*] : TTL deletes doc
```

| From → To | Trigger / actor | Guard (error code) | Side effects |
|---|---|---|---|
| — → `active` | `POST /v1/intents` · user | no other `active` intent (`INTENT_ALREADY_ACTIVE`); user `activeGroupId == null` unless `groupId` given by host (`ALREADY_IN_GROUP`); location permission given; `radiusM` ∈ {50, 100, 200, 500} (ADR 0031) | `expiresAt = now + 30 min`; job+ `intent.expiry-notice` (expiresAt − 5 min), job+ `intent.expire` (expiresAt); ws `nearby.changed {op: added}` to every matching viewer's `user:` room; fcm "someone nearby is ordering" to same-platform viewers with a live intent, not in a group, in range, and no live socket (category `nearby_orders`, max 1 per viewer per 15 min, max 50 receivers; ADR 0033 #7) |
| `active` → `active` (edit) | `PATCH /v1/intents/:id` · user | status `active` | ws `nearby.changed {op: updated}`; pending **outgoing** requests keep their snapshot |
| `active` → `active` (renew) | `POST /v1/intents/:id/renew` · user | status `active` (`INTENT_NOT_ACTIVE`) | `expiresAt = now + 30 min`, `renewCount++`; job− old expiry jobs, job+ new ones |
| `active` → `matched` | group reaches 4 active members (§2) or run converted (§5) · system | status `active` (while a group has < 4 members, member intents stay `active` with `groupId` set; ADR 0033 #4) | `$unset location`, `expiresAt = now` (TTL removes in ≤ ~60 s); ws `nearby.changed {op: removed}` |
| `active` → `cancelled` | `DELETE /v1/intents/:id` · user; or account deletion / suspension · system | status `active` | `$unset location`, `expiresAt = now`; job− expiry jobs; pending requests **from or to** this intent → `cancelled (intent_ended)`; ws `nearby.changed {op: removed}` |
| `active` → `expired` | `intent.expire` job · system | status `active` and `expiresAt <= now` (idempotent) | as `cancelled`, plus fcm/inbox "Your search expired — renew?" (no push if app in foreground; ws `intent.updated` on `user:`) |

**Find-more intent** (`POST /v1/groups/:id/find-more`): a normal intent owned by the **host**, with `groupId` set (Phase 6). Same machine. It goes to `cancelled` automatically when the group reaches 4 active members or leaves `open`.

**Visibility rule** (applied in `GET /v1/nearby` and in the `nearby.changed` fan-out, not stored): viewer and author both `active`; same `platform` (ADR 0033 #2); `distance <= viewer.radiusM` **and** `distance <= author.radiusM`; no block in either direction; author not in a group with the viewer; author not hidden for this viewer's current intent (a request from the viewer's current intent to the author ended `declined` or `expired`); author not `moderation.hiddenFromNearby`. ADR 0031 removed the circle-only, women-only, `womenOnlyRadar` and `verifiedOnly` clauses (no circles or women-only in v1). The app auto-widens the viewer's `radiusM` 50 → 100 → 200 → 500 m after 20 s with nobody visible.

---

## 2. Request

```mermaid
stateDiagram-v2
    [*] --> pending : sender sends (expires in 60 s)
    pending --> accepted : receiver accepts
    pending --> declined : receiver declines
    pending --> expired : 60 s elapsed
    pending --> cancelled : sender withdraws, or system cancel
    accepted --> [*]
    declined --> [*]
    expired --> [*]
    cancelled --> [*]
```

`cancelReason` (only when `cancelled`): `sender_cancelled` · `intent_ended` · `group_joined` · `group_full` · `blocked` · `account_closed`.

| From → To | Trigger / actor | Guard (error code) | Side effects |
|---|---|---|---|
| — → `pending` | `POST /v1/requests` · sender | sender has `active` intent (`INTENT_REQUIRED`) and is not moderation-hidden (`TARGET_NOT_AVAILABLE`); target intent `active` and visible to sender by the §1 visibility rule (`TARGET_NOT_AVAILABLE`); sender pending outgoing < **3** (`REQUEST_LIMIT_REACHED`); sender requests in last hour < **20** (`REQUEST_RATE_LIMITED`); no other `pending` request between the same pair in either direction (`REQUEST_ALREADY_PENDING`); if target is not in a group: sender `activeGroupId == null` or hosts an `open` group with < 4 active members (`ALREADY_IN_GROUP`); if target is in a group: sender `activeGroupId == null` (`ALREADY_IN_GROUP`), target group recruiting (`open` or `host_needed`) with < 4 active members (`GROUP_FULL`), and target group **has a host** (requests route to `toUserId = hostId`; hostless groups join immediately via `— → accepted` below). Request snapshots `platform`, `fromCartValueInr` and `fromGapInr` (ADR 0033 #5–#6) | `expiresAt = now + 60 s`; job+ `request.expire` (expiresAt); ws `request.incoming` [user:receiver]; fcm high priority (category `requests`) |
| — → `accepted` (immediate join) | `POST /v1/requests` · sender (target in a hostless group) | same eligibility, visibility and hourly rate checks as `— → pending` (does not consume a pending outgoing slot); sender `activeGroupId == null` (`ALREADY_IN_GROUP`); target group status ∈ {`open`, `host_needed`}, `hostId == null`, and active members < 4 (`GROUP_FULL`) (ADR 0033 #5) | stored immediately as `accepted` with `joinedImmediately = true` (no `request.expire` job); adds sender to the group; member intents stay `active` with `groupId` while active members < 4, and all member intents → `matched` when the group reaches 4 (pending requests to/from members → `cancelled (group_full)`); sender's other `pending` requests → `cancelled (group_joined)`; ws `request.updated {status: accepted, groupId}` [user:sender, user:target]; fcm "Match found!" |
| `pending` → `accepted` | `POST /v1/requests/:id/accept` · receiver | status `pending` **and** `now < expiresAt` (`REQUEST_EXPIRED`); the receiver's own intent still `active` (`INTENT_REQUIRED`); the sender's intent still `active`, the sender not suspended or moderation-hidden, and no block either way (all `TARGET_NOT_AVAILABLE`, re-checked inside the transaction); joining user(s) `activeGroupId == null`, set atomically (`ALREADY_IN_GROUP`); if extending a group: receiver is host, group status ∈ {`open`, `host_needed`}, and active members < 4 (`GROUP_FULL`) | job− `request.expire`; **creates a `host_needed` group** (`hostId = null`, §3) or adds the joiner to the host's group; member intents stay `active` with `groupId` while active members < 4, and all member intents → `matched` when the group reaches 4 (pending requests to/from members → `cancelled (group_full)`); every other `pending` request **from or to** a user who just joined → `cancelled (group_joined)`; ws `request.updated {status: accepted, groupId}` [user:sender, user:receiver]; fcm "Match found!" to sender |
| `pending` → `declined` | `POST /v1/requests/:id/decline` · receiver | status `pending` | job−; ws `request.updated {status: declined}` [user:sender]; fcm "{name} couldn't take it…" (no reason ever shown); receiver is now hidden from sender's nearby for this intent |
| `pending` → `expired` | `request.expire` job · system | status `pending` and `expiresAt <= now` (idempotent) | ws `request.updated {status: expired}` [both]; fcm to sender; receiver hidden from sender for this intent |
| `pending` → `cancelled` | `POST /v1/requests/:id/cancel` · sender; or system | status `pending` | job−; ws `request.updated {status: cancelled, cancelReason}` [both]; no fcm for `sender_cancelled` (the incoming screen closes via ws, or on next open) |

Requests are deleted by TTL at `purgeAt = (respondedAt or expiresAt) + 24 h`.

**No host on group creation** (ADR 0033 #3, overriding ADR 0019 #7 / ADR 0032): every new `origin = match` group starts with `hostId = null` in `host_needed` (without the 10-minute dropout timer; someone taps "Become host" in Phase 6). Any member can take over as host while the group is `open` or `host_needed` and **no joiner has paid yet** (`POST /v1/groups/:id/host`); after any joiner's payment is `sent`, `confirmed` or `cash_agreed` the host is locked (`HOST_CHANGE_LOCKED`), because that money went to the current host's pinned UPI ID.

---

## 3. Group

Created on accept (`origin = match`) or at run start (`origin = run`). One active group per user (`users.activeGroupId`, set and cleared atomically). Max **4** active members.

```mermaid
stateDiagram-v2
    [*] --> open : run converted
    [*] --> host_needed : request accepted (no host at creation)
    open --> host_needed : host leaves before order placed
    host_needed --> open : a member becomes host
    host_needed --> closed : 10 min without a host, or a member taps Close (host_left)
    open --> closed : last joiner leaves (not_enough_members)
    open --> ordered : host marks order placed (all joiners settled)
    ordered --> closed : every active member received (completed)
    closed --> [*] : group.purge at closedAt + 48 h
```

`closeReason`: `completed` · `host_left` · `not_enough_members` · `admin_closed`.

**Close rule (ADR 0023, human decision 2026-12-08):** once `ordered`, a group closes **only** when every active member has marked received. There is no timer-based or host-initiated close after ordering; delivery reminders (max 3, 30 min apart) are the only nudge. Pre-order closes (`host_left`, `not_enough_members`) are unchanged: they are structural, there is nothing to receive.

| From → To | Trigger / actor | Guard (error code) | Side effects |
|---|---|---|---|
| — → `open` / `host_needed` | §2 accept · system; §5 run start · system | — | `version = 1`; every member `activeGroupId = groupId`; `hostUpiId` pinned from the host's profile (if a host is set); system message "group_created"; ws `group.updated` [group:]; members' sockets are joined to `group:{id}` |
| `open` → `open` (member events) | become host, set meeting point, edit item/share, payment events (§4), mark item unavailable, find-more, a joiner leaves while ≥ 2 active remain | status `open` (`GROUP_NOT_OPEN`); role checks: host-only actions `NOT_HOST`; become host only if no joiner has a `sent/confirmed/cash_agreed` payment yet (`HOST_CHANGE_LOCKED`) | `version++`; system message; ws `group.updated`; fcm only for: payment sent/confirmed, item unavailable, member left |
| `open` → `host_needed` | `POST /v1/groups/:id/leave` · host (any number of remaining joiners ≥ 1) | status `open` (joiners who already paid this host are reminded in a system message that the host must refund outside the app) | host member `state = left`, `activeGroupId = null` for them; `hostId = null`; `hostNeededSince = now`; job+ `group.host-dropout` (+10 min); `version++`; ws + fcm "Host left — become host or close" |
| `host_needed` → `open` | `POST /v1/groups/:id/host` · member | status `host_needed` | job− `group.host-dropout`; `hostId = member`; `hostUpiId` re-pinned from the new host's profile; that member's payment → `not_applicable`, others reset to `pending` if they were `sent` (paying a different host); `version++`; ws + fcm |
| `host_needed` → `closed (host_left)` | `group.host-dropout` job · system, **or** `POST /v1/groups/:id/close` · any active member (the "Host dropped out → Close" choice) | status `host_needed` (`GROUP_NOT_HOST_NEEDED` for the endpoint); job: `hostNeededSince + 10 min <= now` (idempotent) | → close procedure (below), no fees credited. Unchanged (pre-order, nothing to receive) |
| `open` → `closed (not_enough_members)` | the **last joiner** leaves, leaving the host alone | active members < 2 | → close procedure, no fees credited. Unchanged (pre-order, nothing to receive). (If the **host** leaves, the group goes to `host_needed` instead; see above.) |
| `open` → `ordered` | `POST /v1/groups/:id/order-placed` · host | status `open`; active members ≥ 2; every active joiner's payment ∈ {`confirmed`, `cash_agreed`} (`PAYMENTS_NOT_SETTLED`); no active joiner with `itemUnavailable` still unresolved (`ITEM_UNAVAILABLE_UNRESOLVED`) | `orderPlacedAt = now`; job+ `group.delivery-reminder` ×3 at +30, +60, +90 min; find-more intent → `cancelled`; `version++`; ws + fcm "{host} placed the order" |
| `ordered` → `ordered` (received) | `POST /v1/groups/:id/received` · member | member active, `receivedAt == null` | `receivedAt = now`; `version++`; if all active members received → `closed (completed)` |
| `ordered` → `closed (completed)` | last `received` · system | all active members have `receivedAt` | job− remaining reminders; → close procedure **with** fees credited |
| `closed` → (deleted) | `group.purge` job at `purgeAt`; TTL backup on `groups.purgeAt` | `status = closed` | delete messages, the chat-derived inbox rows (`notifications` with `collapseKey = message:{groupId}`), remaining requests for the group, then the group doc; ratings are no longer accepted for this group |

**Leaving after `ordered`**: allowed only for a joiner whose item is marked unavailable (`LEAVE_NOT_ALLOWED` otherwise). The host is reminded in a system message to refund outside the app.

**Close procedure** (one transaction where possible, idempotent):
1. `status = closed`, `closedAt = now`, `purgeAt = closedAt + 48 h`, `version++`; job− any pending `group.host-dropout` and reminders; job+ `group.purge`.
2. Messages: `updateMany {groupId} {$set: {purgeAt}}`.
3. Every member: `activeGroupId = null`.
4. If the order was placed (`completed`, the only close reason after `ordered`): for every **active** member, including the host, increment `stats.ordersPooled` and `stats.feesSavedInr += member.feeSavedInr` (snapshot at join from `DEFAULT_FEE_SAVED_INR`; ADR 0033), and insert one `orderHistory` row.
5. ws `group.updated` (read-only); fcm/inbox "Rate your order" when the order was placed.
6. From this point only **active members at close** can read the snapshot and messages (read-only) until purge; members who `left` get **404** (ADR 0025).

**Delivery reminders** (`group.delivery-reminder`, payload `{groupId, n}`, n = 1..3): guard `status = ordered`. Push "Has your order arrived?" only to active members with `receivedAt == null`. Stop when the group closes.

### Group `version` rule
- `version` is an integer that starts at **1** when the group is created.
- **Every** change to a field that the group snapshot (`GET /v1/groups/:id`) exposes increments it by exactly 1, in the **same atomic update** (`$inc: {version: 1}` together with the guarded `$set`). That covers status, host, members, items, payments, meeting point and received flags.
- Messages do **not** change `version`; they are ordered by `_id`.
- Every `group.updated` event carries the new `version`. The client applies an event only if `event.version == local.version + 1`.
- If `event.version <= local.version`, the client ignores the event.
- If `event.version > local.version + 1`, the client refetches the snapshot.
- After any reconnect, the client always refetches.

---

## 4. Member payment (per joiner)

The host's own entry is always `not_applicable`. The amount is the member's `shareInr`.

```mermaid
stateDiagram-v2
    [*] --> pending : joiner added
    pending --> sent : joiner taps I paid (UPI)
    pending --> cash_proposed : joiner chooses cash
    sent --> confirmed : host confirms received
    sent --> pending : host marks not received
    cash_proposed --> cash_agreed : host agrees to cash
    cash_proposed --> pending : host rejects cash
    sent --> cash_proposed : joiner switches to cash
    cash_proposed --> sent : joiner switches to UPI and pays
    confirmed --> pending : share changed after confirm
    cash_agreed --> pending : share changed after agree
```

| From → To | Endpoint · actor | Guard | Side effects |
|---|---|---|---|
| `pending` → `sent` | `POST …/members/me/payment {method: upi, status: sent}` · joiner | group `open`; host has a UPI ID (`HOST_HAS_NO_UPI`) | `sentAt`; `version++`; fcm to host "{name} paid {amount}" (category `order_updates`) |
| `pending`/`sent` → `cash_proposed` | `POST …/members/me/payment {method: cash}` · joiner | group `open` | `version++`; ws |
| `sent` → `confirmed` | `POST …/members/:userId/payment/confirm` · host | group `open` | `confirmedAt`; `version++`; fcm to joiner |
| `cash_proposed` → `cash_agreed` | same endpoint · host | group `open` | `confirmedAt`; `version++`; fcm to joiner |
| `sent` → `pending` | `POST …/members/:userId/payment/reject` · host ("not received") | group `open` | `version++`; fcm to joiner "Payment not received yet" |
| `cash_proposed` → `pending` | same reject endpoint · host | group `open` | `version++` |
| `confirmed`/`cash_agreed` → `pending` | `PATCH …/members/me/item` changes `shareInr` · joiner | group `open` | `version++`; system message "share changed, please settle again" (difference settled outside the app) |

The server **never** marks a payment confirmed on the joiner's word. Only the host's confirm does (§13 UPI rule).

---

## 5. Order run

```mermaid
stateDiagram-v2
    [*] --> scheduled : member creates run (creator is host)
    scheduled --> scheduled : join, leave, T-10 reminder
    scheduled --> cancelled : host cancels
    scheduled --> cancelled : at scheduledAt fewer than 2 eligible people
    scheduled --> converted : at scheduledAt 2 or more eligible people
    converted --> [*]
    cancelled --> [*]
```

`cancelReason`: `host_cancelled` · `not_enough_people` · `host_unavailable`.

| From → To | Trigger / actor | Guard (error code) | Side effects |
|---|---|---|---|
| — → `scheduled` | `POST /v1/runs` · member | verified member of `circleId` (`NOT_CIRCLE_MEMBER`); `scheduledAt` in the future and ≤ 7 days ahead (`RUN_TIME_INVALID`) | host is participant #1; job+ `run.reminder` (scheduledAt − 10 min, skipped if already past), job+ `run.start` (scheduledAt); ws `run.updated` to circle members online (via each `user:` room) |
| `scheduled` → `scheduled` (join) | `POST /v1/runs/:id/join` · member | status `scheduled`; circle member; participants < 4 (`RUN_FULL`); not already joined; **no block in either direction with any current participant** (`BLOCKED`, generic message that does not say who) | ws `run.updated` [user: of participants] |
| `scheduled` → `scheduled` (leave) | `POST /v1/runs/:id/leave` · participant (not host: `HOST_MUST_CANCEL`) | status `scheduled` | ws `run.updated` |
| reminder | `run.reminder` job · system | status `scheduled` | fcm + inbox "{circle} order run starts in 10 minutes" to every participant (category `order_runs`); `reminderSentAt` |
| `scheduled` → `cancelled` | `DELETE /v1/runs/:id` · host | status `scheduled` | job− both jobs; fcm to participants |
| `scheduled` → `converted` / `cancelled` | `run.start` job · system | status `scheduled` (idempotent) | **Eligible** = participants with `activeGroupId == null` and account `active`. If the host is not eligible → `cancelled (host_unavailable)`. **Block filter:** for every blocked pair among eligible participants (a block may have been created after joining), the participant who **joined later** is dropped and notified "You were removed from this run" (no reason given); the host is never dropped. If eligible count < 2 → `cancelled (not_enough_people)`; notify. Otherwise create the group (`origin = run`, host = run host, members = eligible participants, each joiner payment `pending`), set `groupId`; ineligible participants get "you were already in another group". Each eligible user's `active` intent → `matched`. |

Runs are deleted by TTL at `purgeAt = scheduledAt + 48 h`.

---

## 6. Account

```mermaid
stateDiagram-v2
    [*] --> active : first POST /v1/auth/session
    active --> suspended : admin suspends
    suspended --> active : admin reinstates
    active --> deleted : user deletes account (or under-18 found)
    suspended --> deleted : user or admin deletes
    deleted --> [*] : account.purge after 7 days
```

| From → To | Trigger / actor | Side effects |
|---|---|---|
| — → `active` | `POST /v1/auth/session` with a valid, **non-revoked** Firebase ID token (`checkRevoked = true`) | rejected with `ACCOUNT_SUSPENDED` if the UID or email hash matches an `accountTombstones` row, and never recreates a profile for a UID whose user is `deleted` or `suspended`; otherwise create `users` doc; `needsOnboarding` flags until legal acceptance, profile and circle are complete (the guard on other endpoints returns `ONBOARDING_INCOMPLETE`, `LEGAL_ACCEPTANCE_REQUIRED`) |
| `active` → `suspended` | `POST /v1/admin/users/:id/suspend` · admin (custom claim) | revoke Firebase refresh tokens; active intent → `cancelled`; pending requests → `cancelled (account_closed)`; leave any `open` group (as §3 leave); auth guard rejects further calls with `ACCOUNT_SUSPENDED`; socket disconnected |
| `suspended` → `active` | `POST /v1/admin/users/:id/reinstate` · admin | `moderation.hiddenFromNearby` re-evaluated (< 3 qualifying open reports → cleared) |
| `active`/`suspended` → `deleted` | `DELETE /v1/me` · user; or the web delete-account flow | **Immediately**: `deletedAt`; `$unset email, firebaseUid, upiId`; delete the Firebase Auth user; delete device tokens and inbox notifications; intent → `cancelled`; requests → `cancelled (account_closed)`; leave the open group (if `ordered`, the member stays in the snapshot as "Deleted user"); cancel hosted runs and leave joined runs; hidden everywhere; job+ `account.purge` (+7 days) |
| suspended user deletes | (as above) | additionally insert an `accountTombstones` row `{firebaseUid, emailHash, reason: suspended, expiresAt: +1 y}` **before** the email is `$unset` |
| `deleted` → purged | `account.purge` job | delete the user doc, memberships (decrement `memberCount`), blocks (both directions), ratings (from and to; user totals are not recalculated for others), orderHistory, the reports they filed; reports **about** them with `status = open` keep only `targetUserId` until resolved (privacy policy: "except … an active safety report") |

---

## 7. Job catalogue (timers referenced above)

| Job type | runAt | Idempotency guard | dedupeKey |
|---|---|---|---|
| `request.expire` | request.expiresAt | request `pending` | in-process timer per request plus a 5 s sweeper backstop (idempotent `pending → expired` update); no jobs collection (ADR 0032) |
| `intent.expiry-notice` | intent.expiresAt − 5 min | intent `active` and expiresAt unchanged | `intent.expiry-notice:{intentId}:{expiresAt}` |
| `intent.expire` | intent.expiresAt | intent `active` and `expiresAt <= now` | `intent.expire:{intentId}:{expiresAt}` |
| `group.host-dropout` | hostNeededSince + 10 min | group `host_needed` | `group.host-dropout:{groupId}:{hostNeededSince}` |
| `group.delivery-reminder` | orderPlacedAt + 30·n min, n = 1..3 | group `ordered` | `group.delivery-reminder:{groupId}:{n}` |
| `group.purge` | closedAt + 48 h | group `closed` | `group.purge:{groupId}` |
| `run.reminder` | scheduledAt − 10 min | run `scheduled` | `run.reminder:{runId}` |
| `run.start` | scheduledAt | run `scheduled` | `run.start:{runId}` |
| `account.purge` | deletedAt + 7 days | user `deleted` | `account.purge:{userId}` |

Scheduler behaviour (detail in `architecture.md`):
- It polls `jobs` every ≤ 5 s. It claims a job with `findOneAndUpdate {status: pending, runAt <= now}` → `running`, `lockedUntil = now + 60 s`.
- A failed job is retried with backoff, up to `maxAttempts = 5`.
- On boot, jobs that were `running` but whose `lockedUntil` has passed are returned to `pending`.
- Render may sleep, so on wake the scheduler runs every overdue job in `runAt` order. That is safe because every handler re-checks its guard.

## 8. Moderation (auto-hide and unhide)
- On `POST /v1/reports`: the report **qualifies** only if the reporter shared a group or a request (any status) with the target in the last 30 days (ADR 0025). A qualifying open report increments the target's `moderation.openReportCount`; at **≥ 3** the target gets `hiddenFromNearby = true` (their intents vanish from nearby, ws `nearby.changed {op: removed}`).
- On `PATCH /v1/admin/reports/:id` to `actioned` or `dismissed`: decrement `openReportCount` if the report qualified; if the count drops below 3 **and** the user is not `suspended`, set `hiddenFromNearby = false`.
- An open report linking a blocked pair pauses that block's 1-year expiry (data-model §2.10).

## 9. Open questions (for review)
1. **Intent expiry notice timing.** §6.5 lists `intent.expiry-notice` without a time. Proposed: **5 min before expiry**.
(Resolved 2026-12-08 / 2026-12-17: an ordered group closes only when everyone has marked received, with no stale or host-close timers (ADR 0023); every new match group starts in `host_needed` with no host (ADR 0033 #3); the last joiner leaving closes the group as `not_enough_members`, while the host leaving moves it to `host_needed`.)
