# 0010. Web hosting: Firebase Hosting at nearbae-in.web.app

- **Status:** Accepted
- **Date:** 2026-12-08
- **Overrides:** every `nearbae.web.app` in SPEC (§2, §6.3 invite links, §8.6, §15)

## Context
- `nearbae.web.app` is already taken. Hosting site IDs are globally unique, at most 30 characters, with up to 36 sites per project.
- The human has claimed **`nearbae-in`**.
- The email link must use the default `nearbae-in.firebaseapp.com` site (ADR 0007).

## Decision
**`https://nearbae-in.web.app`** is the public web origin. It serves:
- `/terms` and `/privacy`, rendered from `web/legal/*.md`
- `/delete-account`, the Play-required deletion request page
- `/join/{CODE}` invite links, which open the app through App Links or fall back to the Play Store
- `/.well-known/assetlinks.json` for `com.nearbae.app`
- the email-link continue URL `/auth/email-link`, as a fallback landing page

Configuration:
- The origin is configured as `WEB_BASE_URL`, in app config and on the server. It is never hardcoded in feature code.
- `firebase.json` declares two Hosting targets: `web` → `nearbae-in`, and `auth` → the default site, which carries only `assetlinks.json`.

## Consequences
- The legal drafts still contain `nearbae.web.app`. The human must change them (ADR 0022).
- Whether extra sites are free on the Spark plan was not confirmed. The human has already created `nearbae-in`, which suggests it is allowed.

## Alternatives considered
- A custom domain: costs money.
- Only the default `nearbae-in.web.app`: moot. The project ID is `nearbae-in`, so the chosen site IS the default site, and one Hosting site serves both `nearbae-in.web.app` and `nearbae-in.firebaseapp.com` (one `assetlinks.json`).

## Sources
- https://firebase.google.com/docs/hosting/multisites
- https://firebase.google.com/docs/hosting/default-site
