# 0007. Authentication: Firebase Auth with Google (google_sign_in 7) and email link on the default firebaseapp.com domain

- **Status:** Accepted
- **Date:** 2026-12-08
- **Overrides:** SPEC §8.6 ("nearbae.web.app as the link domain")

## Context
- **google_sign_in 7.2.0:**
  - It is a singleton, `GoogleSignIn.instance`. `initialize(clientId:, serverClientId:)` must be awaited **exactly once**, then `authenticate()` is called (guarded by `supportsAuthenticate()`).
  - `googleUser.authentication` is now **synchronous** and exposes **only `idToken`**.
  - On Android it uses Credential Manager and needs a **web** OAuth client ID (`serverClientId`) plus registered SHA-1s. Misconfiguration can show up as `canceled`.
- **firebase_auth 7.1.0:**
  - `dynamicLinkDomain` is removed, so `ActionCodeSettings` uses `linkDomain`.
  - The Firebase Flutter docs say `linkDomain` **cannot be a `web.app` or `firebaseapp.com` default domain**. The Android docs say that if it is omitted, the default `nearbae-in.firebaseapp.com` is used.
  - A non-default `<site>.web.app` used as `linkDomain` is undocumented and treated as unsupported.
- `nearbae-in.web.app` (ADR 0010) is a non-default site, so it cannot be the email-link domain.
- Since 15 Oct 2026, the default Hosting site (`nearbae-in.web.app` / `.firebaseapp.com`) is not created automatically.

## Decision
- **Google:** `GoogleSignIn.instance.initialize(serverClientId: <web client id from config>)` once at bootstrap, then `authenticate()` → `GoogleAuthProvider.credential(idToken:)` → `signInWithCredential` → `POST /v1/auth/session`.
- **Email link:** `sendSignInLinkToEmail` with `ActionCodeSettings(url: 'https://nearbae-in.web.app/auth/email-link', handleCodeInApp: true, androidPackageName: 'com.nearbae.app', androidInstallApp: true)`. **`linkDomain` is omitted**, so links are served from the default **`nearbae-in.firebaseapp.com/__/auth/links`**.
- Android App Links: an intent filter with `autoVerify="true"` for host `nearbae-in.firebaseapp.com`, path prefix `/__/auth/links`. A second filter for `nearbae-in.web.app` covers invites (ADR 0010).
- We deploy `/.well-known/assetlinks.json` on the default site ourselves if Firebase does not serve one (unverified).
- The pending email is stored locally. If the link opens on another device, the app asks for the email again.
- The project ID is not hardcoded: it comes from app config (`FIREBASE_AUTH_DOMAIN`).
- **Apple Sign-In** is deferred to the iOS phase.

## Consequences
- **Human action:** create the default Hosting site with ID = projectId early, before anyone else claims it. Register SHA-1 **and** SHA-256 for the debug, upload and Play app-signing keys.
- Email links show a `firebaseapp.com` URL, which is acceptable.

## Amendment (2026-12-10, Phase 2 docs check)
Re-checked against the current Firebase and package docs before building the flow. The decision above stands; these
requirements were missing:
- **Manifest:** add `<meta-data android:name="flutter_deeplinking_enabled" android:value="false"/>` to MainActivity
  (required by `app_links` since Flutter 3.24), or go_router also receives `/__/auth/links`.
- **Incoming link:** pass the full received URI string to `isSignInWithEmailLink` and `signInWithEmailLink`; the SDK
  parses the code. Never put the email in the continue URL.
- **Errors:** `expired-action-code`, and `invalid-action-code` (malformed or already used) both show "Link expired or
  invalid" with a resend option.
- **Console:** enable Email/Password **and** "Email link (passwordless sign-in)"; `nearbae-in.web.app` and
  `nearbae-in.firebaseapp.com` must be in Authorized domains.
- **Fallback page:** the `url` (`/auth/email-link` on `nearbae-in.web.app`) is where the link lands without the app,
  so it must be a real page (ADR 0028 item 2).
- **assetlinks.json:** nothing is served yet (no Hosting release). After the first deploy, check whether Firebase
  serves one on `nearbae-in.firebaseapp.com`; ours lists every SHA-256 (debug, upload, Play app signing).
- **Versions verified:** firebase_auth 7.1.0, google_sign_in 7.2.0, firebase_app_check 0.5.2, app_links 7.2.2.
- Sources: https://firebase.google.com/docs/auth/android/email-link-auth,
  https://github.com/llfbandit/app_links/blob/main/doc/README_android.md

## Alternatives considered
- A custom domain as `linkDomain`: costs money, which violates SPEC §3.
- Setting `linkDomain` to `nearbae-in.web.app`: excluded by the docs.
- Phone OTP: deferred (SPEC §22, needs DLT registration).

## Sources
- https://pub.dev/packages/google_sign_in
- https://pub.dev/packages/google_sign_in/changelog
- https://firebase.google.com/docs/auth/flutter/federated-auth
- https://firebase.google.com/docs/auth/flutter/email-link-auth
- https://firebase.google.com/docs/auth/android/email-link-auth
- https://firebase.google.com/docs/auth/android/email-link-migration
- https://firebase.google.com/support/dynamic-links-faq
- https://firebase.google.com/docs/hosting/default-site
