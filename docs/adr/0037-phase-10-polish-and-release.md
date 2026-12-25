# ADR 0037 — Phase 10 polish, analytics, admin tool and release preparation

- **Status:** Accepted (2026-12-25)
- **Overrides or extends:** SPEC §9.6, §11, §15, §19, §20; ADR 0025 #3 (tombstones); ADR 0027 (first release);
  ADR 0036 #8, #16
- **Context links:** `docs/data-model.md` §2.17; `docs/state-machines.md` §6; `docs/play-data-safety.md`;
  `docs/play-store-listing.md`; `apps/server/README.md` (admin tool)

## Context
Phase 10 makes the app ready for a closed test on Google Play. The human approved decisions 1–4 on 2026-12-25. The rest
are details that came up while building.

## Decision
**Approved choices**
1. **Deleting the account does not wipe reports.** Someone hidden by reports (three or more open ones, ADR 0036) who
   deletes the account cannot sign up again for a year. The same goes for someone about whom an admin upheld a report
   with `suspended` or `deleted` before the deletion, unless the person was reinstated since. Only an admin ends the bar
   early, by dismissing reports (or upholding them with just a warning) until fewer than three count. A reporter who
   deletes their own account does not end it, but that report stops counting the next time an admin decides something
   about the person. Until every report is decided, upholding one still bars the person for the rest of the year. Before,
   only suspended people were barred. **Not covered:** someone with one or two open reports who deletes the account
   before an admin looks can return, even if a report is upheld later. Covering that means keeping a hash of the email of
   everyone who leaves with an open report.
2. **An admin command-line tool** lists and resolves reports, suspends and reinstates people, and deletes an account by
   email. It runs on the admin's computer and calls the live API like any other client.
3. **No automated two-phone (Patrol) test.** The two-phone checks stay a manual list.
4. **Claude builds this phase alone**, without Antigravity.

**Admin tool**
5. **It never needs the database password.** It signs in with the service account in `apps/server/.env`, as the first
   UID in `ADMIN_UIDS`, with a token that carries the `admin` claim for one hour. The Firebase account itself never gets
   a lasting `admin` claim. The server still checks that the UID is in its own `ADMIN_UIDS`.
6. **Deleting asks for the email a second time**, because it cannot be undone.

**Analytics (SPEC §19)**
7. **One observer turns state changes into events** (`lib/app/analytics/`), so no screen or Bloc has tracking code. Only
   Google sign-in is logged by the router: a cancelled and a finished Google sign-in end in the same state.
8. **Parameters are fixed words and small counts**: `method`, `mode`, `platform`, `radius_m`, `side`, `group_size`. A
   test checks that no name or ID gets through. Report reasons are not sent, since they say something about a person.
   `order_placed` and `order_completed` are counted once per order, by the host's app. `match_created` is counted each
   time someone opens the match screen, so use its number of people, not its number of events. For request outcomes,
   trust `side: receiver`: the sender's app counts a request as expired when the answer came while it was in the
   background.
9. **Left out:** `circle_joined`, `run_created` and `run_joined` (features not in v1), and the `fee_saved` parameter of
   `order_completed`, because the app does not know the amount when the group closes. "Find more people" in a group
   posts for the group and is not counted as `intent_posted`.
10. **No advertising ID.** Firebase Analytics adds the `AD_ID` permissions; the manifest removes them and turns off its
    collection. In Play Console the answer to "Does your app use advertising ID?" is **No**.

**Motion and accessibility**
11. **Page transitions stay Android's own** (predictive back). Tabs fade, list items enter one after another once per
    visit, and "₹ saved" counts up on Home and Profile. It starts from zero each time one of these
    screens opens.
    Everything is still under the system's reduced-motion setting.
12. **The match screen does not open the group by itself**, although SPEC §11 asks for it: ADR 0032 #12 has an "Open
    group" button, and a screen that leaves on a timer is hard to use with a screen reader.
13. **Controls that replace the label of their child also offer the tap.** Twelve widgets were read out by TalkBack but
    could not be activated. A test covers each of them.
14. **Key screens are checked at 360×800, 390×844 and 412×915**, in both themes and at 1.0× and 1.3× text: a screenshot of
    each combination plus Flutter's tap size, label and contrast rules.

**Release**
15. **Precise location is declared on Play.** Google counts any position within less than 3 km² as precise, and Nearbae's
    rounding to about 10 m is far below that. People still only see an approximate distance.
16. **Dependabot updates Dart packages from the repository root**, because the workspace has one lockfile.

## Consequences
- Three unfair reports followed by a deletion lock someone out for up to a year unless an admin looks at the reports, so
  open reports need a regular look.
- The privacy policy does not yet mention that the Firebase account ID, the Nearbae user ID and a hash of the email are
  kept for up to a year for these people. `docs/play-data-safety.md` lists this and the other gaps between the policy
  and the app. The human decides on the wording.
