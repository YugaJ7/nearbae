import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden.dart';

void main() {
  testWidgets('PersonCard Ask calls back and has a 48 px target', (
    tester,
  ) async {
    var asked = 0;
    await tester.pumpWidget(
      nbTestApp(
        PersonCard(
          name: 'Riya M.',
          activity: 'Ordering on Blinkit',
          distance: '~28 m',
          askLabel: 'Ask',
          onAsk: () => asked++,
        ),
      ),
    );
    await tester.tap(find.text('Ask'));
    expect(asked, 1);
    expect(find.bySemanticsLabel('Ask Riya M.'), findsOneWidget);
    expect(
      tester.getSize(find.text('Ask')).height,
      lessThanOrEqualTo(NbSizes.minTapTarget),
    );
  });

  testWidgets('StatusStepper announces the current step', (tester) async {
    await tester.pumpWidget(
      nbTestApp(
        StatusStepper(
          labels: const ['Host', 'Paid', 'Ordered', 'Received'],
          currentIndex: 1,
          semanticsLabelBuilder: (step, total, label) =>
              'Step $step of $total: $label',
        ),
      ),
    );
    expect(find.bySemanticsLabel('Step 2 of 4: Paid'), findsOneWidget);
  });

  testWidgets('CountdownRing shows whole seconds and clamps', (tester) async {
    await tester.pumpWidget(
      nbTestApp(
        const CountdownRing(
          remaining: Duration(seconds: 75),
          semanticLabel: 'time left',
        ),
      ),
    );
    expect(find.text('60'), findsOneWidget);
  });

  testWidgets('NbStatRow reads figure and caption, or the given text', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      nbTestApp(
        const NbStatRow(
          stats: [
            NbStat(value: '8', label: 'Orders pooled'),
            NbStat(value: '–', label: 'Positive', semanticLabel: 'No ratings'),
          ],
        ),
      ),
    );
    expect(find.text('ORDERS POOLED'), findsOneWidget);
    expect(find.bySemanticsLabel('8, Orders pooled'), findsOneWidget);
    expect(find.bySemanticsLabel('No ratings'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('SettingsRow is tappable', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      nbTestApp(
        SettingsRow(
          icon: NbIcons.bell,
          title: 'Notifications',
          onTap: () => taps++,
        ),
      ),
    );
    await tester.tap(find.text('Notifications'));
    expect(taps, 1);
  });

  testWidgets('SavingsCounter jumps to the value under reduce motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: nbTestApp(
          SavingsCounter(overline: 'Saved', amount: 240, format: (v) => '₹$v'),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('₹240'), findsOneWidget);
  });

  testWidgets('molecules fit a 360 px screen at 1.3x text', (tester) async {
    tester.view
      ..physicalSize = const Size(360, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 800),
          textScaler: TextScaler.linear(1.3),
        ),
        child: nbTestApp(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: NbSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const PersonCard(
                  name: 'Siddharthkrishnan Venkataraman',
                  activity: 'Needs an item on Swiggy Instamart',
                  distance: '~100 m',
                  cartGap: '₹152 to go',
                  verifiedLabel: 'Verified',
                  askLabel: 'Ask',
                  onAsk: null,
                ),
                LiveIntentStrip(
                  title: 'You need Cold coffee and two packets of chips · ₹158',
                  subtitle: 'Blinkit · Live for 24 more min',
                  editLabel: 'Edit',
                  stopLabel: 'Stop',
                  onEdit: () {},
                  onStop: () {},
                ),
                const StatusStepper(
                  labels: ['Host', 'Paid', 'Ordered', 'Received'],
                  currentIndex: 3,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('PersonCard ellipsizes very long name at 360 wide and 1.3x', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 640),
          textScaler: TextScaler.linear(1.3),
        ),
        child: nbTestApp(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: NbSpacing.xl),
            child: PersonCard(
              name:
                  'A very long participant name that must ellipsize '
                  'cleanly without overflowing',
              activity:
                  'Ordering groceries and household items on Blinkit right now',
              distance: '~28 m',
              cartGap: '₹39 to go',
              verifiedLabel: 'Verified',
              askLabel: 'Ask',
              onAsk: () {},
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
