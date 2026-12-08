# 0019. Product rule clarifications (Phase 0 Q&A)

- **Status:** Accepted
- **Date:** 2026-12-08
- **Overrides or extends:** SPEC §13 (Intents, Nearby, Requests, Groups), §12 (privacy settings)

## Context
SPEC §13 leaves several rules ambiguous. The project owner answered them on 2026-12-08.

## Decision
1. **Mode compatibility:** `need_item` sees `ordering` **and** `need_item`. `ordering` **also** sees both `need_item` and `ordering`. Any two modes can match, and the group decides who hosts.
2. **Mutual radius:** A and B see each other only if `distance ≤ min(radiusA, radiusB)`. Radii are 50 m (default) or 100 m (max).
3. **One active intent and one active group per user.** A user who is in an active group (not yet closed) cannot post a new intent.
4. **Group creation:** accepting a request creates the group, and **both users' intents end** (status `matched`; the location is deleted immediately).
5. **Auto-cancel:** when a user joins a group, all of that user's other `pending` requests, incoming and outgoing, become `cancelled` (reason `group_joined`; amended 2026-12-08 to match the canonical `RequestCancelReason` enum in `docs/data-model.md`), and the other side is notified.
6. **Find more:** `POST /v1/groups/:id/find-more` (host only, group size < 4, before order placed) creates a new intent **owned by the host and linked to the group** (`groupId`). An accepted request adds the requester to the existing group.
7. **Default host** (amended 2026-12-08 after the spec-guardian review): the person who was `ordering`. If **both** were ordering, the **receiver of the request** becomes host. If **neither** was ordering (two `need_item` users), the group starts in `host_needed` with no host and no 10-minute dropout timer, and one of them taps "Become host" (SPEC §13: "two need-item users can agree one hosts"). Hosting can be changed by `POST /groups/:id/host` before the order is placed **and only while no joiner has paid** (`sent`, `confirmed` or `cash_agreed`); after that it is locked (`HOST_CHANGE_LOCKED`), because the money went to the current host's pinned UPI ID. *Confirmed by the human on 2026-12-09 (answer 3a).*
8. **Cash:** the joiner chooses cash → `cash_proposed`; the host agrees → `cash_agreed`. *Order placed* is allowed only when every joiner is `confirmed` or `cash_agreed`.
9. **Fees saved** (default ₹30, configurable) are credited to **every member, including the host**, when the group closes.
10. **Women-only:** uses the self-declared `gender = female`. There is no separate verification. Women-only intents and circles are visible only to users with `gender = female`.
11. **"Verified"** (badge, the verified-only privacy toggle, circle-only intents) means **a member of at least one circle**, joined by invite code, college email domain or admin.
12. **Distance display:** rounded to 5 m as in SPEC §13. The owner accepts the trilateration risk (documented in `docs/threat-model.md` as accepted, with basic mitigations: rate limits plus App Check).
13. **Group lifecycle:** match → group → chat and handover → when every member marks **received**, the group closes and dissolves. Retention is in ADR 0020.
14. **Blocking someone you share a group with** (human, 2026-12-09, answer 4a): the block applies to the **future** only. It does not remove either user from a group they already share; that order finishes normally (money may already have changed hands). From then on they never see or contact each other (nearby, requests, runs). The blocker can also report the other user.
15. **Rating records** (human, 2026-12-09, answer 5a): each individual rating row (who rated whom, thumbs and tags) is deleted after **90 days** by a TTL on `ratings.createdAt`. Only the totals on `users.stats` remain, which matches the privacy policy ("shown only as totals").

## Consequences
- The server enforces these rules, and the app mirrors them. `docs/state-machines.md`, `docs/data-model.md` and `openapi.yaml` follow this ADR.
- Self-declared gender is weak protection for women-only spaces. This is an accepted risk; reports and blocks are the mitigation.

## Alternatives considered
- Gender verification via a women-only circle admin: skipped by the owner.
- Asymmetric radius (each user sees within their own radius): leaks presence to wider-radius users.

## Sources
- Project owner answers, 2026-12-08
