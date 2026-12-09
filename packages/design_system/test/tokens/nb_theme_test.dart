import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

void main() {
  test('light and dark themes carry the token extensions', () {
    final light = NbTheme.light();
    final dark = NbTheme.dark();
    expect(light.brightness, Brightness.light);
    expect(dark.brightness, Brightness.dark);
    expect(light.extension<NbColors>(), NbColors.light);
    expect(dark.extension<NbColors>(), NbColors.dark);
    expect(light.extension<NbTypography>(), NbTypography.standard);
    expect(light.scaffoldBackgroundColor, NbColors.light.bgCanvas);
    expect(dark.scaffoldBackgroundColor, NbColors.dark.bgCanvas);
  });

  testWidgets('context shortcuts read the active theme', (tester) async {
    late NbColors colors;
    await tester.pumpWidget(
      MaterialApp(
        theme: NbTheme.dark(),
        home: Builder(
          builder: (context) {
            colors = context.nbColors;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(colors, NbColors.dark);
  });

  group('NbMotion', () {
    testWidgets('collapses durations when reduce motion is on', (tester) async {
      late Duration reduced;
      late Duration normal;
      await tester.pumpWidget(
        Column(
          children: [
            MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: Builder(
                builder: (context) {
                  reduced = NbMotion.durationOf(context, NbMotion.medium);
                  return const SizedBox();
                },
              ),
            ),
            MediaQuery(
              data: const MediaQueryData(),
              child: Builder(
                builder: (context) {
                  normal = NbMotion.durationOf(context, NbMotion.medium);
                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      );
      expect(reduced, Duration.zero);
      expect(normal, const Duration(milliseconds: 240));
    });

    test('stagger delay caps at 8 items', () {
      expect(NbMotion.staggerDelay(0), Duration.zero);
      expect(NbMotion.staggerDelay(3), const Duration(milliseconds: 120));
      expect(NbMotion.staggerDelay(20), const Duration(milliseconds: 320));
    });
  });
}
