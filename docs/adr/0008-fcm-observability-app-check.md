# 0008. FCM, Crashlytics + Analytics, and App Check with Play Integrity

- **Status:** Accepted
- **Date:** 2026-12-08

## Context
- The FlutterFire majors were all published on 2026-11-16: firebase_core **5.2.0**, firebase_messaging **17.1.0**, firebase_crashlytics **6.1.0**, firebase_analytics **13.1.0**, firebase_app_check **0.5.2**.
  - firebase_core 5 means Android BoM 35, minSdk 24, Dart ^3.12, Flutter ≥ 3.44.
- **firebase_app_check 0.5.0 is breaking:** `activate()` takes `providerAndroid:` / `providerApple:` / `providerWeb:`, and the old `androidProvider:` was removed.
  - The Firebase docs page still shows the old API.
- firebase-admin is **14.5.1** (Node ≥ 22). It verifies tokens with `getAppCheck().verifyToken(token)` from the `X-Firebase-AppCheck` header. Replay protection with `{consume: true}` is in beta.

## Decision
- **FCM** for every notification category in SPEC §14, with per-category Android channels, small icon `ic_stat_nearbae` and accent `#2455C5`.
- **Crashlytics** (fatal and non-fatal) and **Analytics** (the SPEC §19 events, with no PII).
- **App Check:**
  - `FirebaseAppCheck.instance.activate(providerAndroid: kDebugMode ? AndroidDebugProvider() : AndroidPlayIntegrityProvider())`.
  - The Dio interceptor adds the `X-Firebase-AppCheck` header, and the socket handshake carries the token.
  - The server verifies with `getAppCheck().verifyToken`. Whether it enforces is controlled by `APP_CHECK_ENFORCE`: `false` = log only (local/debug), `true` on Render.
  - `consume: true` is not used (beta, and it needs an extra IAM role).
- Since there is one project (ADR 0014), debug tokens are registered in the console per developer device.

## Consequences
- Follow the pub.dev changelog, not the Firebase docs page, for App Check parameter names.
- Crashlytics collection is disabled in debug builds.

## Alternatives considered
- No App Check: weaker defence against scraping and spam (see the threat model).
- Sentry: a second vendor, and its free-tier limits.

## Sources
- https://pub.dev/packages/firebase_app_check/changelog
- https://firebase.google.com/docs/app-check/custom-resource-backend
- https://registry.npmjs.org/firebase-admin
- https://pub.dev/packages/firebase_core
- https://pub.dev/packages/firebase_messaging
