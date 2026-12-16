import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/core/realtime/realtime_events.dart'
    hide IntentStatus, NearbyPerson;
import 'package:nearbae/features/auth/presentation/pages/check_email_page.dart';
import 'package:nearbae/features/auth/presentation/pages/email_entry_page.dart';
import 'package:nearbae/features/auth/presentation/pages/link_confirm_email_page.dart';
import 'package:nearbae/features/auth/presentation/pages/link_invalid_page.dart';
import 'package:nearbae/features/auth/presentation/pages/sign_in_page.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/intent/domain/intent_repository.dart';
import 'package:nearbae/features/intent/presentation/cubit/intent_sheet_cubit.dart';
import 'package:nearbae/features/intent/presentation/cubit/live_intent_cubit.dart';
import 'package:nearbae/features/intent/presentation/pages/intent_sheet.dart';
import 'package:nearbae/features/legal/domain/legal_document.dart';
import 'package:nearbae/features/legal/presentation/pages/legal_acceptance_page.dart';
import 'package:nearbae/features/location/domain/location_service.dart';
import 'package:nearbae/features/nearby/domain/nearby_person.dart';
import 'package:nearbae/features/nearby/domain/nearby_repository.dart';
import 'package:nearbae/features/nearby/presentation/bloc/nearby_bloc.dart';
import 'package:nearbae/features/nearby/presentation/pages/nearby_page.dart';
import 'package:nearbae/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:nearbae/features/onboarding/presentation/pages/splash_page.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';
import 'package:nearbae/features/profile/presentation/pages/profile_setup_page.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden_app.dart';

class _A11yIntentRepo extends Mock implements IntentRepository;

class _A11yLocationService extends Mock implements LocationService;

class _A11yNearbyRepo extends Mock implements NearbyRepository;

class _A11yRealtimeClient extends Mock implements RealtimeClient;

void _noop() {}
void _noopString(String _) {}
void _noopDoc(LegalDocument _) {}
void _noopDraft(ProfileDraft _) {}
void _noopIntent(LiveIntent _) {}
void _noopPerson(NearbyPerson _) {}

final _now = DateTime.utc(2026, 12, 14, 18, 30);

Widget _a11yIntentSheet() {
  final cubit =
      IntentSheetCubit.forTesting(_A11yIntentRepo(), _A11yLocationService())
        ..initForEdit(
          LiveIntent(
            id: 'intent-1',
            mode: IntentMode.ordering,
            platform: DeliveryPlatform.blinkit,
            itemName: 'Cold coffee',
            amountInr: 58,
            radiusM: RadiusM.m50,
            status: IntentStatus.active,
            renewCount: 0,
            expiresAt: _now.add(const Duration(minutes: 24)),
            createdAt: _now,
          ),
        );
  return Scaffold(
    body: BlocProvider<IntentSheetCubit>.value(
      value: cubit,
      child: const IntentSheet(onClose: _noop),
    ),
  );
}

Widget _a11yNearbyPage({
  required List<NearbyPerson> people,
  IntentStatus intentStatus = IntentStatus.active,
}) {
  final nearbyRepo = _A11yNearbyRepo();
  final intentRepo = _A11yIntentRepo();
  final realtime = _A11yRealtimeClient();

  when(() => realtime.nearbyChanged)
      .thenAnswer((_) => const Stream<NearbyChangedEvent>.empty());
  when(() => realtime.intentUpdated)
      .thenAnswer((_) => const Stream<IntentUpdatedEvent>.empty());
  when(() => realtime.onConnected)
      .thenAnswer((_) => const Stream<void>.empty());
  when(() => realtime.connectionState)
      .thenAnswer((_) => const Stream<RealtimeConnectionState>.empty());
  when(() => realtime.currentState)
      .thenReturn(RealtimeConnectionState.connected);
  when(
    () => nearbyRepo.list(
      radiusM: any(named: 'radiusM'),
      at: any(named: 'at'),
    ),
  ).thenAnswer((_) async => Ok(people));

  final nearbyBloc = NearbyBloc.forTesting(
    nearbyRepo,
    intentRepo,
    realtime,
    oneShotTimer: (_, _) => Timer(Duration.zero, () {}),
    periodicTimer: (_, _) => Timer(Duration.zero, () {}),
  )..add(const NearbyEvent.started(intentId: 'intent-1'));

  final liveCubit =
      LiveIntentCubit.forTesting(
        intentRepo,
        realtime,
        now: () => _now,
        periodicTimer: (_, _) => Timer(Duration.zero, () {}),
      )..setIntent(
        LiveIntent(
          id: 'intent-1',
          mode: IntentMode.needItem,
          platform: DeliveryPlatform.blinkit,
          itemName: 'Cold coffee',
          amountInr: 58,
          radiusM: RadiusM.m50,
          status: intentStatus,
          renewCount: 0,
          expiresAt: _now.add(const Duration(minutes: 24)),
          createdAt: _now,
        ),
      );

  return MultiBlocProvider(
    providers: [
      BlocProvider<NearbyBloc>.value(value: nearbyBloc),
      BlocProvider<LiveIntentCubit>.value(value: liveCubit),
    ],
    child: const NearbyPage(
      onPersonTap: _noopPerson,
      onCreateIntent: _noop,
      onEditIntent: _noopIntent,
      onPostAgain: _noopIntent,
      onWaitInBackground: _noop,
    ),
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue(const GeoPoint(lat: 0, lng: 0));
  });

  final pages = <(String, Widget Function(), bool)>[
    (
      'SignInPage',
      () => const SignInPage(onGoogle: _noop, onEmail: _noop),
      true,
    ),
    ('EmailEntryPage', () => const EmailEntryPage(onSubmit: _noopString), true),
    (
      'CheckEmailPage',
      () => const CheckEmailPage(
        email: 'asha@nearbae.in',
        onOpenMail: _noop,
        onResend: _noop,
        onChangeEmail: _noop,
      ),
      true,
    ),
    (
      'LinkInvalidPage',
      () => const LinkInvalidPage(onSendNewLink: _noop),
      true,
    ),
    (
      'LinkConfirmEmailPage',
      () => const LinkConfirmEmailPage(onSubmit: _noopString),
      true,
    ),
    (
      'LegalAcceptancePage',
      () => const LegalAcceptancePage(
        onAccepted: _noop,
        onOpenDocument: _noopDoc,
      ),
      true,
    ),
    (
      'ProfileSetupPage',
      () => const ProfileSetupPage(onSubmit: _noopDraft),
      true,
    ),
    ('SplashPage', () => const SplashPage(onGetStarted: _noop), false),
    ('OnboardingPage', () => const OnboardingPage(onFinished: _noop), true),
    ('IntentSheet', _a11yIntentSheet, true),
    (
      'NearbyPage (loaded)',
      () => _a11yNearbyPage(
        people: [
          NearbyPerson(
            intentId: 'p1',
            userId: 'u1',
            firstName: 'Riya M.',
            mode: IntentMode.ordering,
            platform: DeliveryPlatform.blinkit,
            samePlatform: true,
            itemName: 'Milk & bread',
            amountInr: 95,
            distanceM: 28,
            ratingUp: 5,
            ratingDown: 0,
            freeDeliveryGapInr: 39,
            createdAt: _now,
            expiresAt: _now.add(const Duration(minutes: 30)),
          ),
        ],
      ),
      true,
    ),
    ('NearbyPage (scanning)', () => _a11yNearbyPage(people: const []), true),
    (
      'NearbyPage (expired)',
      () =>
          _a11yNearbyPage(people: const [], intentStatus: IntentStatus.expired),
      true,
    ),
  ];

  group('Phase 2 pages overflow at 360x640 with 1.3x text scale', () {
    for (final (name, builder, settle) in pages) {
      for (final (themeName, theme) in [
        ('light', NbTheme.light()),
        ('dark', NbTheme.dark()),
      ]) {
        testWidgets('$name ($themeName)', (tester) async {
          tester.view.physicalSize = const Size(360, 640);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          await tester.pumpWidget(
            GoldenScreenApp(
              theme: theme,
              textScaler: const TextScaler.linear(1.3),
              child: builder(),
            ),
          );
          if (settle) {
            await tester.pumpAndSettle();
          } else {
            await tester.pump();
          }

          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
