@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden.dart';

void _noopString(String _) {}

void main() {
  group('NbQuickReplies behaviour', () {
    testWidgets('invokes onSelected with tapped reply', (tester) async {
      String? picked;
      await tester.pumpWidget(
        nbTestApp(
          NbQuickReplies(
            replies: const ['On my way', "I'm at the gate"],
            onSelected: (value) => picked = value,
          ),
        ),
      );

      await tester.tap(find.text("I'm at the gate"));
      await tester.pumpAndSettle();
      expect(picked, "I'm at the gate");
    });

    testWidgets('disables chips when onSelected is null', (tester) async {
      await tester.pumpWidget(
        nbTestApp(
          const NbQuickReplies(
            replies: ['On my way', "I'm at the gate"],
            onSelected: null,
          ),
        ),
      );

      final chip = tester.widget<NbChip>(find.byType(NbChip).first);
      expect(chip.onSelected, isNull);
    });
  });

  group('NbQuickReplies goldens', () {
    nbGoldenTest(
      'NbQuickReplies',
      fileName: 'nb_quick_replies',
      scenarios: {
        'default': () => const NbQuickReplies(
          replies: ['On my way', "I'm at the gate", 'Got it'],
          onSelected: _noopString,
        ),
      },
    );
  });
}
