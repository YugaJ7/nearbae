@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden.dart';

void _noopVote(NbRatingVote _) {}
void _noopTag(String _) {}

void main() {
  group('NbRatingMemberRow behaviour', () {
    testWidgets('shows tags only when thumbs up is selected', (tester) async {
      NbRatingVote? vote = NbRatingVote.down;
      String? toggledTag;

      await tester.pumpWidget(
        nbTestApp(
          StatefulBuilder(
            builder: (context, setState) => NbRatingMemberRow(
              name: 'Riya M.',
              subtitle: 'Host · Blinkit',
              thumbsUpLabel: 'Thumbs up',
              thumbsDownLabel: 'Thumbs down',
              vote: vote,
              onVoteChanged: (v) => setState(() => vote = v),
              tagsOverline: 'What went well?',
              tags: const ['Easy handover', 'Paid on time'],
              selectedTags: const {'Easy handover'},
              onTagToggled: (t) => toggledTag = t,
            ),
          ),
        ),
      );

      expect(find.text('Easy handover'), findsNothing);

      final upTarget = tester.getSize(find.bySemanticsLabel('Thumbs up'));
      expect(upTarget.height, greaterThanOrEqualTo(NbSizes.minTapTarget));

      await tester.tap(find.text('Thumbs up'));
      await tester.pumpAndSettle();

      expect(find.text('WHAT WENT WELL?'), findsOneWidget);
      expect(find.text('Easy handover'), findsOneWidget);

      await tester.tap(find.text('Paid on time'));
      await tester.pumpAndSettle();
      expect(toggledTag, 'Paid on time');
    });

    testWidgets('passes avatar colours to NbAvatar', (tester) async {
      const fill = Color(0xFF1E88E5);
      const foreground = Color(0xFFFFFFFF);

      await tester.pumpWidget(
        nbTestApp(
          const NbRatingMemberRow(
            name: 'Riya M.',
            thumbsUpLabel: 'Thumbs up',
            thumbsDownLabel: 'Thumbs down',
            vote: null,
            onVoteChanged: _noopVote,
            avatarFillColor: fill,
            avatarForegroundColor: foreground,
          ),
        ),
      );

      final avatar = tester.widget<NbAvatar>(find.byType(NbAvatar));
      expect(avatar.fillColor, fill);
      expect(avatar.foregroundColor, foreground);
    });
  });

  group('NbRatingMemberRow goldens', () {
    nbGoldenTest(
      'NbRatingMemberRow',
      fileName: 'nb_rating_member_row',
      scenarios: {
        'thumbs up with tags': () => const NbRatingMemberRow(
          name: 'Riya M.',
          subtitle: 'Host · Blinkit',
          thumbsUpLabel: 'Thumbs up',
          thumbsDownLabel: 'Thumbs down',
          vote: NbRatingVote.up,
          onVoteChanged: _noopVote,
          tagsOverline: 'What went well?',
          tags: ['Easy handover', 'Paid on time'],
          selectedTags: {'Easy handover'},
          onTagToggled: _noopTag,
        ),
        'thumbs down': () => const NbRatingMemberRow(
          name: 'Riya M.',
          subtitle: 'Host · Blinkit',
          thumbsUpLabel: 'Thumbs up',
          thumbsDownLabel: 'Thumbs down',
          vote: NbRatingVote.down,
          onVoteChanged: _noopVote,
          tagsOverline: 'What went well?',
          tags: ['Easy handover', 'Paid on time'],
          onTagToggled: _noopTag,
        ),
      },
    );
  });
}
