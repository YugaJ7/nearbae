@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden.dart';

void main() {
  group('NbMapCard behaviour', () {
    testWidgets('respects fixed height and renders NbMapBackdrop with icon', (
      tester,
    ) async {
      await tester.pumpWidget(
        nbTestApp(
          const SizedBox(
            width: 342,
            child: NbMapCard(
              icon: NbIcons.pin,
              height: 180,
              semanticLabel: 'Location preview map',
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(NbMapCard)).height, 180);
      expect(find.byType(NbMapBackdrop), findsOneWidget);
      expect(find.byType(NbIcon), findsOneWidget);
    });

    testWidgets('exposes image semantics when semanticLabel is given', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        nbTestApp(
          const SizedBox(
            width: 342,
            child: NbMapCard(
              icon: NbIcons.home,
              semanticLabel: 'Circle location map',
            ),
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(NbMapCard)),
        matchesSemantics(label: 'Circle location map', isImage: true),
      );
      handle.dispose();
    });
  });

  group('NbMapCard goldens', () {
    nbGoldenTest(
      'NbMapCard',
      fileName: 'nb_map_card',
      scenarios: {
        'pin': () => const NbMapCard(icon: NbIcons.pin, height: 180),
        'home': () => const NbMapCard(icon: NbIcons.home, height: 180),
      },
    );
  });
}
