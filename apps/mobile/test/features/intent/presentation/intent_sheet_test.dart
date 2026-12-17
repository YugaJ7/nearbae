import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/intent/domain/intent_repository.dart';
import 'package:nearbae/features/intent/presentation/cubit/intent_sheet_cubit.dart';
import 'package:nearbae/features/intent/presentation/pages/intent_sheet.dart';
import 'package:nearbae/features/location/domain/location_fix.dart';
import 'package:nearbae/features/location/domain/location_service.dart';
import 'package:nearbae/features/location/domain/saved_location.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

class _MockIntentRepository extends Mock implements IntentRepository;

class _MockLocationService extends Mock implements LocationService;

const _freshPoint = GeoPoint(lat: 28.6331, lng: 77.4466);

LiveIntent _sampleIntent() => LiveIntent(
  id: 'intent-1',
  mode: IntentMode.needItem,
  platform: DeliveryPlatform.blinkit,
  itemName: 'Cold coffee',
  amountInr: 58,
  radiusM: RadiusM.m50,
  status: IntentStatus.active,
  renewCount: 0,
  expiresAt: DateTime.utc(2026, 12, 14, 19),
  createdAt: DateTime.utc(2026, 12, 14, 18, 30),
);

Widget _wrapSheet({
  required IntentSheetCubit cubit,
  VoidCallback? onClose,
  ValueChanged<LiveIntent>? onSubmitted,
  VoidCallback? onOpenAppSettings,
  VoidCallback? onOpenLocationSettings,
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
      body: BlocProvider<IntentSheetCubit>.value(
        value: cubit,
        child: IntentSheet(
          onClose: onClose ?? () {},
          onSubmitted: onSubmitted,
          onOpenAppSettings: onOpenAppSettings,
          onOpenLocationSettings: onOpenLocationSettings,
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue(
      const IntentDraft(
        mode: IntentMode.needItem,
        platform: DeliveryPlatform.blinkit,
        itemName: 'x',
        amountInr: 10,
        radiusM: RadiusM.m50,
        location: _freshPoint,
      ),
    );
  });

  late _MockIntentRepository repo;
  late _MockLocationService locationService;
  late IntentSheetCubit cubit;

  setUp(() {
    repo = _MockIntentRepository();
    locationService = _MockLocationService();
    cubit = IntentSheetCubit.forTesting(repo, locationService);
    when(() => locationService.currentFix())
        .thenAnswer((_) async => const LocationFixed(_freshPoint));
    when(() => repo.create(any())).thenAnswer((_) async => Ok(_sampleIntent()));
  });

  tearDown(() async {
    await cubit.close();
  });

  testWidgets('renders create form, updates cubit state and submits', (
    tester,
  ) async {
    var closed = false;
    LiveIntent? submitted;

    await tester.pumpWidget(
      _wrapSheet(
        cubit: cubit,
        onClose: () => closed = true,
        onSubmitted: (v) => submitted = v,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('What do you need?'), findsOneWidget);
    expect(find.text('Visible nearby for 30 minutes.'), findsOneWidget);
    expect(find.text('Find neighbours'), findsOneWidget);
    final submitSemantics = tester.getSemantics(
      find.bySemanticsLabel('Find neighbours'),
    );
    expect(submitSemantics.flagsCollection.isButton, isTrue);

    await tester.tap(find.bySemanticsLabel('Cancel'));
    expect(closed, isTrue);

    await tester.tap(find.text('Zepto'));
    await tester.pump();
    expect(cubit.state.platform, DeliveryPlatform.zepto);

    // Distance/radius section was removed (ADR 0031 #16); default radius stays.
    expect(find.text('100 m'), findsNothing);
    expect(cubit.state.radiusM, RadiusM.m50);

    expect(find.text('1 item'), findsOneWidget);
    expect(find.text('Estimated amount'), findsOneWidget);

    await tester.enterText(find.byType(NbUnderlineField).at(0), 'Cold coffee');
    await tester.enterText(find.byType(NbUnderlineField).at(1), '58');
    await tester.pump();

    await tester.ensureVisible(find.text('Find neighbours'));
    await tester.tap(find.text('Find neighbours'));
    await tester.pumpAndSettle();

    verify(() => repo.create(any())).called(1);
    expect(submitted, _sampleIntent());
  });

  testWidgets('shows ordering-only fields and edit toggle when editing', (
    tester,
  ) async {
    cubit.initForEdit(_sampleIntent().copyWith(mode: IntentMode.ordering));

    await tester.pumpWidget(_wrapSheet(cubit: cubit));
    await tester.pumpAndSettle();

    expect(find.text('Edit your post'), findsOneWidget);
    expect(find.text('CURRENT CART · OPTIONAL'), findsOneWidget);
    expect(find.text('FREE DELIVERY AT · OPTIONAL'), findsOneWidget);
    expect(find.text('DELIVERY FEE · OPTIONAL'), findsOneWidget);
    expect(find.text('Update my location'), findsOneWidget);
    expect(find.text('Save changes'), findsOneWidget);
  });

  testWidgets('shows inline validation errors on empty submit', (tester) async {
    await tester.pumpWidget(_wrapSheet(cubit: cubit));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Find neighbours'));
    await tester.pumpAndSettle();

    expect(
      find.text('Enter what you need (up to 60 characters).'),
      findsOneWidget,
    );
    expect(
      find.text('Enter an amount between ₹1 and ₹1,00,000.'),
      findsOneWidget,
    );
  });

  testWidgets('shows fixingLocation and submitting busy states', (
    tester,
  ) async {
    final fixCompleter = Completer<LocationFix>();
    final submitCompleter = Completer<Result<LiveIntent, AppFailure>>();
    when(() => locationService.currentFix())
        .thenAnswer((_) => fixCompleter.future);
    when(() => repo.create(any())).thenAnswer((_) => submitCompleter.future);

    cubit
      ..setItemName('Cold coffee')
      ..setAmountInr(58);

    await tester.pumpWidget(_wrapSheet(cubit: cubit));
    await tester.pump();

    unawaited(cubit.submit());
    await tester.pump();
    await tester.pump();
    expect(find.text('Getting your location…'), findsOneWidget);

    fixCompleter.complete(const LocationFixed(_freshPoint));
    await tester.pump();
    await tester.pump();
    expect(find.text('Posting…'), findsOneWidget);

    submitCompleter.complete(Ok(_sampleIntent()));
    await tester.pumpAndSettle();
  });

  testWidgets('shows saved-location fallback and calls confirmSavedLocation', (
    tester,
  ) async {
    final saved = SavedLocation(
      point: const GeoPoint(lat: 28.6, lng: 77.3),
      savedAt: DateTime.utc(2026, 12, 14),
      landmark: 'Hostel C gate',
    );
    cubit
      ..initForCreate(savedLocation: saved)
      ..setItemName('Cold coffee')
      ..setAmountInr(58);
    when(() => locationService.currentFix())
        .thenAnswer((_) async => const LocationTimeout());

    await tester.pumpWidget(_wrapSheet(cubit: cubit));
    await tester.pumpAndSettle();

    await cubit.submit();
    await tester.pumpAndSettle();

    expect(find.text('Use your saved place?'), findsOneWidget);
    expect(
      find.text('We couldn’t get a fresh GPS fix. Post using Hostel C gate?'),
      findsOneWidget,
    );

    await tester.tap(find.text('Use saved place'));
    await tester.pumpAndSettle();
    verify(() => repo.create(any())).called(1);
  });

  testWidgets('shows locationFailed and wires settings callbacks', (
    tester,
  ) async {
    var appSettingsOpened = false;
    var locSettingsOpened = false;

    cubit
      ..setItemName('Cold coffee')
      ..setAmountInr(58);

    when(() => locationService.currentFix())
        .thenAnswer((_) async => const LocationServiceOff());
    await tester.pumpWidget(
      _wrapSheet(
        cubit: cubit,
        onOpenLocationSettings: () => locSettingsOpened = true,
      ),
    );
    await cubit.submit();
    await tester.pumpAndSettle();
    expect(
      find.text('Turn on device location services and try again.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Open settings'));
    expect(locSettingsOpened, isTrue);

    when(() => locationService.currentFix())
        .thenAnswer((_) async => const LocationDeniedForever());
    await tester.pumpWidget(
      _wrapSheet(
        cubit: cubit,
        onOpenAppSettings: () => appSettingsOpened = true,
      ),
    );
    await cubit.submit();
    await tester.pumpAndSettle();
    expect(
      find.text('Location permission is off. Open settings to allow it.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Open settings'));
    expect(appSettingsOpened, isTrue);
  });

  testWidgets('shows throttled, offline, serverWaking, blocked and failure', (
    tester,
  ) async {
    cubit
      ..setItemName('Cold coffee')
      ..setAmountInr(58);
    await tester.pumpWidget(_wrapSheet(cubit: cubit));

    for (final (failure, expectedText) in [
      (
        const ApiFailure(
          statusCode: 429,
          code: 'THROTTLED',
          details: {'retryAfterS': 25},
        ),
        'Try again in 25 s',
      ),
      (
        const ApiFailure(
          statusCode: 429,
          code: 'THROTTLED',
          details: {'retryAfterS': 120},
        ),
        'Try again in 2 min',
      ),
      (const NetworkFailure(), 'No internet connection.'),
      (
        const ServerUnavailableFailure(),
        'Nearbae is waking up. This can take up to a minute.',
      ),
      (
        const ApiFailure(statusCode: 409, code: 'INTENT_ALREADY_ACTIVE'),
        'You already have an active post.',
      ),
      (
        const ApiFailure(statusCode: 409, code: 'INTENT_NOT_ACTIVE'),
        'This post is no longer active.',
      ),
      (
        const ApiFailure(statusCode: 409, code: 'ALREADY_IN_GROUP'),
        'You’re already in an active group.',
      ),
      (
        const ApiFailure(statusCode: 403, code: 'LEGAL_ACCEPTANCE_REQUIRED'),
        'Please accept the Terms and Privacy Policy to continue.',
      ),
      (
        const ApiFailure(statusCode: 403, code: 'ONBOARDING_INCOMPLETE'),
        'Finish setting up your profile first.',
      ),
      (const UnknownFailure(), 'Something went wrong. Please try again.'),
    ]) {
      when(() => repo.create(any())).thenAnswer((_) async => Err(failure));
      await cubit.submit();
      await tester.pump();
      final bannerFinder = find.text(expectedText);
      expect(bannerFinder, findsOneWidget);
      // Banner is pinned above the submit button without scrolling.
      final bannerRect = tester.getRect(bannerFinder);
      final buttonRect = tester.getRect(find.text('Find neighbours'));
      expect(bannerRect.bottom, lessThanOrEqualTo(buttonRect.top));
    }
  });

  testWidgets('fires onSubmitted when edit succeeds', (tester) async {
    final updated = _sampleIntent().copyWith(itemName: 'Iced latte');
    when(() => repo.update(any(), any())).thenAnswer((_) async => Ok(updated));

    cubit.initForEdit(_sampleIntent());
    LiveIntent? submitted;

    await tester.pumpWidget(
      _wrapSheet(cubit: cubit, onSubmitted: (v) => submitted = v),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    verify(() => repo.update(updated.id, any())).called(1);
    expect(submitted, updated);
  });
}
