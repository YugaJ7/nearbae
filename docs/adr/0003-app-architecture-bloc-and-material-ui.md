# 0003. App architecture: flutter_bloc, feature-first clean architecture, atomic design_system, material_ui

- **Status:** Accepted
- **Date:** 2026-12-08

## Context
- SPEC §2 and §8 fix the choices: flutter_bloc, feature-first clean architecture, and an atomic `design_system` package.
- Flutter 3.50 formally **deprecates `package:flutter/material.dart` and `cupertino.dart`** in favour of the standalone `material_ui` and `cupertino_ui` packages. The migration is `dart fix --apply --code=migrate_design_widgets`.
- go_router 18, animations 3 and alchemist 0.15 already require `material_ui`.
- very_good_analysis 11.1 adds the `migrate_design_widgets` lint.
- Gotchas:
  - `flutter_localizations` re-exports deprecated delegates, which causes `ambiguous_import`.
  - gen-l10n still generates the deprecated delegates in 3.50.

## Decision
- **State:** flutter_bloc 9.x (Bloc for flows, Cubit for simple state), bloc_concurrency 0.3.x, and hydrated_bloc 11.x for `ThemeCubit`. States and events are freezed unions. Conventions follow SPEC §8.4.
- **Structure:** `apps/mobile/lib/{app,core,features/<f>/{data,domain,presentation}}`. Repositories return `Result<T, AppFailure>`. Features compose pages **only** from `packages/design_system` (tokens → atoms → molecules → organisms → templates), with no raw colours, `TextStyle`s, paddings or radii in feature code. This is enforced by a custom lint or a CI grep.
- **Use `material_ui` from day one** in both `apps/mobile` and `packages/design_system`. No new code imports `package:flutter/material.dart`, and very_good_analysis 11.1 with `migrate_design_widgets` stays on.
- The l10n ambiguous-import gotcha is handled with a `hide` import, documented in `core/l10n`, until gen-l10n is updated.

## Consequences
- Some third-party widgets still built on legacy material may need adapters. Record each exception in `docs/tooling.md`.
- Widgetbook 3.25 (Flutter ≥ 3.44) works with `material_ui` themes.

## Alternatives considered
- Riverpod: rejected by SPEC §2.
- Staying on legacy material: alchemist 0.15 and go_router 18 would block upgrades, and the lint would fail.

## Sources
- docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui
- https://pub.dev/packages/flutter_bloc
- https://pub.dev/packages/go_router
- https://pub.dev/packages/very_good_analysis
- https://pub.dev/packages/alchemist
