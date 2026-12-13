@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden.dart';

void _noopBool(bool _) {}

void main() {
  group('NbToggleCard behaviour', () {
    testWidgets('toggles value when pill is tapped and shows footnote', (
      tester,
    ) async {
      bool? nextValue;
      await tester.pumpWidget(
        nbTestApp(
          NbToggleCard(
            label: 'Women-only search',
            value: true,
            onChanged: (v) => nextValue = v,
            footnote: 'Matching never shares your room or exact pin.',
          ),
        ),
      );

      expect(find.text('Women-only search'), findsOneWidget);
      expect(find.text('On'), findsOneWidget);
      expect(
        find.text('Matching never shares your room or exact pin.'),
        findsOneWidget,
      );

      await tester.tap(find.text('On'));
      await tester.pumpAndSettle();
      expect(nextValue, isFalse);
    });

    testWidgets('respects disabled state and >=48 px tap target', (
      tester,
    ) async {
      await tester.pumpWidget(
        nbTestApp(
          const NbToggleCard(
            label: 'Women-only search',
            value: false,
            onChanged: null,
          ),
        ),
      );

      final pillSize = tester.getSize(find.byType(AnimatedContainer));
      expect(pillSize.height, greaterThanOrEqualTo(NbSizes.minTapTarget));
      expect(find.text('Off'), findsOneWidget);
    });
  });

  group('NbToggleCard goldens', () {
    nbGoldenTest(
      'NbToggleCard',
      fileName: 'nb_toggle_card',
      scenarios: {
        'on with footnote': () => const NbToggleCard(
          label: 'Women-only search',
          value: true,
          onChanged: _noopBool,
          footnote: 'Matching never shares your room or exact pin.',
        ),
        'off': () => const NbToggleCard(
          label: 'Women-only search',
          value: false,
          onChanged: _noopBool,
        ),
      },
    );
  });
}
