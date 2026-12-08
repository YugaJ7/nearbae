# 0023. An ordered group closes only when everyone has marked received

- **Status:** Accepted (human decision, 2026-12-08)
- **Date:** 2026-12-08
- **Overrides:** SPEC §13 Groups ("or host closes after 2 h with reminders sent"); replaces the earlier proposed stale-group auto-close backstops
- **Extends:** ADR 0020 (48 h purge)

## Context
The spec let the host close an ordered group 2 h after "Order placed", and the spec-guardian review proposed timer backstops (close 6 h after creation if not ordered, 24 h after ordering) so the 48 h deletion clock always starts. The human decided: **a group is not abandoned until everyone has marked received.**

## Decision
- Once a group is `ordered`, it closes **only** when every active member has marked received (`closeReason = completed`). There is no host close and no timer-based close after ordering.
- Delivery reminders stay as the only nudge: max **3**, 30 min apart, starting 30 min after "Order placed".
- `GroupCloseReason` is now `completed` · `host_left` · `not_enough_members` · `admin_closed`. The values `host_closed` and `stale`, the `group.stale-close` job and the `CLOSE_TOO_EARLY` error are removed.
- **Pre-order closes are unchanged** (structural; there is nothing to receive):
  - the host leaves → `host_needed`; nobody becomes host within 10 min → closes `host_left`;
  - in `host_needed`, any active member may close at once via `POST /v1/groups/{id}/close` (the "Host dropped out → Close" choice in SPEC §12) → `host_left`. The endpoint is kept only for this case, so members need not wait for the 10-min job;
  - the last joiner leaves → `not_enough_members`.
- Admins can still close a group for moderation (`admin_closed`).

## Consequences
- A group whose member never taps *Received* keeps its chat, payment and handover data **until they do**; the 48 h purge clock starts only at close. This is consistent with the privacy policy wording ("deleted 48 hours after the order closes"), but data can live longer in practice. The privacy row may want a clarifying sentence (human, legal text).
- Fees saved and `orderHistory` are written only on `completed`.
- Such a group keeps the member's `activeGroupId`, so they cannot join another group until everyone has marked received. Admins can see long-running ordered groups via the `{status, orderPlacedAt}` index and close them for moderation if needed.

## Alternatives considered
- Spec's host close after 2 h: rejected by the human.
- Timer backstops (6 h / 24 h): rejected by the human.

## Sources
- Human answer, 2026-12-08 ("grp will not be abandoned until everyone has marked received"); spec-guardian review HIGH #3
