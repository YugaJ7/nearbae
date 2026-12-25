import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/di/injection.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/ratings/domain/rating_prompt.dart';
import 'package:nearbae/features/ratings/domain/ratings_repository.dart';
import 'package:nearbae/features/ratings/presentation/cubit/rating_cubit.dart';
import 'package:nearbae/features/ratings/presentation/pages/rating_page.dart';
import 'package:nearbae/features/safety/domain/safety_repository.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../../safety/fake_safety_repository.dart';

class _MockRatingsRepository extends Mock implements RatingsRepository;

RatingPrompt _samplePrompt() => RatingPrompt(
  id: 'prompt-1',
  orderRef: 'order-1',
  platform: DeliveryPlatform.blinkit,
  closedAt: DateTime.utc(2026, 12, 18, 12),
  expiresAt: DateTime.utc(2026, 12, 19, 12),
  targets: const [
    RatingTarget(userId: 'u-1', firstName: 'Riya M.'),
    RatingTarget(userId: 'u-2', firstName: 'Aman'),
  ],
);

void main() {
  late _MockRatingsRepository repo;

  setUp(() {
    repo = _MockRatingsRepository();
  });

  Widget wrapWithRouter(RatingCubit cubit, {double textScale = 1.0}) {
    final router = GoRouter(
      initialLocation: '/ratings/prompt-1',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const Scaffold(body: Text('home-route')),
        ),
        GoRoute(
          path: '/ratings/:promptId',
          builder: (context, state) => RatingPage(
            promptId: state.pathParameters['promptId']!,
            cubit: cubit,
          ),
        ),
      ],
    );

    return MaterialApp.router(
      theme: NbTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
    );
  }

  testWidgets(
    'toggles thumbs, shows tags only on thumbs up, and submits to home',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      when(() => repo.listPrompts())
          .thenAnswer((_) async => Ok([_samplePrompt()]));
      when(
        () => repo.submitRatings(
          promptId: 'prompt-1',
          ratings: any(named: 'ratings'),
        ),
      ).thenAnswer((_) async => const Ok(null));

      final cubit = RatingCubit(repo);
      addTearDown(cubit.close);
      await cubit.load('prompt-1');

      await tester.pumpWidget(wrapWithRouter(cubit));
      await tester.pumpAndSettle();

      expect(find.text('Rate your order'), findsOneWidget);
      expect(find.text('Riya M.'), findsOneWidget);
      expect(find.text('Aman'), findsOneWidget);
      expect(find.text('Paid on time'), findsNothing);

      await tester.tap(find.text('Good').first);
      await tester.pumpAndSettle();
      expect(find.text('Paid on time'), findsOneWidget);

      await tester.tap(find.text('Paid on time'));
      await tester.pump();

      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();

      expect(find.text('home-route'), findsOneWidget);
    },
  );

  testWidgets('skip pops to home and expired state renders back action', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    when(() => repo.listPrompts())
        .thenAnswer((_) async => Ok([_samplePrompt()]));
    when(() => repo.skipPrompt('prompt-1'))
        .thenAnswer((_) async => const Ok(null));

    final cubit = RatingCubit(repo);
    addTearDown(cubit.close);
    await cubit.load('prompt-1');

    await tester.pumpWidget(wrapWithRouter(cubit));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('home-route'), findsOneWidget);

    // Expired state
    final expiredCubit = RatingCubit(repo);
    addTearDown(expiredCubit.close);
    when(() => repo.listPrompts()).thenAnswer((_) async => const Ok([]));
    await expiredCubit.load('prompt-1');

    await tester.pumpWidget(wrapWithRouter(expiredCubit));
    await tester.pumpAndSettle();
    expect(find.text('This rating has expired'), findsOneWidget);
  });

  testWidgets('renders without overflow at 1.3x text scale on 360px width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    when(() => repo.listPrompts())
        .thenAnswer((_) async => Ok([_samplePrompt()]));

    final cubit = RatingCubit(repo);
    addTearDown(cubit.close);
    await cubit.load('prompt-1');
    cubit.setVote('u-1', NbRatingVote.up);

    await tester.pumpWidget(wrapWithRouter(cubit, textScale: 1.3));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Rate your order'), findsOneWidget);
  });

  testWidgets('blocks a person without leaving the ratings', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final safety = FakeSafetyRepository();
    getIt.registerSingleton<SafetyRepository>(safety);
    addTearDown(() => getIt.unregister<SafetyRepository>());
    when(() => repo.listPrompts())
        .thenAnswer((_) async => Ok([_samplePrompt()]));
    final cubit = RatingCubit(repo);
    addTearDown(cubit.close);
    await cubit.load('prompt-1');
    await tester.pumpWidget(wrapWithRouter(cubit));
    await tester.pumpAndSettle();

    final report = find.bySemanticsLabel('Report or block Aman');
    await tester.ensureVisible(report);
    await tester.tap(report);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Block Aman'));
    await tester.pumpAndSettle();

    expect(safety.blockCalls, ['u-2']);
    expect(find.text('Rate your order'), findsOneWidget);
  });

  testWidgets('failure state retries load', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    when(() => repo.listPrompts())
        .thenAnswer((_) async => const Err(NetworkFailure()));

    final cubit = RatingCubit(repo);
    addTearDown(cubit.close);
    await cubit.load('prompt-1');

    await tester.pumpWidget(wrapWithRouter(cubit));
    await tester.pumpAndSettle();

    expect(find.text('Try again'), findsOneWidget);
    when(() => repo.listPrompts())
        .thenAnswer((_) async => Ok([_samplePrompt()]));

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Riya M.'), findsOneWidget);
  });
}
