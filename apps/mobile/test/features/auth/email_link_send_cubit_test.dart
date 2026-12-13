import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/auth/domain/auth_repository.dart';
import 'package:nearbae/features/auth/presentation/cubit/email_link_send_cubit.dart';
import 'package:nearbae/features/auth/presentation/cubit/pending_email_cubit.dart';

class _MockStorage extends Mock implements Storage;

class _MockAuthRepository extends Mock implements AuthRepository;

void main() {
  late Storage storage;
  late _MockAuthRepository authRepo;
  late PendingEmailCubit pendingEmailCubit;

  setUp(() {
    storage = _MockStorage();
    when(() => storage.read(any())).thenReturn(null);
    when(() => storage.write(any(), any<dynamic>())).thenAnswer((_) async {});
    when(() => storage.delete(any())).thenAnswer((_) async {});
    when(() => storage.clear()).thenAnswer((_) async {});
    HydratedBloc.storage = storage;

    authRepo = _MockAuthRepository();
    pendingEmailCubit = PendingEmailCubit();
  });

  tearDown(() async {
    await pendingEmailCubit.close();
    HydratedBloc.storage = null;
  });

  blocTest<EmailLinkSendCubit, EmailLinkSendState>(
    'saves pending email on successful send',
    setUp: () {
      when(() => authRepo.sendEmailLink('user@example.com'))
          .thenAnswer((_) async => const Ok(null));
    },
    build: () => EmailLinkSendCubit(
      authRepo,
      pendingEmailCubit: pendingEmailCubit,
    ),
    act: (cubit) => cubit.send('user@example.com'),
    expect: () => const [
      EmailLinkSendState(isSending: true),
      EmailLinkSendState(sentEmail: 'user@example.com', sentCount: 1),
    ],
    verify: (_) {
      expect(pendingEmailCubit.state, 'user@example.com');
    },
  );

  blocTest<EmailLinkSendCubit, EmailLinkSendState>(
    'does not save pending email when send fails',
    setUp: () {
      when(() => authRepo.sendEmailLink('user@example.com'))
          .thenAnswer((_) async => const Err(NetworkFailure()));
    },
    build: () => EmailLinkSendCubit(
      authRepo,
      pendingEmailCubit: pendingEmailCubit,
    ),
    act: (cubit) => cubit.send('user@example.com'),
    expect: () => const [
      EmailLinkSendState(isSending: true),
      EmailLinkSendState(failure: NetworkFailure()),
    ],
    verify: (_) {
      expect(pendingEmailCubit.state, isNull);
    },
  );
}
