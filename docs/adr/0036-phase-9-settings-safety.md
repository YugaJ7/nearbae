# ADR 0036 — Phase 9 settings, safety and account deletion

- **Status:** Accepted (2026-12-24)
- **Overrides or extends:** SPEC §12, §13 (Safety), §15, §20; ADR 0025 #6 (App Check tokens are not consumed);
  ADR 0025 #10, #12; ADR 0034 #13; `docs/state-machines.md` §6–§8
- **Context links:** `docs/data-model.md` §2.10, §2.11, §2.17; `docs/api/openapi.yaml` `/v1/me`, `/v1/blocks`,
  `/v1/reports`, `/v1/admin/*`; `web/legal/privacy.md`

## Context
Phase 9 adds blocking, reporting, account deletion, the admin endpoints and the remaining settings screens. The human
approved decisions 1–5 on 2026-12-24. The rest are details that came up while building.

## Decision
**Approved product choices**
1. **Deleting is allowed during an active order.** The person shows as "Deleted user" and counts as having received
   their items, so the group can still close. The same applies to a suspended member of an `ordered` group. If that
   person was the host, their UPI ID also leaves the group: every payment was settled before the order was placed.
2. **No Privacy settings screen in v1.** Its women-only and verified-only options were removed (ADR 0031). Blocked
   users opens directly from Profile.
3. **Report reasons are the contract's safety reasons.** Figma's "Missing item" and "Wrong item" are order problems
   that the group chat handles.
4. **Report or block** is reachable from the group menu, an incoming request and the rating screen. People who left the
   group can still be reported. A block does not remove anyone from a group the two already share (ADR 0019 #14).
5. **An admin can delete an account by email** (`POST /v1/admin/users/delete`), for requests sent to support.

**Account deletion**
6. **Deletion is immediate; the leftovers go after 6 days.** The privacy policy promises "within 7 days". Six days
   leaves one day for a sleeping server.
7. **A sweeper finishes the work, not a jobs collection** (as in ADR 0034 #13). It runs 1 minute after a start and
   then every 10 minutes. `firebaseUid` stays on the deleted user until Firebase confirms that the sign-in is gone, so a
   failed call is retried.
8. **Reports and a deleted account.** Open reports about the person stay until an admin resolves them, and are then
   deleted. Reports the person filed stop counting towards auto-hide at once and go with the purge. Otherwise one
   person could delete, sign up again and hide someone alone.
9. **Known limit:** the first name can remain in the text of other people's inbox rows for up to 30 days (inbox TTL).

**Reports and blocks**
10. **A report never fails because of its group.** If the reporter is not in that group, the report is filed without
    the group and without chat evidence. The answer does not reveal whether the group exists.
11. **Which reports count towards auto-hide** is read from live groups, requests (kept 24 h) and order history (last 30
    days). A group cancelled before ordering leaves no trace, so a later report about it does not count.
12. **Every report goes a year after it was filed**, as the privacy policy says; chat evidence goes 30 days after the
    resolution. A TTL removes resolved reports. The sweeper removes open ones, because the target's count and the block
    between the two people depend on them.
13. **The `action` on a report is only a record.** Suspending or deleting is a separate admin call.
14. **App Check tokens are not consumed** on requests and reports (ADR 0008 stands over ADR 0025 #6). One open report
    per pair and the per-user limits already make a replay useless.

**Orders**
15. **Order history also stores who the co-members are** (`coMemberIds`), so a deleted person's name can be replaced even
    after they renamed themselves.

**App**
16. **Suspended users stay signed in to Firebase** and see one screen: email support, log out, delete account. The server
    does not revoke their Firebase tokens. Every route and the socket check `users.status` anyway, and a revoked token
    would end in a plain sign-out: the person would not learn why and could not delete the account. Coming back to the
    app checks the account again.
17. **Any `426 UPDATE_REQUIRED` answer locks the app on the update screen.** `DELETE /v1/me` still works from an
    outdated app.
18. **The report sheet keeps Figma's two actions** and still offers Block after a report was sent.
19. **The support address is `nearbae.help@gmail.com`**, as on the website and in the privacy policy.
20. **Links open through `android_intent_plus`**, which the app already uses. `url_launcher` was not added.

## Consequences
- New collections in use: `reports`, `accountTombstones`. New indexes are created at server start (ADR 0035 #9).
- The Play requirement for in-app deletion is met; the web page also needs to be deployed.
- iOS (Phase 11) needs its own way to open mail and the store.
- Help & safety, Update required and Account suspended have no Figma frame and wait for a design reference.
