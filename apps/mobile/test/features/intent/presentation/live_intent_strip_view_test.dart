import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/core/realtime/realtime_events.dart' hide IntentStatus;
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/intent/domain/intent_repository.dart';
import 'package:nearbae/features/intent/presentation/cubit/live_intent_cubit.dart';
import 'package:nearbae/features/intent/presentation/widgets/live_intent_strip_view.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;
import 'package:nearbae_design_system/nearbae_design_system.dart';

class _MockIntentRepository extends Mock implements IntentRepository;

class _MockRealtimeClient extends Mock implements RealtimeClient;

final _now = DateTime.utc(2026, 12, 14, 18, 30);

LiveIntent _sampleIntent({DateTime? expiresAt}) => LiveIntent(
  id: '507f1f77bcf86cd799439011',
  mode: IntentMode.needItem,
  platform: DeliveryPlatform.blinkit,
  itemName: 'Cold coffee',
  amountInr: 58,
  radiusM: RadiusM.m50,
  status: IntentStatus.active,
  renewCount: 0,
  expiresAt: expiresAt ?? _now.add(const Duration(minutes: 24)),
  createdAt: _now,
);

Widget _wrapStrip({
  required LiveIntentCubit cubit,
  ValueChanged<LiveIntent>? onEdit,
}) {
  return MaterialApp(
    theme: NbTheme.light(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: child!,
    ),
    home: Scaffold(
      body: BlocProvider<LiveIntentCubit>.value(
        value: cubit,
        child: LiveIntentStripView(onEdit: onEdit ?? (_) {}),
      ),
    ),
  );
}

void main() {
  late _MockIntentRepository repo;
  late _MockRealtimeClient realtime;
  late StreamController<IntentUpdatedEvent> intentEvents;
  late LiveIntentCubit cubit;

  setUp(() {
    repo = _MockIntentRepository();
    realtime = _MockRealtimeClient();
    intentEvents = StreamController<IntentUpdatedEvent>.broadcast();
    when(() => realtime.intentUpdated).thenAnswer((_) => intentEvents.stream);
    when(() => repo.current()).thenAnswer((_) async => const Ok(null));
    when(() => repo.stop(any())).thenAnswer((_) async => const Ok(null));
    when(() => repo.renew(any())).thenAnswer((_) async => Ok(_sampleIntent()));

    cubit = LiveIntentCubit.forTesting(
      repo,
      realtime,
      now: () => _now,
      periodicTimer: (_, _) => Timer(Duration.zero, () {}),
    );
  });

  tearDown(() async {
    await cubit.close();
    await intentEvents.close();
  });

  testWidgets('renders nothing when state is not LiveIntentActive', (
    tester,
  ) async {
    await cubit.load();
    await tester.pumpWidget(_wrapStrip(cubit: cubit));
    expect(find.byType(NbLiveIntentStrip), findsNothing);
  });

  testWidgets('renders active strip, triggers onEdit and confirms stop', (
    tester,
  ) async {
    final intent = _sampleIntent();
    cubit.setIntent(intent);
    LiveIntent? edited;

    await tester.pumpWidget(
      _wrapStrip(cubit: cubit, onEdit: (v) => edited = v),
    );
    await tester.pumpAndSettle();

    expect(find.text('You need Cold coffee · ₹58'), findsOneWidget);
    expect(find.text('Blinkit · Live for 24 more min'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('Live for 24 more min')),
      findsAtLeastNWidgets(1),
    );
    expect(find.bySemanticsLabel('Edit'), findsOneWidget);
    expect(find.bySemanticsLabel('Stop'), findsOneWidget);

    await tester.tap(find.text('Edit'));
    expect(edited, intent);

    await tester.tap(find.text('Stop'));
    await tester.pumpAndSettle();
    expect(find.text('Stop searching?'), findsOneWidget);

    await tester.tap(find.text('Stop post'));
    await tester.pumpAndSettle();
    verify(() => repo.stop(intent.id)).called(1);
  });

  testWidgets('shows Renew button when expiring event arrives', (tester) async {
    final intent = _sampleIntent(
      expiresAt: _now.add(const Duration(minutes: 4)),
    );
    cubit.setIntent(intent);

    await tester.pumpWidget(_wrapStrip(cubit: cubit));
    await tester.pumpAndSettle();

    intentEvents.add(
      IntentUpdatedEvent(
        eventId: 'evt-1',
        v: api.RtEnvelopeV.field1,
        sentAt: _now,
        data: api.RtIntentUpdated(
          op: const api.RtIntentUpdatedOpKnown(
            api.RtIntentUpdatedOpValue.expiring,
          ),
          intentId: api.ObjectId(intent.id),
          status: api.IntentStatus.active,
          expiresAt: intent.expiresAt,
          minutesLeft: 4,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Blinkit · Expiring in 4 min'), findsOneWidget);
    await tester.tap(find.text('Renew'));
    await tester.pumpAndSettle();
    verify(() => repo.renew(intent.id)).called(1);
  });

  testWidgets('shows snackbar for actionFailure while keeping strip visible', (
    tester,
  ) async {
    final intent = _sampleIntent();
    cubit.setIntent(intent);
    when(() => repo.stop(any()))
        .thenAnswer((_) async => const Err(NetworkFailure()));

    await tester.pumpWidget(_wrapStrip(cubit: cubit));
    await tester.pumpAndSettle();

    await cubit.stop();
    await tester.pump();
    await tester.pump();

    expect(find.byType(NbLiveIntentStrip), findsOneWidget);
    expect(find.text('No internet connection.'), findsOneWidget);
  });
}
