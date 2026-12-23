@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden.dart';

void _noop() {}

void main() {
  group('NbPaymentCard behaviour', () {
    testWidgets('renders amount, payee, status badge and action callbacks', (
      tester,
    ) async {
      var primaryTapped = false;
      var secondaryTapped = false;
      await tester.pumpWidget(
        nbTestApp(
          NbPaymentCard(
            payeeLabel: 'Pay Riya M.',
            subtitle: 'UPI · Cold coffee',
            amount: '₹58',
            status: NbPaymentStatus.pending,
            statusLabel: 'Pending',
            primaryActionLabel: 'Pay with UPI',
            onPrimaryAction: () => primaryTapped = true,
            secondaryActionLabel: 'Pay in cash',
            onSecondaryAction: () => secondaryTapped = true,
          ),
        ),
      );

      expect(find.text('Pay Riya M.'), findsOneWidget);
      expect(find.text('₹58'), findsOneWidget);
      expect(find.text('PENDING'), findsOneWidget);

      await tester.tap(find.text('Pay with UPI'));
      await tester.tap(find.text('Pay in cash'));
      await tester.pumpAndSettle();

      expect(primaryTapped, isTrue);
      expect(secondaryTapped, isTrue);
    });
  });

  group('NbPaymentCard goldens', () {
    nbGoldenTest(
      'NbPaymentCard',
      fileName: 'nb_payment_card',
      scenarios: {
        'pending': () => const NbPaymentCard(
          payeeLabel: 'Pay Riya M.',
          subtitle: 'UPI · Cold coffee',
          amount: '₹58',
          status: NbPaymentStatus.pending,
          statusLabel: 'Pending',
          primaryActionLabel: 'Pay with UPI',
          onPrimaryAction: _noop,
          secondaryActionLabel: 'Pay in cash',
          onSecondaryAction: _noop,
        ),
        'sent': () => const NbPaymentCard(
          payeeLabel: 'Paying Riya M.',
          subtitle: 'UPI',
          amount: '₹58',
          status: NbPaymentStatus.sent,
          statusLabel: 'Sent',
          primaryActionLabel: 'I paid',
          onPrimaryAction: _noop,
          secondaryActionLabel: 'Not yet',
          onSecondaryAction: _noop,
        ),
        'confirmed': () => const NbPaymentCard(
          payeeLabel: 'From Aman K.',
          subtitle: 'UPI · Cold coffee',
          amount: '₹58',
          status: NbPaymentStatus.confirmed,
          statusLabel: 'Confirmed',
          primaryActionLabel: 'Confirm',
          onPrimaryAction: _noop,
          secondaryActionLabel: 'Not received',
          onSecondaryAction: _noop,
        ),
        'cash': () => const NbPaymentCard(
          payeeLabel: 'From Aman K.',
          subtitle: 'Cash at handover',
          amount: '₹58',
          status: NbPaymentStatus.cash,
          statusLabel: 'Cash',
        ),
      },
    );
  });
}
