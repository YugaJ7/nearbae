import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/features/safety/domain/blocked_user.dart';
import 'package:nearbae/features/safety/presentation/cubit/blocked_users_cubit.dart';
import 'package:nearbae/features/safety/presentation/pages/blocked_users_page.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../../helpers/routed_page.dart';
import 'fake_safety_repository.dart';

const _neha = BlockedUser(id: 'u1', name: 'Neha');
const _kunal = BlockedUser(id: 'u2', name: 'Kunal');

void main() {
  late FakeSafetyRepository repo;
  late BlockedUsersCubit cubit;

  setUp(() {
    repo = FakeSafetyRepository(blocked: const [_neha, _kunal]);
    cubit = BlockedUsersCubit(repo);
  });

  tearDown(() => cubit.close());

  Future<void> pump(WidgetTester tester, {double textScale = 1}) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      routedPage(
        BlocProvider<BlockedUsersCubit>.value(
          value: cubit,
          child: const BlockedUsersPage(),
        ),
        textScale: textScale,
      ),
    );
    await tester.pump();
  }

  testWidgets('unblocks people one by one until the list is empty', (
    tester,
  ) async {
    await cubit.load();
    await pump(tester, textScale: 1.3);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Unblock').first);
    await tester.pumpAndSettle();
    expect(find.text('Neha'), findsNothing);
    expect(find.text('Neha is unblocked.'), findsOneWidget);
    expect(find.text('Kunal'), findsOneWidget);

    await tester.tap(find.text('Unblock'));
    await tester.pumpAndSettle();
    expect(find.text('No blocked users.'), findsOneWidget);
    expect(repo.blocked, isEmpty);
  });

  testWidgets('a failed unblock keeps the person listed', (tester) async {
    await cubit.load();
    await pump(tester);
    repo.failure = const NetworkFailure();

    await tester.tap(find.text('Unblock').first);
    await tester.pumpAndSettle();

    expect(find.text('Neha'), findsOneWidget);
    expect(find.text('No internet connection.'), findsOneWidget);
  });

  testWidgets('skeleton while loading, retry when offline', (tester) async {
    await pump(tester);
    expect(find.byType(NbSkeleton), findsWidgets);

    repo.failure = const NetworkFailure();
    unawaited(cubit.load());
    await tester.pumpAndSettle();
    repo.failure = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Neha'), findsOneWidget);
  });
}
