# 0028. Phase 2: auth, legal and profile onboarding decisions

- **Status:** Accepted
- **Date:** 2026-12-10
- **Overrides:** ADR 0022 (Hosting deploy timing, item 2 below), ADR 0025 item 4 (tombstone timing)

## Context
Phase 2 builds splash, onboarding, Google + email-link sign-in, 18+ and terms acceptance, profile setup, the
session API and App Check. The planner found twelve points the spec and the Figma leave open. The human accepted
all twelve proposed defaults on 2026-12-10.

## Decision
1. **Circle step.** Circles arrive in Phase 3. The server reports `needsOnboarding.circle` honestly, but the app's
   route resolver ignores it behind a flag (`circleOnboardingEnabled = false`), so returning users land on Home.
   Phase 3 switches the flag on.
2. **Hosting deploy in Phase 2, link files only.** Android App Links verify against a live
   `/.well-known/assetlinks.json`, so Phase 2 deploys Hosting with **only** `assetlinks.json` and the
   `/auth/email-link` fallback page. The legal pages stay unpublished until Phase 10 (ADR 0022).
3. **In-app Terms/Privacy text.** The app bundles copies of `web/legal/*.md`, kept identical by a sync script and a
   byte-equality test. It works offline and needs no deploy.
4. **Server legal versions.** `TERMS_VERSION` / `PRIVACY_VERSION` stay server constants. A test reads the raw
   front-matter of `web/legal/*.md` and fails if they differ. The legal files are not edited.
5. **Consent before data.** Order: 18+ and terms acceptance → profile. `PATCH /v1/me` returns 403
   `LEGAL_ACCEPTANCE_REQUIRED` until the current versions are accepted (DPDP: consent before collecting gender or
   UPI ID).
6. **Avatar.** Phase 2 ships `initial` avatars only, in a fixed list of colour ids mapped to design tokens. The
   Figma "Add a photo / Or keep your initial" becomes "Choose a colour". The server accepts only listed ids.
   Presets and photos wait for artwork and storage.
7. **Profile design gaps.** Add the "Other" gender chip (SPEC §12 has four options; the Figma shows three) and let
   the chips wrap. Drop the placeholder pin icons on Name and UPI ID. The button label is "Continue".
8. **Sign-out clears** Firebase and Google sessions, the pending email-link address, the cached profile/session and
   hydrated state except the theme. The "onboarding seen" flag is kept. FCM token unregistering waits for Phase 8.
9. **Sign-out entry point.** A temporary "Log out" action on the Home placeholder until Settings (Phase 9).
10. **Splash and onboarding.** The animated splash shows on every cold start while the session restores and wakes the
    server (`GET /v1/legal/current`). Onboarding shows once per install.
11. **Google button** uses Google's official "G" mark, as Google's sign-in branding rules require. The SPEC's
    text-only rule covers delivery-platform names, not identity providers.
12. **Account tombstones** (ADR 0025 item 4) are built in Phase 9 with account deletion, because nothing can create
    one before then. Phase 2 still never re-provisions a `suspended` or `deleted` user.

## Consequences
- **Human action:** deploy Hosting once W1 is done (`firebase deploy --only hosting` from `web/`).
- The terms version lives in three places (web, app bundle, server). The equality tests catch drift; a version bump
  changes all three in one commit.
- Phase 3 must flip `circleOnboardingEnabled` and add the circle and location steps to the route resolver.
- Phase 9 must make `UpdateMeRequest.upiId` sendable as `null` (the generated client drops nulls today) before
  "remove UPI ID" can work.

## Alternatives considered
- Fetching Terms/Privacy from the web: blocked until the Phase 10 legal deploy, and fails offline.
- Deploying the legal pages now: they still contain placeholders and lack legal review (ADR 0022).
- Letting the circle flag block Home in Phase 2: returning users could never reach Home until Phase 3.
