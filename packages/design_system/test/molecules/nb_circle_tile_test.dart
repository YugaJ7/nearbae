@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden.dart';

void _noop() {}

void main() {
  group('NbCircleTile behaviour', () {
    testWidgets('renders title, subtitle, optional badge and fires onTap', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpWidget(
        nbTestApp(
          NbCircleTile(
            icon: NbIcons.users,
            title: 'Hostel C',
            subtitle: 'Delhi NCR · 24 verified members',
            badge: 'Member',
            onTap: () => tapped = true,
          ),
        ),
      );

      expect(find.text('Hostel C'), findsOneWidget);
      expect(find.text('Delhi NCR · 24 verified members'), findsOneWidget);
      expect(find.text('MEMBER'), findsOneWidget);

      await tester.tap(find.byType(NbCircleTile));
      await tester.pumpAndSettle();
      expect(tapped, isTrue);
    });

    testWidgets('exposes button semantics and >=48 px height', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        nbTestApp(
          const NbCircleTile(
            icon: NbIcons.shieldCheck,
            title: 'Women-only circle',
            subtitle: 'Visible to verified members only',
            onTap: _noop,
          ),
        ),
      );

      final size = tester.getSize(find.byType(NbCircleTile));
      expect(size.height, greaterThanOrEqualTo(NbSizes.minTapTarget));
      final semantics = tester.getSemantics(find.byType(NbCircleTile));
      expect(
        semantics,
        matchesSemantics(
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasFocusAction: true,
          hasTapAction: true,
          label: 'Women-only circle\nVisible to verified members only',
        ),
      );
      handle.dispose();
    });
  });

  group('NbCircleTile goldens', () {
    nbGoldenTest(
      'NbCircleTile',
      fileName: 'nb_circle_tile',
      scenarios: {
        'default': () => const NbCircleTile(
          icon: NbIcons.users,
          title: 'Hostel C',
          subtitle: 'Delhi NCR · 24 verified members',
          onTap: _noop,
        ),
        'with badge': () => const NbCircleTile(
          icon: NbIcons.shieldCheck,
          title: 'Women-only circle',
          subtitle: 'Visible to verified members only',
          badge: 'Member',
          onTap: _noop,
        ),
      },
    );
  });
}
