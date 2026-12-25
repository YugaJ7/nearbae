import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/app/theme/theme_cubit.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/core/realtime/realtime_events.dart' hide IntentStatus;
import 'package:nearbae/features/auth/domain/auth_account.dart';
import 'package:nearbae/features/auth/domain/auth_repository.dart';
import 'package:nearbae/features/home/presentation/pages/home_page.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/intent/domain/intent_repository.dart';
import 'package:nearbae/features/intent/presentation/cubit/live_intent_cubit.dart';
import 'package:nearbae/features/session/domain/session_repository.dart';
import 'package:nearbae/features/session/presentation/bloc/session_bloc.dart';
import 'package:nearbae/features/session/presentation/bloc/session_event.dart';

import '../helpers/golden_app.dart';
import '../helpers/session_harness.dart';

class _GoldenStorage extends Mock implements Storage;

class _GoldenAuthRepo extends Mock implements AuthRepository;

class _GoldenSessionRepo extends Mock implements SessionRepository;

class _GoldenIntentRepo extends Mock implements IntentRepository;

class _GoldenRealtimeClient extends Mock implements RealtimeClient;

void _noop() {}
void _noopIntent(LiveIntent _) {}

final _now = DateTime.utc(2026, 12, 14, 18, 30);
final _eveningClock = DateTime(2026, 12, 17, 19);
DateTime _fixedClock() => _eveningClock;

LiveIntent _sampleIntent() => LiveIntent(
  id: 'intent-1',
  platform: DeliveryPlatform.blinkit,
  cartValueInr: 140,
  freeDeliveryGapInr: 59,
  radiusM: RadiusM.m50,
  status: IntentStatus.active,
  renewCount: 0,
  expiresAt: _now.add(const Duration(minutes: 24)),
  createdAt: _now,
);

Widget _buildHome({required bool withLiveStrip, SessionHarness? session}) {
  final storage = _GoldenStorage();
  when(() => storage.read(any())).thenReturn(null);
  when(() => storage.write(any(), any<dynamic>())).thenAnswer((_) async {});
  when(() => storage.delete(any())).thenAnswer((_) async {});
  when(storage.clear).thenAnswer((_) async {});
  HydratedBloc.storage = storage;

  final authRepo = _GoldenAuthRepo();
  final sessionRepo = _GoldenSessionRepo();
  final intentRepo = _GoldenIntentRepo();
  final realtime = _GoldenRealtimeClient();

  when(authRepo.accountChanges)
      .thenAnswer((_) => const Stream<AuthAccount?>.empty());
  when(() => authRepo.currentAccount).thenReturn(null);
  when(() => realtime.intentUpdated)
      .thenAnswer((_) => const Stream<IntentUpdatedEvent>.empty());

  return MultiBlocProvider(
    providers: [
      BlocProvider<ThemeCubit>(create: (_) => ThemeCubit()),
      BlocProvider<SessionBloc>(
        create: (_) =>
            session?.bloc ??
            (SessionBloc(
              authRepository: authRepo,
              sessionRepository: sessionRepo,
            )..add(const SessionStarted())),
      ),
      BlocProvider<LiveIntentCubit>(
        create: (_) {
          final cubit = LiveIntentCubit.forTesting(
            intentRepo,
            realtime,
            now: () => _now,
          );
          if (withLiveStrip) {
            cubit.setIntent(_sampleIntent());
          }
          return cubit;
        },
      ),
    ],
    child: const HomePage(
      onStartSearching: _noop,
      onOpenNearby: _noop,
      onEditIntent: _noopIntent,
      clock: _fixedClock,
    ),
  );
}

void main() {
  storeScreenshot(
    '1_home',
    builder: () {
      final session = SessionHarness();
      unawaited(session.start());
      return _buildHome(withLiveStrip: false, session: session);
    },
    // Lets the session start, then the figure appear.
    pumpBeforeTest: (tester) async {
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('₹240'), findsOneWidget);
    },
  );

  keyScreenTest(
    'Home',
    fileName: 'sizes_home',
    builder: () => _buildHome(withLiveStrip: true),
  );

  mobileScreenGoldenTest(
    'home screen without and with live strip',
    fileName: 'home_screens',
    scenarios: {
      'no strip': () => _buildHome(withLiveStrip: false),
      'with strip': () => _buildHome(withLiveStrip: true),
    },
  );
}
