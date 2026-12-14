# Nearbae Web

Static website for Nearbae hosted on Firebase Hosting at `https://nearbae-in.web.app`.

## Structure

- `legal/` — source Markdown (`terms.md`, `privacy.md`, read-only in automated builds).
- `templates/` — HTML layout and static page templates (`index.html`, `delete-account.html`, `join.html`, `404.html`).
- `assets/` — shared stylesheet (`site.css`).
- `build.mjs` — Node build script that renders `legal/*.md` and templates into `public/`.
- `test/build.test.mjs` — Node test suite (`node --test`).
- `public/` — generated build output (git-ignored).
- `firebase.json` — Firebase Hosting config, including CSP (`script-src 'none'`) and rewrite `/join/**` → `/join.html` for the static circle invite fallback page (ADR 0030 #8).

## Build and test

From the repository root:

```bash
pnpm install
pnpm --filter @nearbae/web build
pnpm --filter @nearbae/web test
```

## Preview locally

Build first, then serve `web/public/` with any static HTTP server or Firebase Hosting emulator:

```bash
cd web
npx firebase emulators:start --only hosting
```

## Phase 2 links-only deploy

Human-only step (ADR 0028 item 2). Publishes only `/.well-known/assetlinks.json`, `/auth/email-link`, `/join/*` (invite fallback), `/404.html`, and `/assets/*` while keeping legal pages unpublished (the links-only site has no legal pages yet; those publish in Phase 10):

1. Fill `web/assetlinks.config.json` with your 32-byte uppercase colon-separated SHA-256 fingerprints:
   - **Debug:** `cd apps/mobile/android && ./gradlew signingReport`
   - **Upload keystore:** `keytool -list -v -keystore <upload-keystore> -alias <alias>`
   - **Play app signing:** Play Console → App integrity
2. Build and deploy:

```bash
cd web
npm run build:links
firebase deploy --only hosting
```

## Deploy

Human-only step. After filling placeholders in `legal/*.md` (see `docs/adr/0022-legal-domain-placeholders.md`) and building:

```bash
cd web
pnpm build
firebase deploy --only hosting
```
