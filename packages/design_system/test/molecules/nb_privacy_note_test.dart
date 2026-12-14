@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden.dart';

void main() {
  group('NbPrivacyNote behaviour', () {
    testWidgets('renders lock icon and muted copy', (tester) async {
      await tester.pumpWidget(
        nbTestApp(
          const NbPrivacyNote(
            text: 'Your exact address stays private before a match.',
          ),
        ),
      );

      expect(
        find.text('Your exact address stays private before a match.'),
        findsOneWidget,
      );
      expect(find.byType(NbIcon), findsOneWidget);
    });
  });

  group('NbPrivacyNote goldens', () {
    nbGoldenTest(
      'NbPrivacyNote',
      fileName: 'nb_privacy_note',
      scenarios: {
        'lock': () => const NbPrivacyNote(
          text: 'Your exact address stays private before a match.',
        ),
        'shield': () => const NbPrivacyNote(
          icon: NbIcons.shieldCheck,
          text: 'You’ll get a verified badge after joining.',
        ),
      },
    );
  });
}
