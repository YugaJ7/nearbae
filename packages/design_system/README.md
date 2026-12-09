# Nearbae Design System

Flutter 3.50 UI package (`package:nearbae_design_system`) built with `package:material_ui` and organized in atomic layers.

## Exports

- **Tokens** (`lib/src/tokens/`): `NbColors`, `NbTypography`, `NbTheme`, `NbThemeContext` (`context.nbColors`, `context.nbText`), `NbElevation`, `NbMotion`, `NbRadius`, `NbSizes`, `NbSpacing`
- **Atoms** (`lib/src/atoms/`): `NbAvatar` (`NbAvatarSize`, `NbAvatarShape`), `NbBadge` (`NbBadgeTone`), `NbVerifiedBadge`, `NbButton` (`NbButtonVariant`), `NbChip`, `NbDivider`, `NbIcon`, `NbIcons`, `NbIconButton`, `NbInput`, `NbLogo` (`NbLogoVariant`), `NbPressable`, `NbSkeleton`, `NbToggle`
- **Molecules** (`lib/src/molecules/`): `ChatBubble` (`ChatBubbleKind`, `ChatBubbleDelivery`), `CountdownRing`, `DetailRow`, `EmptyHint`, `LiveIntentStrip`, `MeetingPointCard`, `NbToast` (`NbToastTone`), `PersonCard`, `SavingsCounter`, `SettingsRow`, `StatusStepper`
- **Organisms** (`lib/src/organisms/`): reserved for multi-molecule sections (none in Phase 1)
- **Templates** (`lib/src/templates/`): `ResponsiveBody` (`NbWindowClass`, `NbTextScaleClamp`), `ScreenScaffold`, `SheetScaffold`, `StateScreen`

## Usage

```dart
MaterialApp(
  theme: NbTheme.light(),
  darkTheme: NbTheme.dark(),
  // ...
)

// Inside widgets:
final colors = context.nbColors;
final text = context.nbText;
```

## Rules

- **Tokens only:** never use raw `Color`, `TextStyle`, padding, radius, or duration literals in feature code.
- **Reduce motion:** wrap animation durations with `NbMotion.durationOf(context, duration)` or check `NbMotion.reduceMotion(context)`.

## Widgetbook

Interactive component catalog: [`widgetbook/README.md`](widgetbook/README.md) (`flutter run -d chrome` from `packages/design_system/widgetbook/`).

## Golden tests

Golden tests are tagged `--tags golden` and rendered via Alchemist in light/dark at `1.0×` and `1.3×` text scale:

- `melos run test` — runs unit/widget tests and local platform goldens (`test/*/goldens/windows/`).
- `melos run test:ci` — runs CI goldens only (`--dart-define=CI=true`, `test/*/goldens/ci/`).
- `melos run goldens:update` — regenerates golden files (`flutter test --update-goldens --tags golden`).

CI goldens are made on Windows and checked on the Linux CI runner, where Skia anti-aliases edges very slightly differently. `test/helpers/nb_golden_comparator.dart` therefore ignores differences of at most 24/255 per channel on at most 0.5 % of a golden's pixels; any larger difference fails. Platform goldens stay exact.

## Icon generation

```bash
python packages/design_system/tool/gen_icons.py
```
