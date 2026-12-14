import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/circles/domain/circle.dart';
import 'package:nearbae/features/circles/domain/circles_repository.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae/features/circles/presentation/cubit/request_circle_cubit.dart';
import 'package:nearbae/features/circles/presentation/pages/request_circle_page.dart';
import 'package:nearbae/features/location/domain/location_fix.dart';
import 'package:nearbae/features/location/domain/location_service.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

class _MockCirclesRepository extends Mock implements CirclesRepository;

class _MockLocationService extends Mock implements LocationService;

const _myCircle = MyCircle(
  circle: Circle(
    id: 'c1',
    name: 'Sunrise PG',
    type: CircleType.pg,
    city: 'Noida',
    womenOnly: false,
    memberCount: 1,
    isMember: true,
  ),
  role: CircleRole.admin,
  verifiedBy: CircleVerifiedBy.admin,
  inviteCode: '7KQ2M9XR',
);

Widget _wrap({
  required RequestCircleCubit cubit,
  bool canCreateWomenOnly = false,
  ValueChanged<MyCircle>? onCreated,
  VoidCallback? onBack,
  ThemeData? theme,
  TextScaler? textScaler,
}) {
  return MaterialApp(
    theme: theme ?? NbTheme.light(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(disableAnimations: true, textScaler: textScaler),
      child: child!,
    ),
    home: BlocProvider<RequestCircleCubit>.value(
      value: cubit,
      child: RequestCirclePage(
        canCreateWomenOnly: canCreateWomenOnly,
        onCreated: onCreated ?? (_) {},
        onBack: onBack ?? () {},
      ),
    ),
  );
}

void main() {
  late _MockCirclesRepository repo;
  late _MockLocationService location;
  late RequestCircleCubit cubit;

  setUpAll(() {
    registerFallbackValue(
      NewCircle(
        name: 'A',
        type: CircleType.hostel,
        city: 'Noida',
        womenOnly: false,
        point: GeoPoint.rounded(28.6, 77.3),
      ),
    );
  });

  setUp(() {
    repo = _MockCirclesRepository();
    location = _MockLocationService();
    cubit = RequestCircleCubit(repo, location);
  });

  tearDown(() async {
    await cubit.close();
  });

  testWidgets('renders form fields and hides women-only toggle when false', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(cubit: cubit));
    await tester.pumpAndSettle();

    expect(find.text('Can’t find your circle?'), findsOneWidget);
    expect(find.text('Circle name'), findsOneWidget);
    expect(find.text('City'), findsOneWidget);
    expect(find.text('Landmark · Optional'), findsOneWidget);
    expect(find.text('Use current location'), findsOneWidget);
    expect(find.text('Women-only circle'), findsNothing);
    expect(find.byType(NbMapCard), findsOneWidget);
    expect(
      tester.getSize(find.byType(NbMapCard)).height,
      NbSizes.mapCardCompactHeight,
    );
  });

  testWidgets('shows women-only toggle when canCreateWomenOnly is true', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(cubit: cubit, canCreateWomenOnly: true));
    await tester.pumpAndSettle();

    expect(find.text('Women-only circle'), findsOneWidget);
    await tester.ensureVisible(find.text('Off'));
    await tester.tap(find.text('Off'));
    await tester.pumpAndSettle();

    expect(find.text('On'), findsOneWidget);
  });

  testWidgets('shows location timeout error when location fix times out', (
    tester,
  ) async {
    when(() => location.currentFix())
        .thenAnswer((_) async => const LocationTimeout());

    await tester.pumpWidget(_wrap(cubit: cubit));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Use current location'));
    await tester.tap(find.text('Use current location'));
    await tester.pumpAndSettle();

    expect(
      find.text('Couldn’t get your location in time. Please try again.'),
      findsOneWidget,
    );
  });

  testWidgets('shows throttled failure message on submit', (tester) async {
    when(() => location.currentFix())
        .thenAnswer((_) async => LocationFixed(GeoPoint.rounded(28.6, 77.3)));
    when(() => repo.create(any())).thenAnswer(
      (_) async => const Err(ApiFailure(code: 'THROTTLED', statusCode: 429)),
    );

    await tester.pumpWidget(_wrap(cubit: cubit));
    await tester.pumpAndSettle();

    final inputs = find.byType(NbInput);
    await tester.enterText(inputs.at(0), 'Sunrise PG');
    await tester.enterText(inputs.at(1), 'Noida');
    await tester.ensureVisible(find.text('Use current location'));
    await tester.tap(find.text('Use current location'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create circle'));
    await tester.pumpAndSettle();

    expect(find.text('Too many tries. Try again later.'), findsOneWidget);
  });

  testWidgets('submits valid form and calls onCreated', (tester) async {
    MyCircle? created;
    when(() => location.currentFix())
        .thenAnswer((_) async => LocationFixed(GeoPoint.rounded(28.6, 77.3)));
    when(() => repo.create(any())).thenAnswer((_) async => const Ok(_myCircle));

    await tester.pumpWidget(_wrap(cubit: cubit, onCreated: (c) => created = c));
    await tester.pumpAndSettle();

    final inputs = find.byType(NbInput);
    await tester.enterText(inputs.at(0), 'Sunrise PG');
    await tester.enterText(inputs.at(1), 'Noida');
    await tester.ensureVisible(find.text('Use current location'));
    await tester.tap(find.text('Use current location'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create circle'));
    await tester.pumpAndSettle();

    expect(created, _myCircle);
  });
}
