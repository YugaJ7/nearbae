# 0012. Localization: flutter gen-l10n with ARB, English only at launch

- **Status:** Accepted
- **Date:** 2026-12-08

## Context
SPEC §2 and §8.7 require no string literals in widgets, a structure ready for Hindi later, and currency in `en_IN`. In Flutter 3.50, gen-l10n still emits the **deprecated** material and cupertino localization delegates, and `flutter_localizations` re-exports deprecated copies, which causes `ambiguous_import` (ADR 0003).

## Decision
- `flutter gen-l10n` with `apps/mobile/lib/l10n/app_en.arb`.
  - Keys are `feature_screen_element`, and each has a `@description`.
  - Plurals and placeholders use ICU syntax.
- `intl` 0.20.x: `NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0)`. Distances are shown as `~28 m`.
- CI fails on a string literal inside `Text(...)` under `features/`.
- The ambiguous imports are handled in one place (`core/l10n`) with `hide`.

## Consequences
- Adding Hindi or Hinglish later means adding `app_hi.arb` only.
- A human approves the copy (SPEC §22).

## Alternatives considered
- easy_localization or slang: they add a dependency and are not the Flutter default.

## Sources
- https://pub.dev/packages/intl
- docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui
