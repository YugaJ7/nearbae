# 0013. Theming: System / Light / Dark through design_system tokens

- **Status:** Accepted
- **Date:** 2026-12-08

## Context
- SPEC §2, §8.8 and §9 define the light and dark tokens and a theme switch in Settings.
- Edge-to-edge (ADR 0002) means the system bar colours can no longer be set.

## Decision
- `NbTheme.light()` and `NbTheme.dark()` are built from `ThemeExtension` tokens with `material_ui` ThemeData.
- `ThemeCubit` (hydrated_bloc 11) stores the `ThemeMode`; the default is System. It is also sent to `PUT /v1/me/settings` for cross-device consistency.
- System bars stay transparent, and only their icon brightness follows the theme (`AnnotatedRegion<SystemUiOverlayStyle>`).
- The splash uses `#FFFFFF` in light mode and `#0B1426` in dark mode (flutter_native_splash `android_12` section).

## Consequences
- Goldens are rendered in both themes (SPEC §9.7).

## Alternatives considered
- Light only: rejected by the spec.

## Sources
- https://pub.dev/packages/hydrated_bloc
- https://pub.dev/packages/flutter_native_splash
