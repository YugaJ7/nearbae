import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/group/domain/chat_message.dart';
import 'package:nearbae/features/group/domain/chat_outbox.dart';
import 'package:nearbae/features/group/domain/chat_repository.dart';
import 'package:nearbae/features/group/presentation/chat/chat_bloc.dart';
import 'package:nearbae/features/group/presentation/widgets/group_chat_section.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../../group_fixtures.dart';

class _MockChatRepository extends Mock implements ChatRepository;

const String _groupId = 'grp-1';
final DateTime _now = DateTime.utc(2026, 12, 18, 12);
final AppLocalizations _l10n = lookupAppLocalizations(const Locale('en'));

void main() {
  late _MockChatRepository repo;

  setUp(() => repo = _MockChatRepository());

  Future<ChatBloc> pumpSection(WidgetTester tester) async {
    var ids = 0;
    final bloc = ChatBloc(
      chatRepository: repo,
      outboxStore: InMemoryOutboxStore(),
      groupId: _groupId,
      myUserId: joinerId,
      incoming: const Stream<ChatMessage>.empty(),
      reconnected: const Stream<void>.empty(),
      idGenerator: () => 'client-${++ids}',
      clock: () => _now,
    )..add(const ChatEvent.load());
    // Not awaited: the bloc lives in the test's fake-async zone, which no
    // longer runs during tear-down.
    addTearDown(() => unawaited(bloc.close()));

    await tester.pumpWidget(
      MaterialApp(
        theme: NbTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        // Reduce motion keeps NbSkeleton static while the thread loads.
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: Scaffold(
          body: BlocProvider<ChatBloc>.value(
            value: bloc,
            child: SingleChildScrollView(
              child: GroupChatSection(group: groupFixture(), meId: joinerId),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    return bloc;
  }

  testWidgets('a failed load shows an offline hint and retries the load', (
    tester,
  ) async {
    var calls = 0;
    when(() => repo.listMessages(_groupId)).thenAnswer((_) async {
      calls++;
      if (calls == 1) return const Err(NetworkFailure());
      return Ok(
        ChatMessagePage(
          items: [
            ChatMessage(
              id: 'm-1',
              type: ChatMessageType.text,
              body: 'Ordering at 9',
              createdAt: _now,
              senderId: hostId,
            ),
          ],
        ),
      );
    });

    await pumpSection(tester);

    expect(find.text(_l10n.error_network), findsOneWidget);
    expect(find.text(_l10n.group_chat_empty), findsNothing);

    await tester.tap(find.text(_l10n.common_retry));
    await tester.pump();
    await tester.pump();

    expect(calls, 2);
    expect(find.text('Ordering at 9'), findsOneWidget);
    expect(find.text(_l10n.error_network), findsNothing);
  });

  testWidgets('a waking server shows the waking hint', (tester) async {
    when(() => repo.listMessages(_groupId))
        .thenAnswer((_) async => const Err(ServerUnavailableFailure()));

    await pumpSection(tester);

    expect(find.text(_l10n.common_server_waking_title), findsOneWidget);
    expect(find.text(_l10n.error_server_waking), findsOneWidget);
  });

  testWidgets('tapping a failed message sends it again', (tester) async {
    when(() => repo.listMessages(_groupId))
        .thenAnswer((_) async => const Ok(ChatMessagePage(items: [])));
    var sends = 0;
    when(
      () => repo.sendMessage(
        _groupId,
        clientMessageId: 'client-1',
        body: 'Gate in 5',
      ),
    ).thenAnswer((_) async {
      sends++;
      if (sends == 1) {
        return const Err(ApiFailure(statusCode: 400, code: 'BAD_REQUEST'));
      }
      return Ok(
        ChatMessage(
          id: 'srv-1',
          type: ChatMessageType.text,
          body: 'Gate in 5',
          createdAt: _now,
          clientMessageId: 'client-1',
          senderId: joinerId,
        ),
      );
    });

    final bloc = await pumpSection(tester);
    bloc.add(const ChatEvent.send('Gate in 5'));
    await tester.pump();
    await tester.pump();
    expect(bloc.state.messages.single.delivery, ChatMessageDelivery.failed);
    expect(
      find.bySemanticsLabel(
        // Merged with the bubble text into one tappable node.
        RegExp(RegExp.escape(_l10n.group_chat_failed)),
      ),
      findsWidgets,
    );

    await tester.tap(find.text('Gate in 5'));
    await tester.pump();
    await tester.pump();

    expect(sends, 2);
    expect(bloc.state.messages.single.delivery, ChatMessageDelivery.sent);
  });
}
