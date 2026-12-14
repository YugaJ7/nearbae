import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/circles/domain/circle.dart';
import 'package:nearbae/features/circles/domain/circles_repository.dart';
import 'package:nearbae/features/circles/presentation/cubit/join_circle_cubit.dart';
import 'package:nearbae/features/circles/presentation/pages/verify_circle_page.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

class _MockCirclesRepository extends Mock implements CirclesRepository;

const _circle = Circle(
  id: 'c1',
  name: 'Hostel C',
  type: CircleType.hostel,
  city: 'Delhi NCR',
  womenOnly: false,
  memberCount: 24,
  isMember: false,
);

const _myCircle = MyCircle(
  circle: _circle,
  role: CircleRole.member,
  verifiedBy: CircleVerifiedBy.code,
);

Widget _wrap({
  required JoinCircleCubit cubit,
  String? circleId = 'c1',
  String? circleName = 'Hostel C',
  String? initialCode,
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
    home: BlocProvider<JoinCircleCubit>.value(
      value: cubit,
      child: VerifyCirclePage(
        circleId: circleId,
        circleName: circleName,
        initialCode: initialCode,
        onJoined: onJoined ?? (_) {},
        onBack: onBack ?? () {},
      ),
    ),
  );
}

void main() {
  late _MockCirclesRepository repo;
  late JoinCircleCubit cubit;

  setUp(() {
    repo = _MockCirclesRepository();
    cubit = JoinCircleCubit(repo);
  });

  tearDown(() async {
    await cubit.close();
  });

  testWidgets('joins known circle and calls onJoined on success', (
    tester,
  ) async {
    MyCircle? joined;
    when(() => repo.join('c1', '7KQ2M9XR'))
        .thenAnswer((_) async => const Ok(_myCircle));

    await tester.pumpWidget(_wrap(cubit: cubit, onJoined: (c) => joined = c));
    await tester.pumpAndSettle();

    expect(find.text('Join Hostel C'), findsOneWidget);
    await tester.enterText(find.byType(NbInput), '7kq2m9xr');
    await tester.tap(find.text('Verify & join'));
    await tester.pumpAndSettle();

    verify(() => repo.join('c1', '7KQ2M9XR')).called(1);
    expect(joined, _myCircle);
  });

  testWidgets('previews initialCode when circleId is null and joins on tap', (
    tester,
  ) async {
    MyCircle? joined;
    when(() => repo.preview('7KQ2M9XR'))
        .thenAnswer((_) async => const Ok(_circle));
    when(() => repo.join('c1', '7KQ2M9XR'))
        .thenAnswer((_) async => const Ok(_myCircle));

    await tester.pumpWidget(
      _wrap(
        cubit: cubit,
        circleId: null,
        circleName: null,
        initialCode: '7KQ2M9XR',
        onJoined: (c) => joined = c,
      ),
    );
    await tester.pumpAndSettle();

    verify(() => repo.preview('7KQ2M9XR')).called(1);
    expect(find.text('Join Hostel C'), findsOneWidget);
    expect(find.byType(NbCircleTile), findsOneWidget);

    await tester.tap(find.text('Verify & join'));
    await tester.pumpAndSettle();

    verify(() => repo.join('c1', '7KQ2M9XR')).called(1);
    expect(joined, _myCircle);
  });

  testWidgets('invalid code shows error message', (tester) async {
    await tester.pumpWidget(_wrap(cubit: cubit));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(NbInput), 'BAD');
    await tester.tap(find.text('Verify & join'));
    await tester.pumpAndSettle();

    expect(
      find.text('That invite code didn’t work. Check it and try again.'),
      findsOneWidget,
    );
  });

  testWidgets('locked error shows message and disables submit', (tester) async {
    when(() => repo.join('c1', '7KQ2M9XR')).thenAnswer(
      (_) async => const Err(
        ApiFailure(code: 'INVITE_ATTEMPTS_LOCKED', statusCode: 429),
      ),
    );

    await tester.pumpWidget(_wrap(cubit: cubit));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(NbInput), '7KQ2M9XR');
    await tester.tap(find.text('Verify & join'));
    await tester.pumpAndSettle();

    expect(find.text('Too many wrong codes. Try again later.'), findsOneWidget);

    await tester.tap(find.text('Verify & join'));
    await tester.pump();
    verify(() => repo.join('c1', '7KQ2M9XR')).called(1);
  });
}
