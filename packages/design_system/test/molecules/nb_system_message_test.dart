@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden.dart';

void main() {
  group('NbSystemMessage behaviour', () {
    testWidgets('renders icon and text', (tester) async {
      await tester.pumpWidget(
        nbTestApp(
          const NbSystemMessage(
            icon: NbIcons.lock,
            text: 'Chat stays read-only for 48 hours.',
          ),
        ),
      );

      expect(find.byType(NbIcon), findsOneWidget);
      expect(find.text('Chat stays read-only for 48 hours.'), findsOneWidget);
    });

    testWidgets('renders text without icon when omitted', (tester) async {
      await tester.pumpWidget(
        nbTestApp(const NbSystemMessage(text: 'Aman joined the group.')),
      );

      expect(find.byType(NbIcon), findsNothing);
      expect(find.text('Aman joined the group.'), findsOneWidget);
    });
  });

  group('NbSystemMessage goldens', () {
    nbGoldenTest(
      'NbSystemMessage',
      fileName: 'nb_system_message',
      scenarios: {
        'neutral': () => const NbSystemMessage(
          icon: NbIcons.lock,
          text: 'Chat stays read-only for 48 hours.',
        ),
        'success': () => const NbSystemMessage(
          icon: NbIcons.check,
          text: 'Everyone has paid. Place the order in Blinkit first.',
          tone: NbSystemMessageTone.success,
        ),
        'warning': () => const NbSystemMessage(
          icon: NbIcons.triangleAlert,
          text: 'Cold coffee is out of stock.',
          tone: NbSystemMessageTone.warning,
        ),
      },
    );
  });
}
