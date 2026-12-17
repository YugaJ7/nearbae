import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

void main() {
  const items = [
    NbBottomNavItem(icon: NbIcons.home, label: 'Home'),
    NbBottomNavItem(icon: NbIcons.mapPin, label: 'Nearby'),
    NbBottomNavItem(icon: NbIcons.user, label: 'Profile'),
  ];

  Widget wrap(Widget child, {EdgeInsets viewPadding = EdgeInsets.zero}) =>
      MediaQuery(
        data: MediaQueryData(viewPadding: viewPadding),
        child: MaterialApp(
          theme: NbTheme.light(),
          home: Scaffold(bottomNavigationBar: child, body: const SizedBox()),
        ),
      );

  group('NbBottomNav', () {
    testWidgets('renders all items and fires onTap with tapped index', (
      tester,
    ) async {
      int? tapped;
      await tester.pumpWidget(
        wrap(
          NbBottomNav(
            items: items,
            currentIndex: 0,
            onTap: (index) => tapped = index,
          ),
        ),
      );

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Nearby'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);

      await tester.tap(find.text('Nearby'));
      expect(tapped, 1);

      await tester.tap(find.text('Profile'));
      expect(tapped, 2);
    });

    testWidgets('exposes selected semantics and >= 48px tap targets', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(NbBottomNav(items: items, currentIndex: 1, onTap: (_) {})),
      );

      final homeSemantics = tester.getSemantics(find.bySemanticsLabel('Home'));
      final nearbySemantics = tester.getSemantics(
        find.bySemanticsLabel('Nearby'),
      );
      expect(homeSemantics.flagsCollection.isSelected, Tristate.isFalse);
      expect(nearbySemantics.flagsCollection.isSelected, Tristate.isTrue);

      final nearbySize = tester.getSize(find.bySemanticsLabel('Nearby'));
      expect(nearbySize.height, greaterThanOrEqualTo(NbSizes.minTapTarget));
    });

    testWidgets('applies bottom viewPadding for edge-to-edge safety', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          NbBottomNav(items: items, currentIndex: 0, onTap: (_) {}),
          viewPadding: const EdgeInsets.only(bottom: 34),
        ),
      );

      final navRect = tester.getRect(find.byType(NbBottomNav));
      final homeTabRect = tester.getRect(find.bySemanticsLabel('Home'));
      expect(navRect.bottom - homeTabRect.bottom, closeTo(34, 0.01));
    });
  });
}
