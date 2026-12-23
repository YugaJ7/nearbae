@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden.dart';

void _noop() {}

void main() {
  group('NbItemRow behaviour', () {
    testWidgets('hides quantity when 1 and shows ×qty when > 1', (
      tester,
    ) async {
      await tester.pumpWidget(
        nbTestApp(const NbItemRow(name: 'Cold coffee', amount: '₹58')),
      );
      expect(find.text('Cold coffee'), findsOneWidget);
      expect(find.text('₹58'), findsOneWidget);

      await tester.pumpWidget(
        nbTestApp(
          const NbItemRow(name: 'Cold coffee', quantity: 2, amount: '₹116'),
        ),
      );
      expect(find.text('Cold coffee ×2'), findsOneWidget);
      expect(find.text('₹116'), findsOneWidget);
    });

    testWidgets('invokes edit and remove callbacks with >=48 px targets', (
      tester,
    ) async {
      var edited = false;
      var removed = false;
      await tester.pumpWidget(
        nbTestApp(
          NbItemRow(
            name: 'Cold coffee',
            onEdit: () => edited = true,
            editSemanticLabel: 'Edit Cold coffee',
            onRemove: () => removed = true,
            removeSemanticLabel: 'Remove Cold coffee',
          ),
        ),
      );

      final editFinder = find.bySemanticsLabel('Edit Cold coffee');
      final removeFinder = find.bySemanticsLabel('Remove Cold coffee');
      expect(
        tester.getSize(editFinder).height,
        greaterThanOrEqualTo(NbSizes.minTapTarget),
      );
      expect(
        tester.getSize(removeFinder).height,
        greaterThanOrEqualTo(NbSizes.minTapTarget),
      );

      await tester.tap(editFinder);
      await tester.tap(removeFinder);
      expect(edited, isTrue);
      expect(removed, isTrue);
    });
  });

  group('NbItemRow goldens', () {
    nbGoldenTest(
      'NbItemRow',
      fileName: 'nb_item_row',
      scenarios: {
        'single item': () =>
            const NbItemRow(name: 'Cold coffee', amount: '₹58'),
        'multi qty with actions': () => const NbItemRow(
          name: 'Masala Maggi',
          quantity: 3,
          amount: '₹42',
          onEdit: _noop,
          editSemanticLabel: 'Edit Masala Maggi',
          onRemove: _noop,
          removeSemanticLabel: 'Remove Masala Maggi',
        ),
        'out of stock': () =>
            const NbItemRow(name: 'Cold coffee', statusBadge: 'Out of stock'),
      },
    );
  });
}
