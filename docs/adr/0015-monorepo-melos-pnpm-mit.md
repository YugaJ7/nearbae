# 0015. Monorepo: Melos 8 config in the root pubspec.yaml, pub workspaces, pnpm 12 workspace, MIT licence

- **Status:** Accepted
- **Date:** 2026-12-08
- **Overrides:** SPEC §4.2 (`melos.yaml` file)

## Context
- **Melos 8.10.2** reads its configuration from the **root `pubspec.yaml` under a `melos:` key**, next to the pub `workspace:` list. **`melos.yaml` has not been used since 7.x.**
  - Each package declares `resolution: workspace`.
  - Workspace globs need Dart ≥ 3.11.
  - On Windows, melos is a `.bat`, so Git Bash needs a wrapper.
- pnpm is at **12.26.0**. Node 26 no longer bundles Corepack (ADR 0004).

## Decision
- Root `pubspec.yaml` has `workspace: [apps/mobile, packages/design_system, packages/design_system/widgetbook, packages/api_client]` and a `melos:` block with scripts: `analyze`, `test`, `codegen`, `codegen:api`, `goldens:update`, `format`, `l10n`.
- **There is no `melos.yaml`.**
- `pnpm-workspace.yaml` → `apps/server` (plus future TS packages). The root `package.json` has `packageManager: "pnpm@12.26.0"` and scripts that delegate to the workspace.
- The repo is a public GitHub repository under the **MIT** licence, with `README.md` and `LICENSE` only. `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md` and `SECURITY.md` (SPEC §4.2) were **removed by human decision on 2026-12-09**.

## Consequences
- Anything in the spec that says `melos.yaml` means the `melos:` key in the root `pubspec.yaml`.
- Contributors install melos (`dart pub global activate melos`) and pnpm (`npm i -g pnpm`). This is documented in the README.

## Alternatives considered
- Melos 6 with `melos.yaml`: outdated.
- Nx or Turborepo: they don't manage Dart packages.
- Separate repos: harder to keep the contract-first OpenAPI in sync.

## Sources
- https://melos.invertase.dev/getting-started
- https://pub.dev/packages/melos
- https://registry.npmjs.org/pnpm
