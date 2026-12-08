# 0020. Group retention: 48-hour purge plus a slim orderHistory record

- **Status:** Accepted
- **Date:** 2026-12-08
- **Overrides:** SPEC §6.4 `groups` TTL semantics; adds an `orderHistory` collection

## Context
- The owner wants a closed group "dissolved but stored in the DB".
- The privacy policy (web/legal/privacy.md, data table) promises: "Requests, group chats, payment status, handover details: **Deleted 48 hours** after the order closes."
- SPEC §15 says Claude must not edit legal wording.
- The Order history screen and the savings stats (SPEC §12) need durable data.

## Decision
- When a group closes after ordering (only when everyone has marked received; ADR 0023):
  1. It becomes read-only.
  2. The ratings prompt is shown.
  3. The server writes one **`orderHistory`** document per member: `userId`, `groupRef` (opaque), `closedAt`, `platform`, `origin`, `groupSize`, `role` (host/joiner), `myItem` (`{name, amountInr}`), `feeSavedInr` (field names amended 2026-12-08 to match `docs/data-model.md` §2.15 and the OpenAPI `OrderHistoryItem`).
- After **48 h** (the `group.purge` job plus a TTL backup on `purgeAt`), the server deletes: the `groups` document, all of its `messages`, the related `requests`, and any payment and handover data.
- `orderHistory` is kept **until the user deletes their account**, then purged with the account (within 7 days).
- **Ratings** are kept as the privacy policy already states ("until you delete your account").
- `users.stats` (`ordersPooled`, `feesSaved`, ratings) are updated at close.

## Consequences
- **Human action:** add an "Order history" row to the privacy-policy data table (what: date, platform, group size, your item and share, fee saved; retention: until you delete your account). Then bump the policy version so users accept it again.
- Order history shows no co-member names after 48 h. That is a privacy feature.

## Alternatives considered
- Keeping full groups forever: breaks the privacy policy.
- No history at all: breaks the Order history screen.

## Sources
- web/legal/privacy.md (data table, retention column)
- docs/SPEC.md §6.4, §12, §13, §15
