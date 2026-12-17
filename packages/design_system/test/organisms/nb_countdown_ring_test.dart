import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
    theme: NbTheme.light(),
    home: Scaffold(body: Center(child: child)),
  );

  group('NbCountdownRing', () {
    testWidgets(
      'formats mm:ss, uppercases caption, and exposes semantic label',
      (tester) async {
        await tester.pumpWidget(
          wrap(
            const NbCountdownRing(
              remaining: Duration(seconds: 47),
              caption: 'Seconds left',
              semanticLabel: '47 seconds left',
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('00:47'), findsOneWidget);
        expect(find.text('SECONDS LEFT'), findsOneWidget);
        expect(find.bySemanticsLabel('47 seconds left'), findsOneWidget);
      },
    );

    testWidgets('clamps negative and over-total durations', (tester) async {
      await tester.pumpWidget(
        wrap(
          const NbCountdownRing(
            remaining: Duration(seconds: -5),
            caption: 'Seconds left',
            semanticLabel: '0 seconds left',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('00:00'), findsOneWidget);

      await tester.pumpWidget(
        wrap(
          const NbCountdownRing(
            remaining: Duration(seconds: 90),
            caption: 'Seconds left',
            semanticLabel: '60 seconds left',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('01:00'), findsOneWidget);
    });
  });
}
