import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Standard mobile viewport size for Phase 2 screen goldens.
const Size mobileGoldenSize = Size(390, 844);

/// Renders each scenario in light and dark themes at [mobileGoldenSize]
/// (`390×844`).
void mobileScreenGoldenTest(
  String description, {
  required String fileName,
  required Map<String, Widget Function()> scenarios,
  bool hasInfiniteAnimation = false,
  Future<void> Function(WidgetTester tester)? pumpBeforeTest,
}) {
  unawaited(
    goldenTest(
      description,
      fileName: fileName,
      pumpBeforeTest:
          pumpBeforeTest ??
          (hasInfiniteAnimation ? pumpOnce : onlyPumpAndSettle),
      builder: () => GoldenTestGroup(
        columns: 2,
        children: [
          for (final MapEntry(:key, :value) in scenarios.entries)
            for (final (themeName, theme) in [
              ('light', NbTheme.light()),
              ('dark', NbTheme.dark()),
            ])
              GoldenTestScenario(
                name: '$key · $themeName',
                child: SizedBox(
                  width: mobileGoldenSize.width,
                  height: mobileGoldenSize.height,
                  child: GoldenScreenApp(
                    theme: theme,
                    child: value(),
                  ),
                ),
              ),
        ],
      ),
    ),
  );
}

/// Wraps a presentation page in a localized, themed [MaterialApp] with
/// animations disabled for deterministic golden and widget tests.
class GoldenScreenApp extends StatelessWidget {
  /// Creates a [GoldenScreenApp].
  const new({
    required this.theme,
    required this.child,
    this.textScaler,
    super.key,
  });

  /// Theme to apply to the app.
  final ThemeData theme;

  /// Optional text scaler override for accessibility / overflow checks.
  final TextScaler? textScaler;

  /// The page widget under test.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, inner) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: true,
          textScaler: textScaler,
        ),
        child: inner!,
      ),
      home: child,
    );
  }
}
