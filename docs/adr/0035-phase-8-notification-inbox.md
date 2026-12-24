# ADR 0035 — Phase 8 notification inbox, settings and production indexes

- **Status:** Accepted (2026-12-24)
- **Overrides or extends:** SPEC §14, §20 (Phase 7 is skipped in v1); ADR 0031 #1; ADR 0032 (nearby push limit);
  `docs/realtime-events.md` §5.4 (event id of the inbox mirror)
- **Context links:** `docs/data-model.md` §2.12; `docs/realtime-events.md` §3.8, §6; `docs/api/openapi.yaml`
  `/v1/notifications`, `/v1/me/settings`

## Context
Phases 5 and 6 already send every push, create the Android channels and open the right screen on a tap. Phase 8 adds
the inbox, the settings screen and the unread state. The human approved the defaults below on 2026-12-24.

## Decision
1. **Order runs are v2.** Every run belongs to a circle and circles are off in v1 (ADR 0031 #1), so Phase 7 is
   skipped. The `run_*` types and the `order_runs` setting stay in the contract. The app does not show the
   setting and sends its value back unchanged.
2. **A muted category stops the push, not the inbox row.** Settings has four switches: Nearby orders, Requests,
   Order updates, Messages.
3. **Opening the inbox marks everything read.** Rows that were unread keep their dot until the user leaves the
   screen. Rows that arrive while the inbox is covered by another screen, or the app is in the background, are
   marked once the inbox is visible again. Tapping a push marks only its own row (`notificationId` in the FCM data).
4. **One writer.** `FcmPushSender.send` stores the row before it checks the setting, so no push can miss the inbox.
   A failed inbox write is logged and never blocks the push.
5. **`notification.created` has its own event id.** The app drops ids it has already seen on any channel. Sharing
   the push's id would swallow either the push or the inbox event. The inbox is keyed by `notification.id`.
6. **Chat keeps one row per user and group** (`collapseKey`). A new message updates it and makes it unread again.
   Closing the group deletes the row in the same transaction and sweeps once more after the commit; a message push
   that finishes after the close cleans up its own row, so chat text does not outlive the group (ADR 0034 #1).
7. **The 15-minute nearby limit also covers inbox rows.** The slot is claimed for muted users and is no longer given
   back when no device got the push. Otherwise a busy area would fill the inbox.
8. **The match celebration is not replayed from the inbox.** A `/match/{groupId}` row opens the group, and so does
   a request row whose request was already accepted.
9. **Indexes are created when the production server starts.** `autoIndex` stays off in production, and nothing else
   created them. `IndexBuilder` calls `createIndexes()` for every model in the background. It never drops an
   index; a failure is logged as `index creation failed` and does not stop the server.

## Consequences
- Nearby (`2dsphere`) and every TTL clean-up work on a new database without manual steps.
- Changing an index definition still needs a manual drop in Atlas; the server only logs the conflict.
- The first start after this change may create TTL indexes, which then delete documents already past their documented
  retention period (data-model).
