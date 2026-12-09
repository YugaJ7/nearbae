# Nearbae Web

Static website for Nearbae hosted on Firebase Hosting at `https://nearbae-in.web.app`.

## Structure

- `legal/` — source Markdown (`terms.md`, `privacy.md`, read-only in automated builds).
- `templates/` — HTML layout and static page templates (`index.html`, `delete-account.html`, `404.html`).
- `assets/` — shared stylesheet (`site.css`).
- `build.mjs` — Node build script that renders `legal/*.md` and templates into `public/`.
- `test/build.test.mjs` — Node test suite (`node --test`).
- `public/` — generated build output (git-ignored).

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

## Deploy

Human-only step. After filling placeholders in `legal/*.md` (see `docs/adr/0022-legal-domain-placeholders.md`) and building:

```bash
cd web
pnpm build
firebase deploy --only hosting
```
