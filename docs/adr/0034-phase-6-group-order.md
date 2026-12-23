# ADR 0034 — Phase 6 group order: items, payments, close-and-delete, ratings, timers

- **Status:** Accepted (2026-12-18)
- **Overrides or extends:** ADR 0019 #7 (no timer for a hostless group), ADR 0020 (48 h purge, `orderHistory` fields),
  ADR 0023 (item-unavailable leave after ordering), ADR 0031 #5 (details), ADR 0033 (items inside the group);
  SPEC §6.3 (groups, ratings), §6.5 (jobs), §13 Groups
- **Context links:** `docs/state-machines.md` §3, §4, §7; `docs/data-model.md` §2.6, §2.7, §2.9, §2.15;
  `docs/realtime-events.md` §2.4, §3.5, §3.6; `docs/api/openapi.yaml` `/v1/groups/**`, `/v1/me/orders`

## Context
ADR 0031 #5 removed the 48 h read-only window and moved ratings to the order, and ADR 0033 moved item names into
the group. Phase 6 builds the group. The planner listed 11 open questions; the human answered them on 2026-12-18
(#2 and #4 changed from Claude's proposal, the rest accepted as proposed).

## Decision
1. **Delete at close, every close reason.** When a group closes (`completed`, `host_left`, `not_enough_members`,
   `admin_closed`), the server deletes the group, its messages, its requests and the chat inbox rows in the same
   procedure. There is no read-only window, no `readOnlyUntil`, no `purgeAt` and no `group.purge` job. After close,
   `GET /v1/groups/{id}` returns **404** for everyone. Only `completed` writes order history, stats and rating
   prompts; pre-order closes write nothing.
2. **Items are a list per member** (human answer). A member may add **any number** of items (server abuse cap:
   **50 per member**). Each item has a `name` (1–60 chars), a `quantity` (1–99, **default 1**) and an **optional**
   `amountInr` (0–20 000, the line total). Items are entered inside the group with
   `PUT /v1/groups/{id}/members/me/items` (replaces the whole list).
3. **Share = own items only.** `shareInr` defaults to the sum of the entered `amountInr` values; the joiner may
   override it (0–20 000). No fee is split: everyone pays only for their own items. A joiner can mark a payment
   (`sent` or cash) only when `shareInr ≥ 1` (`SHARE_REQUIRED`). The share-change reset of state-machines §4 is
   unchanged.
4. **Order placed** additionally needs every active joiner to have at least one item (`ITEMS_MISSING`). The host's
   own items are optional.
5. **Order history** (human answer) keeps per member: `closedAt`, `platform`, `groupSize`, `role`, `cartValueInr`
   (from the member's join snapshot), `shareInr`, `feeSavedInr`, and **`coMembers`: the first names of the other
   members active at close**. No item names. `myItem` is removed. Kept until the account is deleted.
   *Human action:* the privacy policy row for order history must mention co-members' first names.
6. **Ratings use a rating prompt.** On `completed`, each active member gets one `ratingPrompts` document
   (`orderRef`, targets = the other active members' `userId`, first name and avatar), which expires **24 h** after
   close (TTL). `GET /v1/me/rating-prompts` lists open prompts; `POST /v1/me/rating-prompts/{id}` submits thumbs + tags
   for any subset of targets; `DELETE /v1/me/rating-prompts/{id}` skips. Submit or skip deletes the prompt.
   Rating rows are keyed by `orderRef` instead of `groupId` (unique `orderRef, fromUserId, toUserId`; 90-day TTL
   kept). `POST /v1/groups/{id}/ratings` is removed.
7. **Host without a UPI ID** may host. Joiners then see cash only; a UPI `sent` returns `HOST_HAS_NO_UPI`.
8. **Payment reminder:** `POST /v1/groups/{id}/members/{userId}/payment/remind` (host only, target payment
   `pending` or `cash_proposed`) sends a push to that joiner, at most once per 5 min per target
   (`REMIND_TOO_SOON`, 429). No state change, no `version` bump.
9. **Find more:** any active member whose own intent has ended may re-post it for the group with
   `POST /v1/groups/{id}/find-more` (body: location + optional landmark; cart and gap come from the member's join
   snapshot). Allowed while `host_needed` or `open`, fewer than 4 active members, and the caller has no live intent.
   The intent carries `groupId`, so the group shows as one Nearby entry as in ADR 0033 #4. `findMoreIntentId` is
   removed; on `ordered` and on close, every intent with this `groupId` ends.
10. **Hostless timer:** every group in `host_needed` (including a new group) has `hostNeededSince` set. At
    **+5 min** a push "Pick a host" goes to active members; at **+10 min** without a host the group closes
    `host_left`. Overrides ADR 0019 #7's "no timer at creation".
11. **Item unavailable** only before ordering, host only, group `open`. The joiner resolves it by editing their
    items (clears the flag) or leaving. After `ordered`, nobody can leave (`LEAVE_NOT_ALLOWED`); this replaces the
    ADR 0023 exception.
12. **Chat:** text only, 1–1000 characters, max **20 messages per minute** per user (`RATE_LIMITED`, 429),
    idempotent on `clientMessageId`. Quick replies ("On my way", "I'm at the gate") are ordinary text messages
    written in the sender's language. A message push is sent only to members with no live socket, collapsed per
    group.
13. **Timers instead of a jobs collection:** host-dropout (+5 min nudge, +10 min close) and delivery reminders
    (+30/+60/+90 min, max 3) run as in-process timers with a state-derived sweeper every 30 s
    (`hostNeededSince`, `orderPlacedAt`, `remindersSent`), the same pattern as ADR 0032 for requests. Render sleep is
    safe because the sweeper recomputes from stored state. The `jobs` collection stays unused in v1.
14. **Group socket rooms:** a socket joins `group:{id}` at connect (from `users.activeGroupId`) and whenever its
    user joins a group; it leaves on leave or close. Only active members are joined. This closes the ADR 0033
    "other members see the join later" gap.

## Consequences
- Contract change before code: openapi (items, find-more body, rating prompts, remind, error codes, removed
  `readOnlyUntil`/ratings route), realtime events (rooms, close event carries `ratingPromptId`), state machines and
  data model; the client is regenerated.
- Less data is kept (delete at close), which is stricter than the privacy policy's "48 hours after close".
- A group whose member never marks received still stays open (ADR 0023 unchanged).

## Alternatives considered
- One item per member (Claude's proposal): the human wanted a list with quantity.
- No co-member names in history (Claude's proposal, privacy): the human wants them; first names only.
- A Mongo `jobs` collection with a poller: more moving parts than a sweeper for three timers.

## Implementation notes (2026-12-22)
- **One screen:** `GroupPage` at `/groups/:groupId` is a single scroll: header (platform badge and the
  Host → Paid → Ordered → Received stepper), order split card with payment badges, host payment confirmation
  cards, the host's "Add to your {platform} cart" list, my items card (item editor sheet: name, quantity default 1,
  optional price, optional share override), meeting point sheet (host), and chat. A bottom primary action changes
  with the state; the overflow menu holds find more, leave (before ordering) and close (`host_needed`). The old
  group placeholder page is removed. `RatingPage` is at `/ratings/:promptId`, `OrderHistoryPage` at `/orders`.
- **Open the delivery app:** `DeliveryAppLauncher` opens the installed app by Android package and falls back to the
  platform's web link. `AndroidManifest.xml` `<queries>` now list the `upi` scheme, browsable `https`, and the six
  delivery app packages. The `upi` scheme was missing before, so UPI apps could not be resolved on Android 11+.
- **Close endpoint** returns **204** (no body); clients refetch or wait for the realtime event.
- **Chat realtime:** the chat stream is filtered by `groupId`, so events for another group are ignored. Messages
  sent while offline wait in an outbox and go out after reconnect; quick replies show after ordering.

## Implementation notes (2026-12-23, review fixes)
- **Payments follow the host.** When the host leaves (`open` → `host_needed`) or a new member becomes host,
  every joiner payment that is `sent`, `cash_proposed`, `confirmed` or `cash_agreed` goes back to `pending`,
  because that money or promise was with the departed host. A `refund_reminder` system message names the
  departed host when anyone had paid; the refund happens outside the app. (Extends state-machines, which only
  reset `sent`. Flagged for the human in the Phase 6 report.)
- **Share changes reset every settled or in-flight payment** (`sent`, `cash_proposed`, `confirmed`,
  `cash_agreed` → `pending`) with a `share_changed` system message.
- **Host leaving with exactly 1 joiner** closes the group `not_enough_members` (one person cannot pool); with
  2 or more joiners the group goes to `host_needed`. The state-machines note that said "≥ 1 joiner" is corrected.
  (Flagged for the human in the Phase 6 report.)
- **System messages** use the fixed key list in realtime-events §3.6 and are posted only after the state change
  commits.
- **Recovery:** the group sweeper also closes `ordered` groups where every active member has marked received (a
  completed close that failed), and catches up delivery reminders after the server sleeps with at most one push.

## Implementation notes (2026-12-23, final review)
- **Rejoining:** someone who left can join the same group again and then has two `members[]` entries. Every rule,
  push and close step works on the active entry only.
- **Find more in a hosted group:** when the host's own search has ended, a request sent through another member's
  find-more search still goes to the host, who decides (#9).
- **Way back to the group:** while `activeGroupId` is set, Home shows "Open your group" instead of "Start
  searching"; the "already in a group" states offer the same button.
- **UPI follow-up:** "Not yet" opens the manual fallback (UPI ID and amount). "I've already paid" stays available
  until the payment is marked, so a failed save never forces a second payment. A payment is not marked when the
  host or the share changed since the question was asked.
- **Chat after reconnect:** messages given up on while offline get fresh attempts once the server is reachable.

## Decisions after the Phase 6 report (2026-12-23)
The human answered the five open questions: 1 and 2 directly, 3 to 5 delegated to Claude. These replace the
matching notes above.
1. **Refund reminders for the host.** When a joiner whose UPI payment is `sent` or `confirmed` leaves, the host gets
   a `refund_due` push with the name and amount, also when that leave closes the group. While the group lives, a
   `refund_due` chat message is posted. Marking a paid joiner's item unavailable posts `refund_item_unavailable`.
   Agreed cash is excluded everywhere, because it changes hands only at the handover.
2. **Anyone can set the meeting point:** every active member, in every live status (`host_needed` included).
3. **Payments still reset when the host changes,** because the old host has the money, but both sides are now told:
   joiners by the `refund_reminder` message, the departed host by a `refund_due` push naming everyone to refund.
4. **A host leaving with 1 joiner no longer closes the group.** It goes to `host_needed` like any other, so the
   joiner can take over or find more people within 10 minutes. The last joiner leaving still closes it.
5. **`share_changed` is posted for every change to a share that was already set,** paid or not, because it changes the
   split others see. The first entry stays silent.

Known limit: the app does not store amounts already paid. If a payment was reset by a share change and that joiner
then leaves, no refund push is sent; the earlier `share_changed` message is the only trace.
