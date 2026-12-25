import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/account/domain/account_repository.dart';
import 'package:nearbae/features/account/presentation/cubit/delete_account_cubit.dart';
import 'package:nearbae/features/account/presentation/pages/delete_account_page.dart';
import 'package:nearbae/features/session/domain/session_user.dart';
import 'package:nearbae/features/session/presentation/bloc/session_bloc.dart';

import '../../helpers/routed_page.dart';
import '../../helpers/session_harness.dart';

class _MockAccountRepository extends Mock implements AccountRepository;

void main() {
  late _MockAccountRepository accounts;
  late SessionHarness session;

  Future<void> pump(
    WidgetTester tester, {
    SessionUser user = testUser,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    accounts = _MockAccountRepository();
    session = SessionHarness(user: user);
    addTearDown(session.dispose);
    await tester.runAsync(session.start);
    await tester.pumpWidget(
      routedPage(
        BlocProvider<DeleteAccountCubit>(
          create: (_) => DeleteAccountCubit(accounts),
          child: const DeleteAccountPage(),
        ),
        textScale: textScale,
        wrap: (child) =>
            BlocProvider<SessionBloc>.value(value: session.bloc, child: child),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> confirm(WidgetTester tester) async {
    await tester.tap(find.text('Delete account').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete account').last);
    await tester.pumpAndSettle();
  }

  testWidgets('deletes only after the confirmation, then signs out', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Aman Kumar'), findsOneWidget);
    expect(find.text('₹240'), findsOneWidget);
    when(() => accounts.deleteAccount())
        .thenAnswer((_) async => const Ok(null));

    await tester.tap(find.text('Delete account').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    verifyNever(() => accounts.deleteAccount());

    // The button stays busy until the router leaves this page, so nothing
    // settles here.
    await tester.tap(find.text('Delete account').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete account').last);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    verify(() => accounts.deleteAccount()).called(1);
    verify(() => session.auth.signOut()).called(1);
    expect(find.text('Your account was deleted.'), findsOneWidget);
  });

  testWidgets('a failure keeps the account and allows another try', (
    tester,
  ) async {
    await pump(tester);
    when(() => accounts.deleteAccount())
        .thenAnswer((_) async => const Err(NetworkFailure()));

    await confirm(tester);

    expect(find.text('No internet connection.'), findsOneWidget);
    verifyNever(() => session.auth.signOut());
    // The message covers the button for a few seconds.
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    await confirm(tester);
    verify(() => accounts.deleteAccount()).called(2);
  });

  testWidgets('a session that no longer works asks for a new sign-in', (
    tester,
  ) async {
    await pump(tester);
    when(() => accounts.deleteAccount()).thenAnswer(
      (_) async =>
          const Err(ApiFailure(statusCode: 401, code: 'UNAUTHENTICATED')),
    );

    await confirm(tester);

    expect(find.textContaining('sign in again'), findsOneWidget);
    verify(() => session.auth.signOut()).called(1);
  });

  testWidgets('Keep my account leaves; an active order gets a warning', (
    tester,
  ) async {
    await pump(
      tester,
      user: const SessionUser(
        id: 'u1',
        email: 'aman@example.com',
        displayName: 'Aman Kumar',
        verified: true,
        activeGroupId: 'g1',
      ),
      textScale: 1.3,
    );
    expect(tester.takeException(), isNull);
    expect(find.textContaining('in an active order'), findsOneWidget);

    await tester.tap(find.text('Keep my account'));
    await tester.pumpAndSettle();
    expect(find.text('at:/profile'), findsOneWidget);
  });

  test('a second tap while deleting sends nothing more', () async {
    accounts = _MockAccountRepository();
    final answer = Completer<Result<void, AppFailure>>();
    when(() => accounts.deleteAccount()).thenAnswer((_) => answer.future);
    final cubit = DeleteAccountCubit(accounts);
    addTearDown(cubit.close);

    unawaited(cubit.delete());
    await cubit.delete();
    answer.complete(const Ok(null));
    await Future<void>.delayed(Duration.zero);
    await cubit.delete();

    verify(() => accounts.deleteAccount()).called(1);
    expect(cubit.state, const DeleteAccountState.deleted());
  });
}
