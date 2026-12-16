# 0031. v1 simplification and Phase 4 (intent + nearby radar) decisions

- **Status:** Accepted
- **Date:** 2026-12-14
- **Overrides:** SPEC §1.3–§1.5, §12 (circles, intent, settings), §13 (Intents, Nearby, Groups), ADR 0019 #10–#11,
  ADR 0020, ADR 0023 (read-only window), ADR 0024, ADR 0030 #2–#8
- **Extends:** realtime-events §2.5, §3.1; SPEC §18

## Context
At the start of Phase 4 the human answered the Phase 3 report questions and the Phase 4 open points (2026-12-14).
The answers simplify v1 to one loop: **enter what you need → scan → connect → chat → pay → mark received → done**.

## Decision

### v1 scope
1. **Circles are out of v1** (planned for v2). The code stays but is unreachable behind a feature flag
   `circlesEnabled = false`: the server does not mount the circles and admin-circles modules and skips email-domain
   auto-join at `POST /v1/auth/session`; the app hides the circle onboarding step, the Home "Join a circle" prompt and
   the circle routes. Circle tests keep running so the code compiles for v2. Onboarding is
   legal → profile → location → home. Circle-only intents and the `verifiedOnly` privacy setting go with circles.
   The `/join/CODE` web page stays deployed but is unused.
2. **Women-only is removed completely** (code deleted, not flagged): women-only circles, women-only intents,
   `settings.womenOnlyRadar`, the women-only circle screen and `WOMEN_ONLY_NOT_ALLOWED`.
3. **Gender stays** in profile setup and `PATCH /v1/me` but has no product use in v1.
4. **No circle admins.** Nearbae staff (`ADMIN_UIDS` + admin claim, ADR 0025 #3) stay for dev routes and, later,
   moderation.
5. **A group is deleted as soon as every member marks received.** No 48 h read-only window. A rating prompt
   follows immediately, keyed to the order, not the chat. Order history keeps an anonymous summary (savings).
   Details are designed in Phase 6.

### Phase 4
6. **Intent location:** the app takes a fresh fix when posting (10 s timeout). If that fails it offers the saved
   device location with its landmark. The location is fixed while the intent is live; Edit can refresh it.
7. **Scan range widens automatically:** 50 m → 100 m → 200 m → 500 m. Each step happens after **20 s** with nobody
   visible, and the radar says so. The step is the intent's `radiusM` (`PATCH /v1/intents/:id`), so the mutual-radius
   rule still applies. A user can pick a fixed range on the intent sheet, which turns auto-widen off.
   *(The 20 s step is Claude's default.)*
8. **Distance shown to others:** rounded to 5 m up to 100 m, 10 m up to 200 m, and 50 m beyond (minimum 5 m).
   *(Claude's default: coarser rounding at longer range; never coordinates or bearing.)*
9. **Radar refresh:** socket `nearby.changed` (2 s coalescing) plus a resync on every reconnect. While Nearby is open
   and the socket is down, the app polls `GET /v1/nearby` every 15 s.
10. **Background waiting:** the socket closes 10 s after the app goes to the background and the intent stays live.
    No foreground service. All FCM (device tokens, request incoming, intent expiring/expired, "someone nearby is
    ordering") ships with Phase 5's FCM fallback.
11. **Dev menu and seed tool:** the dev menu (long-press the Home title until a Settings page exists, then the version in Settings) exists only in debug and profile
    builds and is compiled out of release. `POST /v1/dev/seed` runs only on a local server (ADR 0025 #1). Seed users
    auto-accept or decline requests from Phase 5.

### Phase 3 carry-overs
12. **Request a circle** keeps the Type chips and the extra "Request a circle" link (dormant with circles, item 1).

### Security review (2026-12-14)
13. **Location-write limit (anti-trilateration):** a user may set an intent location (posting, or editing `location`)
    at most once per **60 s** and **6 times per hour**; beyond that the API returns 429 `THROTTLED` with
    `details.retryAfterS`. A duplicate post while one is active still returns `INTENT_ALREADY_ACTIVE` first. The
    counter is in memory (one Render instance in v1; a restart resets it). Nearby results are ordered by the
    rounded distance, never the raw one. (User decision 2026-12-14.)
14. **Onboarding gate on intents and nearby:** posting, editing, renewing and `GET /v1/nearby` need the current
    terms + privacy accepted (403 `LEGAL_ACCEPTANCE_REQUIRED`) and a complete profile (403 `ONBOARDING_INCOMPLETE`),
    as the OpenAPI onboarding gate already required. v1 has no circle requirement. Stopping an intent and reading
    `GET /v1/intents/me` stay allowed.

### Phase 4 report answers (2026-12-16)
15. **Location fuzz (anti-trilateration, "do the best"):** every intent location write is moved to a uniformly random
    point within `INTENT_LOCATION_FUZZ_M` metres (default 25, max 50; 0 only in tests) before it is stored. The precise
    fix is never persisted; the offset is fixed for the intent's life, so repeated queries cannot average it out, and the
    write limit (#13) stops forcing fresh draws. Range matching and displayed distances use the moved point, so two
    people 50 m apart may first appear after the auto-widen to 100 m.
16. **Range picking stays automatic:** the scan keeps auto-widening 50 → 100 → 200 → 500 m (#8); there is no fixed
    range chip in v1.
17. **Edit keeps the widened range:** after an auto-widen, the live strip and a later Edit use the widened radius.
18. **Design pass deferred to Phase 5:** Home, Nearby and the intent sheet are matched to the Figma frames in Phase 5,
    when the savings, order-run, chat and Ask content exists.
19. **Legal version bump deferred:** bump the terms/privacy version once, before publishing, after the app is
    complete. Tracked in the git-ignored pre-launch checklist (`PRE_LAUNCH_CHECKLIST.md`).

## Consequences
- Contract changes: remove `womenOnly`, `circleOnly`, `circleIds`, `womenOnlyRadar`, `verifiedOnly`,
  `WOMEN_ONLY_NOT_ALLOWED`, `NO_VERIFIED_CIRCLE`; `RadiusM` becomes 50 | 100 | 200 | 500; `verifiedCircleName` and
  `circleName` stay in the schema but are always `null` in v1.
- The visibility rule (state-machines §1) loses the circle-only, women-only, `womenOnlyRadar` and `verifiedOnly`
  clauses. Blocks, groups, hidden targets, mutual radius and `hiddenFromNearby` stay.
- A wider range can match people up to 500 m away; handover stays at a public meeting point.
- Privacy policy and data-safety text must drop circles and women-only before release.
- The spec and earlier ADRs keep their text; this ADR wins where they differ.

## Alternatives considered
- Commenting the circle code out: it would not be analysed or tested and would rot before v2.
- Fixed 50/100 m range with a manual "widen" button: rejected by the human in favour of auto-widening to 500 m.
- An Android foreground service for background waiting: battery use and Play policy friction.
