import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden.dart';

void main() {
  testWidgets('NbLiveIntentStrip callbacks and >= 48 px button targets', (
    tester,
  ) async {
    var edited = 0;
    var stopped = 0;
    await tester.pumpWidget(
      nbTestApp(
        NbLiveIntentStrip(
          itemLabel: 'Cold coffee · ₹58',
          platformLabel: 'Blinkit',
          minutesLeftLabel: '12 min left',
          editLabel: 'Edit',
          stopLabel: 'Stop',
          onEdit: () => edited++,
          onStop: () => stopped++,
        ),
      ),
    );

    await tester.tap(find.text('Edit'));
    await tester.tap(find.text('Stop'));
    expect(edited, 1);
    expect(stopped, 1);

    for (final label in ['Edit', 'Stop']) {
      final size = tester.getSize(
        find.ancestor(of: find.text(label), matching: find.byType(NbPressable)),
      );
      expect(size.width, greaterThanOrEqualTo(NbSizes.minTapTarget));
      expect(size.height, greaterThanOrEqualTo(NbSizes.minTapTarget));
    }
  });

  testWidgets('NbPlatformChipGroup calls onSelected with tapped label', (
    tester,
  ) async {
    const platforms = [
      'Blinkit',
      'Zepto',
      'Swiggy Instamart',
      'Flipkart Minutes',
      'BigBasket',
      'Amazon Now',
    ];
    String? selected = 'Blinkit';

    await tester.pumpWidget(
      nbTestApp(
        NbPlatformChipGroup(
          platforms: platforms,
          selected: selected,
          onSelected: (value) => selected = value,
        ),
      ),
    );

    await tester.tap(find.text('Zepto'));
    expect(selected, 'Zepto');

    for (final p in platforms) {
      expect(find.bySemanticsLabel(p), findsOneWidget);
    }
  });

  testWidgets('NbChoiceChipGroup expand stretches chips across Row', (
    tester,
  ) async {
    await tester.pumpWidget(
      nbTestApp(
        SizedBox(
          width: 300,
          child: NbChoiceChipGroup<String>(
            options: const [('a', 'Need an item'), ('b', 'I’m ordering')],
            selected: 'a',
            expand: true,
            onSelected: (_) {},
          ),
        ),
      ),
    );

    final chipA = tester.getSize(find.byType(NbChip).at(0));
    final chipB = tester.getSize(find.byType(NbChip).at(1));
    expect(chipA.width, closeTo(chipB.width, 0.5));
    expect(chipA.width, closeTo((300 - NbSpacing.sm) / 2, 0.5));
    expect(chipA.height, greaterThanOrEqualTo(NbSizes.chipHeight));
  });

  testWidgets('NbRangeIndicator renders only allowed steps and semantics', (
    tester,
  ) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: nbTestApp(
          NbRangeIndicator(
            rangeM: 200,
            isWidening: true,
            rangeLabel: 'Within 200 m',
            wideningLabel: 'Widening search…',
          ),
        ),
      ),
    );

    await tester.pump();

    for (final step in NbRangeIndicator.steps) {
      expect(find.text('$step'), findsOneWidget);
    }
    expect(find.text('Widening search…'), findsOneWidget);
    expect(find.bySemanticsLabel('Within 200 m'), findsOneWidget);
    expect(tester.binding.hasScheduledFrame, isFalse);

    expect(
      () => NbRangeIndicator(
        rangeM: 150,
        isWidening: false,
        rangeLabel: 'Within 150 m',
        wideningLabel: 'Widening',
      ),
      throwsAssertionError,
    );
  });

  testWidgets('NbNearbyPersonTile taps and fits 360 px at 1.3x text scale', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(360, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var tapped = 0;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 800),
          textScaler: TextScaler.linear(1.3),
        ),
        child: nbTestApp(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: NbSpacing.xl),
            child: NbNearbyPersonTile(
              name: 'Siddharthkrishnan Venkataraman',
              initial: 'S',
              distanceLabel: '~120 m away',
              itemLabel: 'Cold coffee and chocolate biscuits',
              amountLabel: '₹158',
              platformLabel: 'Swiggy Instamart',
              freeDeliveryLabel: '₹40 to free delivery',
              onTap: () => tapped++,
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    await tester.tap(find.byType(NbNearbyPersonTile));
    expect(tapped, 1);

    final size = tester.getSize(find.byType(NbNearbyPersonTile));
    expect(size.height, greaterThanOrEqualTo(NbSizes.minTapTarget));
  });
}
