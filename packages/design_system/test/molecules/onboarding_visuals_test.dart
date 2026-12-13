@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden.dart';

void main() {
  group('onboarding visuals behaviour', () {
    testWidgets('NbMapBackdrop renders its child overlay', (tester) async {
      await tester.pumpWidget(
        nbTestApp(
          const NbMapBackdrop(
            child: Center(child: Text('Map Overlay')),
          ),
        ),
      );

      expect(find.text('Map Overlay'), findsOneWidget);
      expect(find.byType(NbMapBackdrop), findsOneWidget);
    });

    testWidgets(
      'NbRadarPing settles with no active ticker when reduce motion is on',
      (tester) async {
        await tester.pumpWidget(
          nbTestApp(
            const MediaQuery(
              data: MediaQueryData(disableAnimations: true),
              child: NbRadarPing(
                child: NbLogo(semanticLabel: 'Nearbae'),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();
        expect(tester.binding.transientCallbackCount, 0);
        expect(find.byType(NbLogo), findsOneWidget);
      },
    );

    testWidgets(
      'NbRadarPing animates when reduce motion is off and disposes cleanly',
      (tester) async {
        await tester.pumpWidget(
          nbTestApp(
            const MediaQuery(
              data: MediaQueryData(),
              child: NbRadarPing(
                child: NbLogo(semanticLabel: 'Nearbae'),
              ),
            ),
          ),
        );

        expect(tester.binding.transientCallbackCount, greaterThan(0));

        final paintFinder = find.descendant(
          of: find.byType(NbRadarPing),
          matching: find.byType(CustomPaint),
        );
        expect(
          find.descendant(
            of: find.byType(NbRadarPing),
            matching: find.byType(RepaintBoundary),
          ),
          findsWidgets,
        );
        final initialPainter = tester.widget<CustomPaint>(paintFinder).painter;

        await tester.pump(const Duration(milliseconds: 1200));

        final updatedPainter = tester.widget<CustomPaint>(paintFinder).painter;
        expect(updatedPainter, isNotNull);
        expect(
          updatedPainter!.shouldRepaint(initialPainter!),
          isTrue,
        );

        // Unmount and verify controller disposes without exceptions.
        await tester.pumpWidget(const SizedBox.shrink());
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('onboarding visuals goldens', () {
    nbGoldenTest(
      'NbMapBackdrop',
      fileName: 'onboarding_map_backdrop',
      scenarios: {
        'with logo': () => const NbMapBackdrop(
          child: Center(
            child: NbLogo(semanticLabel: 'Nearbae'),
          ),
        ),
      },
    );

    nbGoldenTest(
      'NbRadarPing',
      fileName: 'onboarding_radar_ping',
      scenarios: {
        'static reduce motion': () => Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: const Center(
              child: NbRadarPing(
                child: NbLogo(semanticLabel: 'Nearbae'),
              ),
            ),
          ),
        ),
      },
    );
  });
}
