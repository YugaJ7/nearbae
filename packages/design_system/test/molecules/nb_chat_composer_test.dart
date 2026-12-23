@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden.dart';

void _noopString(String _) {}

void main() {
  group('NbChatComposer behaviour', () {
    testWidgets('disables send when empty and sends trimmed text', (
      tester,
    ) async {
      String? sent;
      await tester.pumpWidget(
        nbTestApp(
          NbChatComposer(
            hint: 'Message the group...',
            sendSemanticLabel: 'Send message',
            maxLength: 240,
            onSend: (v) => sent = v,
          ),
        ),
      );

      final sendBtn = find.bySemanticsLabel('Send message');
      expect(
        tester.getSize(sendBtn).height,
        greaterThanOrEqualTo(NbSizes.minTapTarget),
      );

      await tester.tap(sendBtn);
      expect(sent, isNull);

      await tester.enterText(find.byType(TextField), '  At the gate  ');
      await tester.pump();
      await tester.tap(sendBtn);
      await tester.pump();

      expect(sent, 'At the gate');
    });

    testWidgets('enforces maxLength on text field', (tester) async {
      await tester.pumpWidget(
        nbTestApp(
          const NbChatComposer(
            hint: 'Message the group...',
            sendSemanticLabel: 'Send message',
            maxLength: 10,
            onSend: _noopString,
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), '123456789012345');
      await tester.pump();
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller?.text, '1234567890');
    });
  });

  group('NbChatComposer goldens', () {
    nbGoldenTest(
      'NbChatComposer',
      fileName: 'nb_chat_composer',
      scenarios: {
        'empty disabled': () => const NbChatComposer(
          hint: 'Message the group...',
          sendSemanticLabel: 'Send message',
          maxLength: 240,
          onSend: _noopString,
        ),
      },
    );
  });
}
