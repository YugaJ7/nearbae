import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae/features/location/domain/location_fix.dart';
import 'package:nearbae/features/location/domain/location_service.dart';
import 'package:nearbae/features/location/domain/saved_location.dart';
import 'package:nearbae/features/location/presentation/cubit/location_cubit.dart';
import 'package:nearbae/features/location/presentation/pages/location_off_view.dart';
import 'package:nearbae/features/location/presentation/pages/set_location_page.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

class _MockStorage extends Mock implements Storage;

class _MockLocationService extends Mock implements LocationService;

const _testPoint = GeoPoint(lat: 12.9716, lng: 77.5946);
final _testSaved = SavedLocation(
  point: _testPoint,
  landmark: 'Hostel C',
  savedAt: DateTime.utc(2026, 12, 14),
);

Widget _wrapPage({
  required LocationCubit cubit,
  VoidCallback? onSaved,
  VoidCallback? onBack,
  VoidCallback? onSkip,
  ThemeData? theme,
  TextScaler? textScaler,
}) {
  return MaterialApp(
    theme: theme ?? NbTheme.light(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) {
      final data = MediaQuery.of(context)
          .copyWith(disableAnimations: true, textScaler: textScaler);
      return MediaQuery(data: data, child: child!);
    },
    home: BlocProvider<LocationCubit>.value(
      value: cubit,
      child: SetLocationPage(
        onSaved: onSaved ?? () {},
        onBack: onBack,
        onSkip: onSkip,
      ),
    ),
  );
}

void main() {
  late Storage storage;
  late _MockLocationService locationService;
  late LocationCubit cubit;

  setUp(() {
    storage = _MockStorage();
    locationService = _MockLocationService();
    when(() => storage.read(any())).thenReturn(null);
    when(() => storage.write(any(), any<dynamic>())).thenAnswer((_) async {});
    when(() => storage.delete(any())).thenAnswer((_) async {});
    when(() => storage.clear()).thenAnswer((_) async {});
    HydratedBloc.storage = storage;

    when(() => locationService.openLocationSettings())
        .thenAnswer((_) async => true);
    when(() => locationService.openAppSettings()).thenAnswer((_) async => true);

    cubit = LocationCubit(locationService);
  });

  tearDown(() async {
    await cubit.close();
    HydratedBloc.storage = null;
  });

  testWidgets(
    'renders idle state with map card, landmark input, and privacy note',
    (tester) async {
      await tester.pumpWidget(_wrapPage(cubit: cubit));
      await tester.pumpAndSettle();

      expect(find.text('Your location'), findsOneWidget);
      expect(find.text('Where are you ordering from?'), findsOneWidget);
      expect(
        find.text('Set a location once to find neighbours nearby.'),
        findsOneWidget,
      );
      expect(find.byType(NbMapCard), findsOneWidget);
      expect(
        tester.widget<NbMapCard>(find.byType(NbMapCard)).icon,
        NbIcons.pin,
      );
      expect(find.text('Nearby landmark'), findsOneWidget);
      final input = tester.widget<NbInput>(find.byType(NbInput));
      expect(input.leadingIcon, NbIcons.pin);
      expect(input.isEnabled, isTrue);
      expect(find.byType(NbPrivacyNote), findsOneWidget);
      expect(find.text('Use this location'), findsOneWidget);
      expect(find.byType(NbIconButton), findsNothing);
      expect(find.textContaining('12.97'), findsNothing);
      expect(find.textContaining('77.59'), findsNothing);
    },
  );

  testWidgets('typing in landmark updates cubit landmark', (tester) async {
    await tester.pumpWidget(_wrapPage(cubit: cubit));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(NbInput), 'Main gate');
    await tester.pump();

    expect(cubit.state.landmark, 'Main gate');
  });

  testWidgets('Use this location fixes, saves, and calls onSaved once', (
    tester,
  ) async {
    when(() => locationService.currentFix())
        .thenAnswer((_) async => const LocationFixed(_testPoint));
    var savedCount = 0;

    await tester.pumpWidget(
      _wrapPage(cubit: cubit, onSaved: () => savedCount++),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(NbInput), 'Hostel C');
    await tester.tap(find.text('Use this location'));
    await tester.pumpAndSettle();

    verify(() => locationService.currentFix()).called(1);
    expect(cubit.hasLocation, isTrue);
    expect(cubit.state.savedLocation?.landmark, 'Hostel C');
    expect(savedCount, 1);
    expect(find.textContaining('12.97'), findsNothing);
    expect(find.textContaining('77.59'), findsNothing);
  });

  testWidgets(
    'fixing state shows disabled Locating… button and disables input',
    (tester) async {
      final gate = Completer<LocationFix>();
      when(() => locationService.currentFix()).thenAnswer((_) => gate.future);

      await tester.pumpWidget(_wrapPage(cubit: cubit, onBack: () {}));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Use this location'));
      await tester.pump();

      expect(find.text('Locating…'), findsOneWidget);
      final button = tester.widget<NbButton>(find.byType(NbButton));
      expect(button.onPressed, isNull);
      final input = tester.widget<NbInput>(find.byType(NbInput));
      expect(input.isEnabled, isFalse);

      await tester.tap(find.byType(NbButton));
      await tester.pump();
      verify(() => locationService.currentFix()).called(1);

      gate.complete(const LocationTimeout());
      await tester.pumpAndSettle();
    },
  );

  testWidgets('initial saved state does not immediately call onSaved', (
    tester,
  ) async {
    var savedCount = 0;
    cubit.emit(
      LocationState(
        savedLocation: _testSaved,
        landmark: 'Hostel C',
        status: LocationStatus.saved(_testSaved),
      ),
    );

    await tester.pumpWidget(
      _wrapPage(cubit: cubit, onSaved: () => savedCount++),
    );
    await tester.pumpAndSettle();

    expect(savedCount, 0);
    expect(find.text('Use this location'), findsOneWidget);
  });

  testWidgets('serviceOff shows LocationOffView with Turn on location', (
    tester,
  ) async {
    cubit.emit(const LocationState(status: LocationStatus.serviceOff()));

    await tester.pumpWidget(_wrapPage(cubit: cubit));
    await tester.pumpAndSettle();

    expect(find.byType(LocationOffView), findsOneWidget);
    expect(find.text('Location is off'), findsOneWidget);
    expect(
      find.text('Turn on location to find circles and neighbours near you.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Turn on location'));
    await tester.pump();

    verify(() => locationService.openLocationSettings()).called(1);
  });

  testWidgets('deniedForever shows LocationOffView with Open settings', (
    tester,
  ) async {
    cubit.emit(const LocationState(status: LocationStatus.deniedForever()));

    await tester.pumpWidget(_wrapPage(cubit: cubit));
    await tester.pumpAndSettle();

    expect(find.byType(LocationOffView), findsOneWidget);
    expect(find.text('Location is off'), findsOneWidget);
    await tester.tap(find.text('Open settings'));
    await tester.pump();

    verify(() => locationService.openAppSettings()).called(1);
  });

  testWidgets('denied shows LocationOffView with Try again', (tester) async {
    when(() => locationService.currentFix())
        .thenAnswer((_) async => const LocationDenied());
    cubit.emit(const LocationState(status: LocationStatus.denied()));

    await tester.pumpWidget(_wrapPage(cubit: cubit));
    await tester.pumpAndSettle();

    expect(find.byType(LocationOffView), findsOneWidget);
    expect(find.text('Location is off'), findsOneWidget);
    expect(
      find.text(
        'Nearbae uses your location to find nearby circles and neighbours '
        'while you search.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    verify(() => locationService.currentFix()).called(1);
  });

  testWidgets('timeout shows LocationOffView with timeout copy and Try again', (
    tester,
  ) async {
    when(() => locationService.currentFix())
        .thenAnswer((_) async => const LocationTimeout());
    cubit.emit(const LocationState(status: LocationStatus.timeout()));

    await tester.pumpWidget(_wrapPage(cubit: cubit));
    await tester.pumpAndSettle();

    expect(find.byType(LocationOffView), findsOneWidget);
    expect(find.text('Location is off'), findsOneWidget);
    expect(
      find.text('Couldn’t get your location in time. Please try again.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    verify(() => locationService.currentFix()).called(1);
  });

  testWidgets('shows 48px back button when onBack is provided', (tester) async {
    var backCount = 0;
    await tester.pumpWidget(_wrapPage(cubit: cubit, onBack: () => backCount++));
    await tester.pumpAndSettle();

    final backButton = find.byType(NbIconButton);
    expect(backButton, findsOneWidget);
    final size = tester.getSize(backButton);
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
    expect(find.bySemanticsLabel('Back'), findsOneWidget);

    await tester.tap(backButton);
    await tester.pump();
    expect(backCount, 1);
  });

  testWidgets('does not overflow at 360x640 with 1.3x text scale', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _wrapPage(
        cubit: cubit,
        onBack: () {},
        textScaler: const TextScaler.linear(1.3),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    cubit.emit(const LocationState(status: LocationStatus.timeout()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('builds cleanly in light and dark themes', (tester) async {
    await tester.pumpWidget(_wrapPage(cubit: cubit, theme: NbTheme.light()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(_wrapPage(cubit: cubit, theme: NbTheme.dark()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('LocationOffView hides Skip when onSkip is null and shows '
      '48px Skip button for every off state when provided', (tester) async {
    const offStatuses = <LocationStatus>[
      LocationStatus.serviceOff(),
      LocationStatus.denied(),
      LocationStatus.deniedForever(),
      LocationStatus.timeout(),
    ];

    for (final status in offStatuses) {
      cubit.emit(LocationState(status: status));
      await tester.pumpWidget(_wrapPage(cubit: cubit));
      await tester.pumpAndSettle();
      expect(find.text('Skip for now'), findsNothing);

      var skipCount = 0;
      await tester.pumpWidget(
        _wrapPage(cubit: cubit, onSkip: () => skipCount++),
      );
      await tester.pumpAndSettle();

      final skipFinder = find.text('Skip for now');
      expect(skipFinder, findsOneWidget);
      final skipButton = find.ancestor(
        of: skipFinder,
        matching: find.byType(NbButton),
      );
      expect(tester.getSize(skipButton).height, greaterThanOrEqualTo(48));

      await tester.tap(skipFinder);
      await tester.pump();
      expect(skipCount, 1);
    }
  });
}
