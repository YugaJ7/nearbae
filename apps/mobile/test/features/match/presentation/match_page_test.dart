import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/match/domain/match_group.dart';
import 'package:nearbae/features/match/domain/match_repository.dart';
import 'package:nearbae/features/match/presentation/cubit/match_cubit.dart';
import 'package:nearbae/features/match/presentation/pages/match_page.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

class _MockMatchRepository extends Mock implements MatchRepository;

void main() {
  Widget page(MatchCubit cubit, {bool reduceMotion = false}) => MaterialApp(
    theme: NbTheme.light(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
      child: child!,
    ),
    home: MatchPage(groupId: 'grp-1', cubit: cubit, currentUserId: 'me'),
  );

  MatchMember member(String id, String name) => MatchMember(
    userId: id,
    firstName: name,
    ratingUp: 0,
    ratingDown: 0,
    shareInr: 50,
    isActive: true,
  );

  MatchCubit loadedCubit() {
    final repo = _MockMatchRepository();
    when(() => repo.getGroup('grp-1')).thenAnswer(
      (_) async => Ok(
        MatchGroup(
          id: 'grp-1',
          platform: DeliveryPlatform.blinkit,
          members: [member('me', 'Aman'), member('u2', 'Riya')],
        ),
      ),
    );
    return MatchCubit(repo);
  }

  testWidgets('shows a skeleton, not a spinner, while loading', (tester) async {
    final repo = _MockMatchRepository();
    final answer = Completer<Result<MatchGroup, AppFailure>>();
    when(() => repo.getGroup('grp-1')).thenAnswer((_) => answer.future);
    final cubit = MatchCubit(repo);
    unawaited(cubit.load('grp-1'));

    await tester.pumpWidget(page(cubit));

    expect(find.byType(NbSkeleton), findsWidgets);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('the two names slide together from their own sides', (
    tester,
  ) async {
    final cubit = loadedCubit();
    await cubit.load('grp-1');
    final you = find.text('You');
    final them = find.text('Riya').first;

    await tester.pumpWidget(page(cubit));
    final youStart = tester.getCenter(you).dx;
    final themStart = tester.getCenter(them).dx;
    await tester.pumpAndSettle();

    expect(youStart, lessThan(tester.getCenter(you).dx));
    expect(themStart, greaterThan(tester.getCenter(them).dx));
  });

  testWidgets('nothing moves under reduce motion', (tester) async {
    final cubit = loadedCubit();
    await cubit.load('grp-1');
    final you = find.text('You');

    await tester.pumpWidget(page(cubit, reduceMotion: true));
    final start = tester.getCenter(you);
    await tester.pump(NbMotion.slow);

    expect(tester.getCenter(you), start);
  });

  testWidgets(
    'renders matched members, amounts, and navigates to /groups/{id}',
    (tester) async {
      final repo = _MockMatchRepository();
      const group = MatchGroup(
        id: 'grp-1',
        platform: DeliveryPlatform.blinkit,
        members: [
          MatchMember(
            userId: 'me',
            firstName: 'Aman',
            ratingUp: 4,
            ratingDown: 0,
            shareInr: 58,
            isActive: true,
          ),
          MatchMember(
            userId: 'u2',
            firstName: 'Riya',
            ratingUp: 12,
            ratingDown: 0,
            shareInr: 160,
            isActive: true,
            verifiedCircleName: 'Hostel C',
          ),
        ],
      );
      when(() => repo.getGroup('grp-1'))
          .thenAnswer((_) async => const Ok(group));

      final cubit = MatchCubit(repo);
      await cubit.load('grp-1');

      final router = GoRouter(
        initialLocation: '/match/grp-1',
        routes: [
          GoRoute(
            path: '/match/:groupId',
            builder: (context, state) =>
                MatchPage(groupId: 'grp-1', cubit: cubit, currentUserId: 'me'),
          ),
          GoRoute(
            path: '/groups/:groupId',
            builder: (context, state) => Scaffold(
              body: Text('group:${state.pathParameters['groupId']}'),
            ),
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp.router(
          theme: NbTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Match found!'), findsOneWidget);
      expect(find.text('You and Riya can order together'), findsOneWidget);
      expect(find.text('Hostel C · Cart ₹160'), findsOneWidget);
      expect(find.text('Together ₹218 on Blinkit'), findsOneWidget);
      expect(find.text('Open group'), findsOneWidget);

      await tester.ensureVisible(find.text('Open group'));
      await tester.tap(find.text('Open group'));
      await tester.pumpAndSettle();

      expect(find.text('group:grp-1'), findsOneWidget);
      await cubit.close();
    },
  );

  testWidgets(
    'long names stay on one line at 360 wide and 1.3x text; rating from ARB',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = _MockMatchRepository();
      const longName = 'Bartholomew-Alexander Fitzgerald';
      const group = MatchGroup(
        id: 'grp-1',
        platform: DeliveryPlatform.blinkit,
        members: [
          MatchMember(
            userId: 'me',
            firstName: 'Aman',
            ratingUp: 0,
            ratingDown: 0,
            shareInr: 58,
            isActive: true,
          ),
          MatchMember(
            userId: 'u2',
            firstName: longName,
            ratingUp: 12,
            ratingDown: 0,
            shareInr: 160,
            isActive: true,
          ),
        ],
      );
      when(() => repo.getGroup('grp-1'))
          .thenAnswer((_) async => const Ok(group));
      final cubit = MatchCubit(repo);
      await cubit.load('grp-1');

      await tester.pumpWidget(
        MaterialApp(
          theme: NbTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: MatchPage(groupId: 'grp-1', cubit: cubit, currentUserId: 'me'),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('👍 12'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.label == '12 thumbs up',
        ),
        findsOneWidget,
      );
      await cubit.close();
    },
  );
}
