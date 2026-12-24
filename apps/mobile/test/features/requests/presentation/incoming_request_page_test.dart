import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/core/realtime/realtime_events.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/requests/domain/join_request.dart';
import 'package:nearbae/features/requests/domain/requests_repository.dart';
import 'package:nearbae/features/requests/presentation/cubit/incoming_request_cubit.dart';
import 'package:nearbae/features/requests/presentation/pages/incoming_request_page.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

class _MockRequestsRepository extends Mock implements RequestsRepository;

class _MockRealtimeClient extends Mock implements RealtimeClient;

JoinRequest _sampleIncoming() {
  final now = DateTime.utc(2026, 12, 16, 18);
  return JoinRequest(
    id: 'req-1',
    from: const RequestUser(
      id: 'u1',
      name: 'Aman',
      ratingUp: 4,
      ratingDown: 0,
      verifiedCircleName: 'Hostel C',
    ),
    to: const RequestUser(id: 'me', name: 'Riya', ratingUp: 10, ratingDown: 0),
    platform: DeliveryPlatform.blinkit,
    fromCartValueInr: 140,
    fromGapInr: 59,
    distanceM: 28,
    status: RequestStatus.pending,
    expiresAt: now.add(const Duration(seconds: 43)),
    createdAt: now,
  );
}

void main() {
  late _MockRequestsRepository repo;
  late _MockRealtimeClient realtime;
  late DateTime now;

  setUp(() {
    repo = _MockRequestsRepository();
    realtime = _MockRealtimeClient();
    now = DateTime.utc(2026, 12, 16, 18);

    when(() => realtime.requestUpdated)
        .thenAnswer((_) => const Stream<RequestUpdatedEvent>.empty());
  });

  Widget wrapWithRouter(IncomingRequestCubit cubit) {
    final router = GoRouter(
      initialLocation: '/requests/incoming/req-1',
      routes: [
        GoRoute(
          path: '/requests/incoming/:requestId',
          builder: (context, state) =>
              IncomingRequestPage(requestId: 'req-1', cubit: cubit),
        ),
        GoRoute(
          path: '/match/:groupId',
          builder: (context, state) =>
              Scaffold(body: Text('match:${state.pathParameters['groupId']}')),
        ),
        GoRoute(
          path: '/groups/:groupId',
          builder: (context, state) =>
              Scaffold(body: Text('group:${state.pathParameters['groupId']}')),
        ),
        GoRoute(
          path: '/nearby',
          builder: (context, state) => const Scaffold(body: Text('nearby')),
        ),
      ],
    );

    return MaterialApp.router(
      theme: NbTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    );
  }

  testWidgets('renders sender card, cart lines, and navigates on Accept', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final req = _sampleIncoming();
    when(() => repo.getRequest('req-1')).thenAnswer((_) async => Ok(req));
    when(() => repo.acceptRequest('req-1')).thenAnswer(
      (_) async => Ok(RequestAcceptance(request: req, groupId: 'grp-7')),
    );

    final cubit = IncomingRequestCubit.forTesting(
      repo,
      realtime,
      now: () => now,
      periodicTimer: (_, _) => _FakeTimer(),
    );
    addTearDown(cubit.close);
    await cubit.load('req-1');

    await tester.pumpWidget(wrapWithRouter(cubit));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('00:43'), findsOneWidget);
    expect(find.text('Aman'), findsOneWidget);
    expect(find.text('₹140'), findsOneWidget);
    expect(
      find.text(
        'Aman wants to order together on Blinkit. '
        'Their cart is ₹140 and needs ₹59 more.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Accept'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('match:grp-7'), findsOneWidget);
  });

  testWidgets('a request accepted earlier opens its group', (tester) async {
    when(() => repo.getRequest('req-1')).thenAnswer(
      (_) async => Ok(
        _sampleIncoming().copyWith(
          status: RequestStatus.accepted,
          groupId: 'grp-7',
        ),
      ),
    );
    final cubit = IncomingRequestCubit.forTesting(
      repo,
      realtime,
      now: () => now,
      periodicTimer: (_, _) => _FakeTimer(),
    );
    addTearDown(cubit.close);
    await tester.pumpWidget(wrapWithRouter(cubit));
    unawaited(cubit.load('req-1'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('group:grp-7'), findsOneWidget);
  });

  testWidgets('navigates to nearby on Decline', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final req = _sampleIncoming();
    when(() => repo.getRequest('req-1')).thenAnswer((_) async => Ok(req));
    when(() => repo.declineRequest('req-1')).thenAnswer((_) async => Ok(req));

    final cubit = IncomingRequestCubit.forTesting(
      repo,
      realtime,
      now: () => now,
      periodicTimer: (_, _) => _FakeTimer(),
    );
    addTearDown(cubit.close);
    await cubit.load('req-1');

    await tester.pumpWidget(wrapWithRouter(cubit));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(
      find.text(
        'Aman wants to order together on Blinkit. '
        'Their cart is ₹140 and needs ₹59 more.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Decline'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('nearby'), findsOneWidget);
  });

  testWidgets('shows failure state on load error', (tester) async {
    when(() => repo.getRequest('req-1'))
        .thenAnswer((_) async => const Err(NetworkFailure()));

    final cubit = IncomingRequestCubit.forTesting(
      repo,
      realtime,
      now: () => now,
      periodicTimer: (_, _) => _FakeTimer(),
    );
    addTearDown(cubit.close);
    await cubit.load('req-1');

    await tester.pumpWidget(wrapWithRouter(cubit));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Try again'), findsOneWidget);
  });
}

class _FakeTimer implements Timer {
  @override
  void cancel() {}

  @override
  bool get isActive => true;

  @override
  int get tick => 0;
}
