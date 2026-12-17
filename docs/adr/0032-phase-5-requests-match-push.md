# ADR 0032 — Phase 5: requests, match and push decisions

- **Status:** Accepted (2026-12-16)
- **Context links:** SPEC §7, §13 (Requests, Groups), §14; ADR 0025, 0031; `docs/state-machines.md` §2, §7;
  `docs/realtime-events.md` §3.3, §3.4, §6

## Context

Phase 5 builds send / accept / decline / cancel, the 60 s countdown, the limit of 3, the expiry job, the match
screen and the FCM fallback. ADR 0031 reduced v1 to one loop (post → scan → match → group → pay → received →
delete). Several request details were open; the human answered them on 2026-12-16.

## Decision

1. **Request content:** a request carries only the sender's **platform and amount** (snapshotted from their live
   intent) plus both intent modes. No item name and no free text: items are shared with the host inside the group
   (Phase 6).
2. **Host:** the side whose intent is `ordering` is the default host (changeable in Phase 6). Two `need_item` intents
   may match; their group starts `host_needed` and one member takes the host role. Incoming copy for that case:
   `notif_request_incoming_together_body` "{name} wants to order together on {platform}".
3. **Groups grow to 4:** after a match the host's `ordering` intent stays live ("ordering, 2/4") and later accepted
   requests join the same group until it has 4 active members; then the host intent becomes `matched` and pending
   requests to it are cancelled with `group_full`. The joiner's intent always ends as `matched`.
4. **Already in a group:** a user with `activeGroupId` cannot send, accept or post an intent (`ALREADY_IN_GROUP`),
   except the host of an open group with room accepting joiners.
5. **Blocks are never revealed:** a request to a blocked user (either direction) returns `TARGET_NOT_AVAILABLE`;
   the `BLOCKED` code is removed from `POST /v1/requests`.
6. **Expiry timer:** an in-process timer per pending request plus a 5 s sweeper backstop; the `pending → expired`
   update is a conditional, idempotent write. No jobs collection in v1 (single Render instance).
7. **Hidden for this search:** after a decline or expiry the receiver is hidden from the **sender's** current intent
   only (the decliner does not hide the sender). A new intent starts a new search.
8. **Testing before Phase 6:** a dev-only `POST /v1/dev/groups/{groupId}/close` (same guard as `/v1/dev/seed`) lets
   matched users post again. No build goes to testers between Phase 5 and Phase 6.
9. **Pushes in Phase 5:** request incoming / accepted / declined / expired, "someone nearby is ordering" (max 1 per
   15 min per receiver) and intent ending-soon / expired (moved here by ADR 0031 #10). All six Android channels are
   created at startup. No inbox rows yet, so `notificationId` is absent until Phase 8.
10. **Notification permission:** asked right after onboarding completes, and once on the next launch for users who
    already finished onboarding before Phase 5.
11. **Device tokens:** `POST /v1/me/devices/unregister` with the token in the body replaces
    `DELETE /v1/me/devices/{token}`, so tokens never appear in URLs or request logs.
12. **Match screen:** "Match found!", the other person's first name, rating and approximate distance, the platform and
    both amounts, and "Open group" (a placeholder page until Phase 6). The accepted push routes to `/match/{groupId}`.
13. **Groups in Phase 5** are created with the fields Phase 6 needs; `readOnlyUntil` is optional (groups are deleted
    when everyone has received, ADR 0031).

14. **Design pass (ADR 0031 #18), decided by Claude on the user's "do everything now" (2026-12-17); the user may override:**
    - Bottom tabs in v1: **Home, Nearby, Profile** (no Runs: runs are v2).
    - Home shows the greeting, delivery fees saved (`users.stats`), the main button and the live strip. The circle header,
      "Next order run", "Active chat" and the bell are left out (circles/runs are v2, chat is Phase 6, inbox is Phase 8).
    - Theme and Log out move from Home to a new Profile tab.
    - The intent sheet has no distance chips (range is automatic, ADR 0031 #16); all six platforms stay, in one
      scrolling row; the landmark field stays optional.
    - Nearby shows a "Request ended. Still searching nearby…" state after the user's request is declined or expires
      and nothing else is pending, with a "Back to Nearby" button.
15. **Send and accept races (security review):** send runs its limit checks and insert in one transaction that bumps
    `users.requestLockSeq` of both users; accept re-checks blocks and moderation inside its transaction; a block-caused
    cancel is shown to the other side as `intent_ended`.

## Consequences

- Request, `request.incoming` and the copy catalogue change shape (`amountInr`, `fromMode`, `toMode` instead of
  `item`); the API client is regenerated.
- The nearby visibility ports for "already in a group together" and "hidden for this search" become real lookups.
- Matched users are stuck until the dev close route or Phase 6 Leave; this is acceptable only because no tester
  build ships in between.

## Alternatives considered

- Free-text note on a request: needs moderation before chat exists. Rejected for v1.
- Both intents end on match (groups of 2 in Phase 5): simpler, but fewer full baskets. Rejected.
- Asking for notification permission at the first Ask: rejected by the human in favour of right after onboarding.
