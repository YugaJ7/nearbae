@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden.dart';

void _noop() {}

void main() {
  group('NbOrderItemsCard behaviour', () {
    testWidgets('renders grouped items and invokes platform action', (
      tester,
    ) async {
      var opened = false;
      await tester.pumpWidget(
        nbTestApp(
          NbOrderItemsCard(
            title: 'Items to add',
            groups: const [
              NbOrderMemberGroup(
                memberName: 'Aman K.',
                share: '₹58',
                items: [NbOrderItem(name: 'Cold coffee', amount: '₹58')],
              ),
              NbOrderMemberGroup(
                memberName: 'Neha S.',
                share: '₹40',
                items: [
                  NbOrderItem(name: 'Lays Classic', quantity: 2, amount: '₹40'),
                ],
              ),
            ],
            platformActionLabel: 'Open Blinkit app',
            onOpenPlatform: () => opened = true,
          ),
        ),
      );

      expect(find.text('ITEMS TO ADD'), findsOneWidget);
      expect(find.text('Aman K.'), findsOneWidget);
      expect(find.text('Lays Classic ×2'), findsOneWidget);

      await tester.tap(find.text('Open Blinkit app'));
      await tester.pumpAndSettle();
      expect(opened, isTrue);
    });
  });

  group('NbOrderItemsCard goldens', () {
    nbGoldenTest(
      'NbOrderItemsCard',
      fileName: 'nb_order_items_card',
      scenarios: {
        'grouped with button': () => const NbOrderItemsCard(
          title: 'Items to add',
          groups: [
            NbOrderMemberGroup(
              memberName: 'Aman K.',
              share: '₹58',
              items: [NbOrderItem(name: 'Cold coffee', amount: '₹58')],
            ),
            NbOrderMemberGroup(
              memberName: 'Neha S.',
              share: '₹96',
              items: [
                NbOrderItem(name: 'Lays Classic', quantity: 2, amount: '₹40'),
                NbOrderItem(
                  name: 'Oreo',
                  amount: '₹56',
                  statusBadge: 'Out of stock',
                ),
              ],
            ),
          ],
          platformActionLabel: 'Open Blinkit app',
          onOpenPlatform: _noop,
        ),
      },
    );
  });
}
