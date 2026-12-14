import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/app/email_link_listener.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/auth/domain/auth_repository.dart';
import 'package:nearbae/features/auth/presentation/cubit/email_link_cubit.dart';
import 'package:nearbae/features/auth/presentation/cubit/pending_email_cubit.dart';
import 'package:nearbae/features/circles/presentation/cubit/pending_invite_cubit.dart';

class _MockStorage extends Mock implements Storage;

class _MockAppLinks extends Mock implements AppLinks;

class _MockAuthRepository extends Mock implements AuthRepository;

final Uri _initialLink = Uri.parse(
  'https://nearbae-in.firebaseapp.com/__/auth/links?mode=signIn&oobCode=init',
);
final Uri _streamLink = Uri.parse(
  'https://nearbae-in.firebaseapp.com/__/auth/links?mode=signIn&oobCode=stream',
);

void main() {
  late Storage storage;
  late _MockAppLinks appLinks;
  late StreamController<Uri> linkController;
  late _MockAuthRepository authRepo;
  late PendingEmailCubit pendingEmailCubit;
  late EmailLinkCubit emailLinkCubit;

  setUpAll(() {
    registerFallbackValue(_initialLink);
  });

  setUp(() {
    storage = _MockStorage();
    when(() => storage.read(any())).thenReturn(null);
    when(() => storage.write(any(), any<dynamic>())).thenAnswer((_) async {});
    when(() => storage.delete(any())).thenAnswer((_) async {});
    when(() => storage.clear()).thenAnswer((_) async {});
    HydratedBloc.storage = storage;

    appLinks = _MockAppLinks();
    linkController = StreamController<Uri>.broadcast();
    when(() => appLinks.uriLinkStream).thenAnswer((_) => linkController.stream);
    when(() => appLinks.getInitialLink()).thenAnswer((_) async => null);

    authRepo = _MockAuthRepository();
    when(() => authRepo.isEmailSignInLink(any())).thenReturn(true);
    when(
      () => authRepo.signInWithEmailLink(
        email: any(named: 'email'),
        link: any(named: 'link'),
      ),
    ).thenAnswer((_) async => const Ok(null));

    pendingEmailCubit = PendingEmailCubit();
    emailLinkCubit = EmailLinkCubit(
      authRepository: authRepo,
      pendingEmailCubit: pendingEmailCubit,
    );
  });

  tearDown(() async {
    await linkController.close();
    await emailLinkCubit.close();
    await pendingEmailCubit.close();
    HydratedBloc.storage = null;
  });

  testWidgets('forwards initial link to EmailLinkCubit', (tester) async {
    when(() => appLinks.getInitialLink()).thenAnswer((_) async => _initialLink);

    await tester.pumpWidget(
      EmailLinkListener(
        appLinks: appLinks,
        emailLinkCubit: emailLinkCubit,
        child: const SizedBox.shrink(),
      ),
    );
    await tester.pump();

    expect(emailLinkCubit.state, EmailLinkNeedsEmail(_initialLink));
    verify(() => authRepo.isEmailSignInLink(_initialLink)).called(1);
  });

  testWidgets('forwards streamed link and cancels subscription on dispose', (
    tester,
  ) async {
    await tester.pumpWidget(
      EmailLinkListener(
        appLinks: appLinks,
        emailLinkCubit: emailLinkCubit,
        child: const SizedBox.shrink(),
      ),
    );
    await tester.pump();

    expect(linkController.hasListener, isTrue);

    linkController.add(_streamLink);
    await tester.pump();

    expect(emailLinkCubit.state, EmailLinkNeedsEmail(_streamLink));
    verify(() => authRepo.isEmailSignInLink(_streamLink)).called(1);

    await tester.pumpWidget(const SizedBox.shrink());
    expect(linkController.hasListener, isFalse);
  });

  testWidgets(
    'stores valid /join/<CODE> link without forwarding to email auth',
    (tester) async {
      final pendingInviteCubit = PendingInviteCubit();
      addTearDown(pendingInviteCubit.close);

      final inviteLink = Uri.parse('https://nearbae-in.web.app/join/ab23cd45');
      when(() => appLinks.getInitialLink()).thenAnswer((_) async => inviteLink);

      await tester.pumpWidget(
        EmailLinkListener(
          appLinks: appLinks,
          emailLinkCubit: emailLinkCubit,
          pendingInviteCubit: pendingInviteCubit,
          child: const SizedBox.shrink(),
        ),
      );
      await tester.pump();

      expect(pendingInviteCubit.state, 'AB23CD45');
      expect(emailLinkCubit.state, const EmailLinkIdle());
      verifyNever(() => authRepo.isEmailSignInLink(any()));
    },
  );

  testWidgets('ignores invalid /join/<CODE> and keeps email link working', (
    tester,
  ) async {
    final pendingInviteCubit = PendingInviteCubit();
    addTearDown(pendingInviteCubit.close);

    await tester.pumpWidget(
      EmailLinkListener(
        appLinks: appLinks,
        emailLinkCubit: emailLinkCubit,
        pendingInviteCubit: pendingInviteCubit,
        child: const SizedBox.shrink(),
      ),
    );
    await tester.pump();

    linkController.add(Uri.parse('https://nearbae-in.web.app/join/bad'));
    await tester.pump();
    expect(pendingInviteCubit.state, isNull);

    linkController.add(_streamLink);
    await tester.pump();
    expect(emailLinkCubit.state, EmailLinkNeedsEmail(_streamLink));
  });
}
