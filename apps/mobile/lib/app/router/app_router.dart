import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/app/router/session_redirect.dart';
import 'package:nearbae/core/config/app_contact.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/failure_message.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/platform/mail_app_launcher.dart';
import 'package:nearbae/features/auth/domain/auth_repository.dart';
import 'package:nearbae/features/auth/presentation/cubit/email_link_cubit.dart';
import 'package:nearbae/features/auth/presentation/cubit/email_link_send_cubit.dart';
import 'package:nearbae/features/auth/presentation/cubit/sign_in_cubit.dart';
import 'package:nearbae/features/auth/presentation/pages/check_email_page.dart';
import 'package:nearbae/features/auth/presentation/pages/email_entry_page.dart';
import 'package:nearbae/features/auth/presentation/pages/link_confirm_email_page.dart';
import 'package:nearbae/features/auth/presentation/pages/link_invalid_page.dart';
import 'package:nearbae/features/auth/presentation/pages/sign_in_page.dart';
import 'package:nearbae/features/home/presentation/pages/home_placeholder_page.dart';
import 'package:nearbae/features/legal/domain/legal_document.dart';
import 'package:nearbae/features/legal/presentation/pages/legal_acceptance_page.dart';
import 'package:nearbae/features/legal/presentation/pages/legal_document_page.dart';
import 'package:nearbae/features/onboarding/presentation/cubit/onboarding_status_cubit.dart';
import 'package:nearbae/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:nearbae/features/onboarding/presentation/pages/splash_page.dart';
import 'package:nearbae/features/profile/presentation/pages/profile_setup_page.dart';
import 'package:nearbae/features/session/presentation/bloc/session_bloc.dart';
import 'package:nearbae/features/session/presentation/bloc/session_event.dart';
import 'package:nearbae/features/session/presentation/bloc/session_state.dart';

/// Adapts a [Stream] into a [ChangeNotifier] for `GoRouter.refreshListenable`.
final class GoRouterRefreshStream extends ChangeNotifier {
  new(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}

/// Creates the application [GoRouter] starting at [initialLocation].
GoRouter createAppRouter({
  required SessionBloc sessionBloc,
  required AuthRepository authRepository,
  required OnboardingStatusCubit onboardingStatusCubit,
  Listenable? refreshListenable,
  OpenMailApp openMail = openMailApp,
  String initialLocation = AppRoutes.splash,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: refreshListenable,
    redirect: (context, state) => sessionRedirect(
      location: state.uri.path,
      session: sessionBloc.state,
      onboardingSeen: onboardingStatusCubit.state,
    ),
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => SplashPage(
          onGetStarted: () {
            final seen = context.read<OnboardingStatusCubit>().state;
            context.go(seen ? AppRoutes.signIn : AppRoutes.onboarding);
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => OnboardingPage(
          onFinished: () {
            context.read<OnboardingStatusCubit>().markSeen();
            context.go(AppRoutes.signIn);
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        builder: (context, state) => BlocProvider<SignInCubit>(
          create: (_) => SignInCubit(authRepository),
          child: BlocBuilder<SignInCubit, SignInState>(
            builder: (context, signInState) {
              return BlocBuilder<SessionBloc, SessionState>(
                builder: (context, sessionState) {
                  final l10n = context.l10n;
                  final failure =
                      signInState.failure ??
                      (sessionState is SessionFailed
                          ? sessionState.failure
                          : null);
                  final errorText = failure == null
                      ? null
                      : failureMessage(
                          l10n,
                          failure,
                          supportEmail: AppContact.supportEmail,
                        );
                  return SignInPage(
                    isBusy:
                        signInState.isBusy || sessionState is SessionStarting,
                    errorText: errorText,
                    onGoogle: () => context.read<SignInCubit>().google(),
                    onEmail: () => context.go(AppRoutes.signInEmail),
                  );
                },
              );
            },
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.signInEmail,
        builder: (context, state) =>
            BlocConsumer<EmailLinkSendCubit, EmailLinkSendState>(
              listenWhen: (previous, current) =>
                  current.sentCount > previous.sentCount &&
                  current.sentEmail != null,
              listener: (context, sendState) {
                context.go(AppRoutes.signInCheck, extra: sendState.sentEmail);
              },
              builder: (context, sendState) {
                final l10n = context.l10n;
                final failure = sendState.failure;
                return EmailEntryPage(
                  isSending: sendState.isSending,
                  errorText: failure == null
                      ? null
                      : failureMessage(
                          l10n,
                          failure,
                          supportEmail: AppContact.supportEmail,
                        ),
                  onSubmit: (email) =>
                      context.read<EmailLinkSendCubit>().send(email),
                );
              },
            ),
      ),
      GoRoute(
        path: AppRoutes.signInCheck,
        builder: (context, state) {
          final email = state.extra is String ? state.extra! as String : '';
          return BlocConsumer<EmailLinkSendCubit, EmailLinkSendState>(
            listenWhen: (previous, current) =>
                current.failure != null && current.failure != previous.failure,
            listener: (context, sendState) {
              final failure = sendState.failure;
              if (failure == null) return;
              _showFailureSnackBar(context, failure);
            },
            builder: (context, sendState) {
              final resentNotice =
                  sendState.sentCount > 1 && sendState.failure == null;
              return CheckEmailPage(
                email: email,
                resentNotice: resentNotice,
                onOpenMail: () => openMailOrExplain(context, openMail),
                onResend: () => context.read<EmailLinkSendCubit>().send(email),
                onChangeEmail: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go(AppRoutes.signInEmail);
                  }
                },
              );
            },
          );
        },
      ),
      GoRoute(
        path: AppRoutes.signInLinkConfirm,
        builder: (context, state) =>
            BlocBuilder<EmailLinkCubit, EmailLinkState>(
              builder: (context, linkState) => LinkConfirmEmailPage(
                isBusy: linkState is EmailLinkSubmitting,
                onSubmit: (email) =>
                    context.read<EmailLinkCubit>().confirmEmail(email),
              ),
            ),
      ),
      GoRoute(
        path: AppRoutes.signInLinkInvalid,
        builder: (context, state) => LinkInvalidPage(
          onSendNewLink: () => context.go(AppRoutes.signInEmail),
        ),
      ),
      GoRoute(
        path: AppRoutes.legalAccept,
        builder: (context, state) => BlocListener<SessionBloc, SessionState>(
          listenWhen: _didActionFail,
          listener: (context, sessionState) {
            if (sessionState is SessionReady &&
                sessionState.actionFailure != null) {
              _showFailureSnackBar(context, sessionState.actionFailure!);
            }
          },
          child: LegalAcceptancePage(
            isUpdate: state.uri.queryParameters['update'] == '1',
            onOpenDocument: (d) => context.push(
              d == LegalDocument.terms
                  ? AppRoutes.legalTerms
                  : AppRoutes.legalPrivacy,
            ),
            onAccepted: () =>
                context.read<SessionBloc>().add(const SessionLegalAccepted()),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.legalTerms,
        builder: (context, state) =>
            const LegalDocumentPage(document: LegalDocument.terms),
      ),
      GoRoute(
        path: AppRoutes.legalPrivacy,
        builder: (context, state) =>
            const LegalDocumentPage(document: LegalDocument.privacy),
      ),
      GoRoute(
        path: AppRoutes.profileSetup,
        builder: (context, state) => BlocConsumer<SessionBloc, SessionState>(
          listenWhen: _didActionFail,
          listener: (context, sessionState) {
            if (sessionState is SessionReady &&
                sessionState.actionFailure != null) {
              _showFailureSnackBar(context, sessionState.actionFailure!);
            }
          },
          builder: (context, sessionState) => ProfileSetupPage(
            isSubmitting:
                sessionState is SessionReady && sessionState.isSubmitting,
            onSubmit: (draft) =>
                context.read<SessionBloc>().add(SessionProfileSubmitted(draft)),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomePlaceholderPage(),
      ),
    ],
  );
}

bool _didActionFail(SessionState previous, SessionState current) {
  if (current is! SessionReady || current.actionFailure == null) return false;
  if (previous is! SessionReady) return true;
  return previous.actionFailure != current.actionFailure;
}

void _showFailureSnackBar(BuildContext context, AppFailure failure) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          failureMessage(
            context.l10n,
            failure,
            supportEmail: AppContact.supportEmail,
          ),
        ),
      ),
    );
}

/// Opens the mail app, or explains in a snack bar that none was found.
@visibleForTesting
Future<void> openMailOrExplain(
  BuildContext context,
  OpenMailApp openMail,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final noMailApp = context.l10n.auth_check_no_mail_app;
  if (await openMail()) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(noMailApp)));
}
