import 'dart:async';
import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:alchemist/alchemist.dart';
import 'package:flutter/rendering.dart';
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
                  child: GoldenScreenApp(theme: theme, child: value()),
                ),
              ),
        ],
      ),
    ),
  );
}

/// Small, reference and large phone sizes that key screens are checked at.
const List<Size> keyScreenSizes = [
  Size(360, 800),
  mobileGoldenSize,
  Size(412, 915),
];

/// Default text and the largest text the app allows.
const List<double> _keyScreenTextScales = [1, 1.3];

List<(String, ThemeData)> _themes() => [
  ('light', NbTheme.light()),
  ('dark', NbTheme.dark()),
];

/// Checks a key screen at every [keyScreenSizes], in both themes and at both
/// ends of the text scale: one screenshot of all of them, and the overflow,
/// tap size, label and contrast rules (SPEC §0.3).
///
/// Turn [checksContrast] off only where the rule samples the smoothed edge of
/// thin text instead of its colour; the token contrast tests still apply.
void keyScreenTest(
  String description, {
  required String fileName,
  required Widget Function() builder,
  bool checksContrast = true,
  Future<void> Function(WidgetTester tester)? pumpBeforeTest,
}) {
  unawaited(
    goldenTest(
      '$description at every phone size',
      fileName: fileName,
      pumpBeforeTest: pumpBeforeTest ?? onlyPumpAndSettle,
      builder: () => GoldenTestGroup(
        columns: keyScreenSizes.length,
        children: [
          for (final (themeName, theme) in _themes())
            for (final scale in _keyScreenTextScales)
              for (final size in keyScreenSizes)
                GoldenTestScenario(
                  name:
                      '${size.width.toInt()}×${size.height.toInt()}'
                      ' · $themeName · $scale×',
                  child: SizedBox.fromSize(
                    size: size,
                    child: GoldenScreenApp(
                      theme: theme,
                      textScaler: TextScaler.linear(scale),
                      child: builder(),
                    ),
                  ),
                ),
        ],
      ),
    ),
  );

  for (final (themeName, theme) in _themes()) {
    for (final scale in _keyScreenTextScales) {
      testWidgets('$description is accessible at every phone size'
          ' ($themeName, $scale×)', (tester) async {
        final semantics = tester.ensureSemantics();
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        for (final size in keyScreenSizes) {
          tester.view.physicalSize = size;
          await tester.pumpWidget(
            GoldenScreenApp(
              key: ValueKey(size),
              theme: theme,
              textScaler: TextScaler.linear(scale),
              child: builder(),
            ),
          );
          await (pumpBeforeTest ?? onlyPumpAndSettle)(tester);

          expect(tester.takeException(), isNull, reason: '$size');
          for (final guideline in [
            androidTapTargetGuideline,
            labeledTapTargetGuideline,
            if (checksContrast) textContrastGuideline,
          ]) {
            await expectLater(tester, meetsGuideline(guideline));
          }
        }
        semantics.dispose();
      });
    }
  }
}

/// Writes [builder] as a 1080×1920 Google Play screenshot to
/// `brand/play/screenshots/` (docs/play-store-listing.md).
void storeScreenshot(
  String fileName, {
  required Widget Function() builder,
  Future<void> Function(WidgetTester tester)? pumpBeforeTest,
}) {
  testWidgets('store screenshot $fileName', tags: 'store-shots', (
    tester,
  ) async {
    const pixels = Size(1080, 1920);
    const logicalWidth = 400.0;
    final ratio = pixels.width / logicalWidth;
    final boundary = GlobalKey();
    tester.view
      ..devicePixelRatio = ratio
      ..physicalSize = pixels
      // Room for the status bar and the gesture bar, as on a phone.
      ..padding = FakeViewPadding(top: 24 * ratio, bottom: 24 * ratio);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: GoldenScreenApp(theme: NbTheme.light(), child: builder()),
      ),
    );
    await (pumpBeforeTest ?? onlyPumpAndSettle)(tester);

    await tester.runAsync(() async {
      final image = await tester
          .renderObject<RenderRepaintBoundary>(find.byKey(boundary))
          .toImage(pixelRatio: ratio);
      final png = await image.toByteData(format: ImageByteFormat.png);
      image.dispose();
      final file = File('../../brand/play/screenshots/$fileName.png');
      await file.create(recursive: true);
      await file.writeAsBytes(png!.buffer.asUint8List());
    });
  });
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
        data: MediaQuery.of(context)
            .copyWith(disableAnimations: true, textScaler: textScaler),
        child: inner!,
      ),
      home: child,
    );
  }
}
