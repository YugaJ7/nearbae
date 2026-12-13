import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/circles/domain/circle.dart';
import 'package:nearbae/features/circles/domain/circles_repository.dart';
import 'package:nearbae/features/circles/presentation/cubit/women_only_cubit.dart';
import 'package:nearbae/features/circles/presentation/pages/women_only_circle_page.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';
import 'package:nearbae/features/settings/domain/settings_repository.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

class _MockCirclesRepository extends Mock implements CirclesRepository;

class _MockSettingsRepository extends Mock implements SettingsRepository;

const _womenCircle = Circle(
  id: 'w1',
  name: 'Lotus Hostel',
  type: CircleType.hostel,
  city: 'Noida',
  womenOnly: true,
  memberCount: 18,
  isMember: false,
);

const _myWomenCircle = MyCircle(
  circle: _womenCircle,
  role: CircleRole.member,
  verifiedBy: CircleVerifiedBy.code,
);

Widget _wrap({
  required WomenOnlyCubit cubit,
  ValueChanged<MyCircle>? onJoined,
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
    home: BlocProvider<WomenOnlyCubit>.value(
      value: cubit,
      child: WomenOnlyCirclePage(
        onJoined: onJoined ?? (_) {},
        onBack: onBack ?? () {},
      ),
    ),
  );
}

void main() {
  late _MockCirclesRepository circlesRepo;
  late _MockSettingsRepository settingsRepo;

  setUp(() {
    circlesRepo = _MockCirclesRepository();
    settingsRepo = _MockSettingsRepository();
  });

  testWidgets('disables controls and shows eligibility note when not allowed', (
    tester,
  ) async {
    final cubit = WomenOnlyCubit(
      settingsRepo,
      circlesRepo,
      gender: ProfileGender.male,
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(_wrap(cubit: cubit));
    await tester.pumpAndSettle();

    expect(
      find.text('Only available when your profile gender is Woman.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Off'));
    verifyNever(() => settingsRepo.setWomenOnlyRadar(any()));
  });

  testWidgets('toggles radar when eligible', (tester) async {
    when(() => settingsRepo.setWomenOnlyRadar(false))
        .thenAnswer((_) async => const Ok(false));

    final cubit = WomenOnlyCubit(
      settingsRepo,
      circlesRepo,
      gender: ProfileGender.female,
      initialRadar: true,
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(_wrap(cubit: cubit));
    await tester.pumpAndSettle();

    await tester.tap(find.text('On'));
    await tester.pumpAndSettle();

    verify(() => settingsRepo.setWomenOnlyRadar(false)).called(1);
    expect(find.text('Off'), findsOneWidget);
  });

  testWidgets('shows radar failure message', (tester) async {
    when(() => settingsRepo.setWomenOnlyRadar(true))
        .thenAnswer((_) async => const Err(NetworkFailure()));

    final cubit = WomenOnlyCubit(
      settingsRepo,
      circlesRepo,
      gender: ProfileGender.female,
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(_wrap(cubit: cubit));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Off'));
    await tester.pumpAndSettle();

    expect(find.text('No internet connection.'), findsOneWidget);
  });

  testWidgets('previews then joins women-only circle and calls onJoined', (
    tester,
  ) async {
    MyCircle? joined;
    when(() => circlesRepo.preview('GATE42AB'))
        .thenAnswer((_) async => const Ok(_womenCircle));
    when(() => circlesRepo.join('w1', 'GATE42AB'))
        .thenAnswer((_) async => const Ok(_myWomenCircle));

    final cubit = WomenOnlyCubit(
      settingsRepo,
      circlesRepo,
      gender: ProfileGender.female,
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(_wrap(cubit: cubit, onJoined: (c) => joined = c));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(NbInput), 'GATE42AB');
    await tester.tap(find.text('Verify & join'));
    await tester.pumpAndSettle();

    expect(find.text('Lotus Hostel'), findsOneWidget);

    await tester.tap(find.text('Verify & join'));
    await tester.pumpAndSettle();

    verify(() => circlesRepo.join('w1', 'GATE42AB')).called(1);
    expect(joined, _myWomenCircle);
  });
}
