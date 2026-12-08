# Nearbae

Nearbae helps neighbours in hostels, PGs, shared flats, and apartment societies pool quick-commerce orders within 50–100 m to split delivery and small-cart fees. Users post live intents or join scheduled circle order runs, match in a temporary group chat, coordinate who hosts the order, settle directly via UPI or cash, and hand over items at a public meeting point.

**Status:** Phase 0 — system design

## Repository layout

```
nearbae/
├─ apps/
│  ├─ mobile/                 # Flutter app
│  └─ server/                 # NestJS API
├─ packages/
│  ├─ design_system/          # Flutter package: tokens → atoms → molecules → organisms → templates
│  │  └─ widgetbook/          # Widgetbook catalog app
│  └─ api_client/             # Dart client GENERATED from docs/api/openapi.yaml (never hand-edit)
├─ web/                       # Firebase Hosting site
│  ├─ legal/terms.md, privacy.md
│  ├─ public/                 # built pages, .well-known/assetlinks.json, delete-account page
├─ brand/                     # logo + icon assets
├─ design/                    # Figma PNG exports
├─ docs/
│  ├─ SPEC.md                 # complete build specification
│  ├─ architecture.md
│  ├─ data-model.md
│  ├─ api/openapi.yaml
│  ├─ realtime-events.md
│  ├─ state-machines.md
│  ├─ threat-model.md
│  ├─ sequences/*.md          # Mermaid sequence diagrams
│  └─ adr/NNNN-title.md
├─ scripts/                   # dev scripts (seed, mock location helpers, codegen)
├─ .github/workflows/
├─ pubspec.yaml               # pub workspace root
├─ pnpm-workspace.yaml
├─ package.json
├─ CLAUDE.md
├─ README.md, LICENSE (MIT)
└─ .gitignore, .editorconfig
```

## Documentation

- [Build Specification](docs/SPEC.md)
- [Architecture Decision Records](docs/adr/README.md)
- [Architecture](docs/architecture.md)

---

Nearbae is not affiliated with any delivery platform.
