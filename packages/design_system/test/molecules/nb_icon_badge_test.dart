@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden.dart';

void main() {
  group('NbIconBadge behaviour', () {
    testWidgets('renders 56-px outlined square with icon', (tester) async {
      await tester.pumpWidget(
        nbTestApp(
          const NbIconBadge(
            icon: NbIcons.shieldCheck,
            semanticLabel: 'Verified circle',
          ),
        ),
      );

      final size = tester.getSize(find.byType(NbIconBadge));
      expect(size.width, 56);
      expect(size.height, 56);
      expect(find.byType(NbIcon), findsOneWidget);
    });
  });

  group('NbIconBadge goldens', () {
    nbGoldenTest(
      'NbIconBadge',
      fileName: 'nb_icon_badge',
      width: 120,
      scenarios: {
        'shield': () =>
            const Center(child: NbIconBadge(icon: NbIcons.shieldCheck)),
        'lock': () => const Center(child: NbIconBadge(icon: NbIcons.lock)),
      },
    );
  });
}
