import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/di/injection.dart';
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
import 'package:nearbae/features/safety/domain/safety_repository.dart';
import 'package:nearbae/features/safety/presentation/widgets/report_sheet.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../../safety/fake_safety_repository.dart';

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

  testWidgets('shows a skeleton, not a spinner, while loading', (tester) async {
    when(() => repo.getRequest('req-1'))
        .thenAnswer((_) => Completer<Result<JoinRequest, AppFailure>>().future);
    final cubit = IncomingRequestCubit.forTesting(repo, realtime);
    addTearDown(cubit.close);
    unawaited(cubit.load('req-1'));

    await tester.pumpWidget(wrapWithRouter(cubit));
    await tester.pump();

    expect(find.byType(NbSkeleton), findsWidgets);
    expect(find.byType(CircularProgressIndicator), findsNothing);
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

  group('report or block the sender', () {
    late FakeSafetyRepository safety;
    late StreamController<RequestUpdatedEvent> updates;

    setUp(() {
      safety = FakeSafetyRepository();
      getIt.registerSingleton<SafetyRepository>(safety);
      updates = StreamController<RequestUpdatedEvent>.broadcast();
      when(() => realtime.requestUpdated).thenAnswer((_) => updates.stream);
    });

    tearDown(() async {
      await getIt.unregister<SafetyRepository>();
      await updates.close();
    });

    Future<void> openSheet(WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      when(() => repo.getRequest('req-1'))
          .thenAnswer((_) async => Ok(_sampleIncoming()));
      final cubit = IncomingRequestCubit.forTesting(
        repo,
        realtime,
        now: () => now,
        periodicTimer: (_, _) => _FakeTimer(),
      );
      addTearDown(cubit.close);
      await cubit.load('req-1');
      await tester.pumpWidget(wrapWithRouter(cubit));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Report or block Aman'));
      await tester.pumpAndSettle();
      expect(find.byType(ReportSheet), findsOneWidget);
    }

    Future<void> endRequest(WidgetTester tester) async {
      updates.add(
        RequestUpdatedEvent(
          eventId: 'e1',
          v: api.RtEnvelopeV.field1,
          sentAt: now,
          data: const api.RtRequestUpdated(
            requestId: api.ObjectId('req-1'),
            status: api.RtRequestUpdatedStatus.cancelled,
            counterpart: api.RtCounterpart(
              id: api.ObjectId('u1'),
              name: 'Aman',
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    testWidgets('a request that ends keeps the open sheet and its text', (
      tester,
    ) async {
      await openSheet(tester);
      await tester.enterText(find.byType(TextField), 'Rude');

      await endRequest(tester);

      expect(find.byType(ReportSheet), findsOneWidget);
      expect(find.text('Rude'), findsOneWidget);
      await tester.tap(find.text('Spam'));
      await tester.tap(find.text('Send report'));
      await tester.pumpAndSettle();
      expect(safety.reports.single.userId, 'u1');

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('nearby'), findsOneWidget);
    });

    testWidgets('blocking ends the request first, then leaves once', (
      tester,
    ) async {
      await openSheet(tester);
      final gate = safety.gate = Completer<void>();
      await tester.tap(find.text('Block Aman'));
      await tester.pump();
      await endRequest(tester);
      expect(find.byType(ReportSheet), findsOneWidget);

      gate.complete();
      await tester.pumpAndSettle();

      expect(safety.blockCalls, ['u1']);
      expect(find.text('nearby'), findsOneWidget);
      expect(find.text('Aman is blocked.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets(
    'a request that ends under a newer one leaves the newer one open',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      void Function(Timer)? tick;
      var time = now;
      when(() => repo.getRequest('req-1'))
          .thenAnswer((_) async => Ok(_sampleIncoming()));
      final cubit = IncomingRequestCubit.forTesting(
        repo,
        realtime,
        now: () => time,
        periodicTimer: (_, callback) {
          tick = callback;
          return _FakeTimer();
        },
      );
      addTearDown(cubit.close);
      await cubit.load('req-1');
      final router = GoRouter(
        initialLocation: '/nearby',
        routes: [
          GoRoute(
            path: '/nearby',
            builder: (_, _) => const Scaffold(body: Text('nearby')),
          ),
          GoRoute(
            path: '/older',
            builder: (_, _) =>
                IncomingRequestPage(requestId: 'req-1', cubit: cubit),
          ),
          GoRoute(
            path: '/newer',
            builder: (_, _) => const Scaffold(body: Text('newer request')),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          theme: NbTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      );
      unawaited(router.push('/older'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      unawaited(router.push('/newer'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      time = now.add(const Duration(minutes: 5));
      tick!(_FakeTimer());
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(cubit.state, isA<IncomingRequestExpired>());
      expect(find.text('newer request'), findsOneWidget);

      router.pop();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('nearby'), findsOneWidget);
    },
  );

  testWidgets('the loading screen fits a phone held sideways', (tester) async {
    tester.view.physicalSize = const Size(640, 280);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    final cubit = IncomingRequestCubit.forTesting(repo, realtime);
    addTearDown(cubit.close);

    await tester.pumpWidget(wrapWithRouter(cubit));
    await tester.pump();

    expect(tester.takeException(), isNull);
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
