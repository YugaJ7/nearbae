# ADR 0033 — Cart + gap intents, same-platform best-fit list, open groups

- **Status:** Accepted (2026-12-17). Overrides ADR 0032 #1, #2 and #3 and the intent modes of ADR 0026 / 0031.
- **Context links:** SPEC §7, §13; ADR 0026, 0031, 0032; `docs/state-machines.md` §1–§2; `docs/realtime-events.md`

## Context

Testing the Phase 5 build on a phone, the human found the two modes ("Need an item" / "I'm ordering") were the
same thing: everybody posting is ordering a small cart and wants free delivery. They simplified the flow on
2026-12-17 and asked for it to be built in Phase 5 before merging.

## Decision

1. **An intent is a cart, not an item.** The sheet asks only:
   - platform;
   - **cart value** (₹1–20,000);
   - **amount still needed for free delivery**, called the gap (₹0–2,000);
   - location;
   - an optional landmark.

   Removed: `mode`, `itemName`, `amountInr`, `deliveryFeeInr` and `freeDeliveryThresholdInr`. The API carries
   `cartValueInr` and `freeDeliveryGapInr`. Item names are shared inside the group (Phase 6).
2. **Who is shown.** Nearby shows everyone with a live intent **on the same platform** inside the auto-widened
   radius. All the visibility rules stay: blocks, moderation, "hidden for this search", "already in my group".
   - **Best fit first:** an entry whose cart value is ≥ my gap (`closesMyGap: true`) comes first. Within each
     band, the closest entry comes first.
   - Users still see only an approximate distance.
3. **Host.** No side is host when a group forms; every new group is `host_needed`. The members pick a host in
   Phase 6.
4. **Groups stay open until 4 members.** After a match, every member's intent stays `active` and carries
   `groupId`. When the group reaches 4, all member intents become `matched`.
   - The Nearby list and radar show an open group as **one entry** (`kind: group`), with:
     - the member count;
     - up to 3 first names;
     - the combined cart value;
     - the group's remaining gap: the highest member threshold (cart + gap) minus the combined cart, never below 0;
     - its distance, which is the closest member.

   Group members never appear one by one.
5. **Joining a group.**
   - **No host yet:** a request to a group entry joins **immediately**. The request is stored as `accepted` and
     the match screen opens.
   - **Host exists:** the request goes to the host as a normal 60 s pending request, and only the host can
     accept it.

   Group full → `GROUP_FULL`; already in another group → `ALREADY_IN_GROUP`. All earlier send limits still apply.
   An immediate join does not use up one of the 3 pending slots.
6. **A person-to-person request** carries the sender's platform, cart value and gap, all snapshotted. It works as
   before (60 s, accept / decline / cancel / expire). On accept, a `host_needed` group is created.
7. **The "someone nearby is ordering" push** goes to same-platform viewers who have a live intent, are not in a
   group, and are in range. The 15-minute cap, the setting and the socket-skip stay.
8. **UI.**
   - Sheet: the cart value uses the large amount style, and the gap uses a smaller one (matching the
     `Post intent` reference sizes).
   - Nearby: the radar card is always shown, also while searching and when nobody is nearby, with the status
     text under it.
   - Group blips read "Riya + 2" with the combined cart value.

## Consequences

- This is a contract change to intents, nearby, requests and their realtime payloads, and the client is
  regenerated. Development databases with old intents should be reseeded, because old intents have no gap.
- Until Phase 6 adds group rooms, only the requester and the member whose intent was targeted get the join event
  right away. Other members see the change the next time the group is fetched. This is a known gap.
