import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/platform/upi_launcher.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/features/group/data/delivery_app_launcher.dart';
import 'package:nearbae/features/group/domain/chat_message.dart';
import 'package:nearbae/features/group/domain/chat_outbox.dart';
import 'package:nearbae/features/group/domain/chat_repository.dart';
import 'package:nearbae/features/group/domain/group.dart';
import 'package:nearbae/features/group/domain/group_change.dart';
import 'package:nearbae/features/group/domain/group_repository.dart';
import 'package:nearbae/features/group/presentation/bloc/group_bloc.dart';
import 'package:nearbae/features/group/presentation/chat/chat_bloc.dart';
import 'package:nearbae/features/group/presentation/pages/group_page.dart';
import 'package:nearbae/features/location/domain/location_service.dart';
import 'package:nearbae/features/ratings/domain/rating_prompt.dart';
import 'package:nearbae/features/ratings/domain/ratings_repository.dart';

/// Mock group repository for group page tests.
class MockGroupRepository extends Mock implements GroupRepository;

/// Mock chat repository for group page tests.
class MockChatRepository extends Mock implements ChatRepository;

/// Mock realtime client for group page tests.
class MockRealtimeClient extends Mock implements RealtimeClient;

/// Mock UPI launcher for group page tests.
class MockUpiLauncher extends Mock implements UpiLauncher;

/// Mock location service for group page tests.
class MockLocationService extends Mock implements LocationService;

/// Mock ratings repository for group page tests.
class MockRatingsRepository extends Mock implements RatingsRepository;

/// Mock delivery app launcher for group page tests.
class MockDeliveryAppLauncher extends Mock implements DeliveryAppLauncher;

/// Fixed clock for the group page (host-dropout countdown).
final DateTime groupTestNow = DateTime.utc(2026, 12, 18, 12);

/// Real [GroupBloc] + [ChatBloc] wired to mocks. Both blocs are `final`
/// classes, so the page is driven through mocked repositories instead of
/// `MockBloc`; [EventRecorder] observes the events the page adds.
class GroupPageHarness {
  /// Creates the mocks and blocs; [initial] is what `getGroup` returns first
  /// and [messages] the first chat page (newest first).
  new({
    required this.currentUserId,
    required Result<Group, AppFailure> initial,
    List<ChatMessage> messages = const [],
  }) {
    when(() => groupRepo.changes(any())).thenAnswer((_) => changes.stream);
    when(() => realtime.onConnected).thenAnswer((_) => connected.stream);
    when(() => groupRepo.getGroup(any())).thenAnswer((_) async => initial);
    when(() => chatRepo.listMessages(any(), before: any(named: 'before')))
        .thenAnswer((_) async => Ok(ChatMessagePage(items: messages)));
    when(ratingsRepo.listPrompts)
        .thenAnswer((_) async => const Ok(<RatingPrompt>[]));

    groupBloc = GroupBloc(groupRepo, realtime, upi, location, ratingsRepo)
      ..add(GroupEvent.started(groupId: groupId, currentUserId: currentUserId));
    chatBloc = ChatBloc(
      chatRepository: chatRepo,
      outboxStore: InMemoryOutboxStore(),
      groupId: groupId,
      myUserId: currentUserId,
      incoming: const Stream<ChatMessage>.empty(),
      reconnected: const Stream<void>.empty(),
      idGenerator: () => 'client-${++_ids}',
      clock: () => groupTestNow,
    )..add(const ChatEvent.load());
  }

  /// Group id used by every fixture.
  static const String groupId = 'grp-1';

  /// Signed-in user.
  final String currentUserId;

  /// Group repository mock.
  final MockGroupRepository groupRepo = MockGroupRepository();

  /// Chat repository mock.
  final MockChatRepository chatRepo = MockChatRepository();

  /// Realtime client mock.
  final MockRealtimeClient realtime = MockRealtimeClient();

  /// UPI launcher mock.
  final MockUpiLauncher upi = MockUpiLauncher();

  /// Location service mock.
  final MockLocationService location = MockLocationService();

  /// Ratings repository mock (rating prompt lookup when a group vanishes).
  final MockRatingsRepository ratingsRepo = MockRatingsRepository();

  /// Delivery app launcher mock.
  final MockDeliveryAppLauncher launcher = MockDeliveryAppLauncher();

  /// Realtime `group.updated` changes for [groupId].
  final StreamController<GroupChange> changes =
      StreamController<GroupChange>.broadcast();

  /// Realtime reconnects.
  final StreamController<void> connected = StreamController<void>.broadcast();

  /// Group bloc under test.
  late final GroupBloc groupBloc;

  /// Chat bloc under test.
  late final ChatBloc chatBloc;

  /// Page clock (host-dropout countdown).
  DateTime Function() now = () => groupTestNow;

  int _ids = 0;

  /// The page with both blocs provided above it.
  Widget page() => MultiBlocProvider(
    providers: [
      BlocProvider<GroupBloc>.value(value: groupBloc),
      BlocProvider<ChatBloc>.value(value: chatBloc),
    ],
    child: GroupPage(
      groupId: groupId,
      currentUserId: currentUserId,
      deliveryAppLauncher: launcher,
      now: () => now(),
    ),
  );

  /// Closes both blocs and the realtime streams.
  ///
  /// Never awaited: they were created in the widget test's fake-async zone,
  /// which no longer runs during tear-down, so awaiting would hang the test.
  void dispose() {
    unawaited(groupBloc.close());
    unawaited(chatBloc.close());
    unawaited(changes.close());
    unawaited(connected.close());
  }
}

/// Records every event added to blocs created while it is installed as
/// [Bloc.observer] (a bloc keeps the observer it was created with).
final class EventRecorder extends BlocObserver {
  final List<(Object, Object?)> _events = [];

  /// Events added to blocs of type [B], oldest first.
  List<Object?> eventsOf<B>() => [
    for (final (bloc, event) in _events)
      if (bloc is B) event,
  ];

  /// Forgets the events recorded so far.
  void clear() => _events.clear();

  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    super.onEvent(bloc, event);
    _events.add((bloc, event));
  }
}
