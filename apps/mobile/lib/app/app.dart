import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/app/email_link_listener.dart';
import 'package:nearbae/app/router/app_router.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/app/theme/theme_cubit.dart';
import 'package:nearbae/app/widgets/connecting_banner.dart';
import 'package:nearbae/core/config/app_contact.dart';
import 'package:nearbae/core/di/injection.dart';
import 'package:nearbae/core/errors/failure_message.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/status/server_status_cubit.dart';
import 'package:nearbae/features/auth/domain/auth_repository.dart';
import 'package:nearbae/features/auth/presentation/cubit/email_link_cubit.dart';
import 'package:nearbae/features/auth/presentation/cubit/email_link_send_cubit.dart';
import 'package:nearbae/features/auth/presentation/cubit/pending_email_cubit.dart';
import 'package:nearbae/features/onboarding/presentation/cubit/onboarding_status_cubit.dart';
import 'package:nearbae/features/session/domain/session_repository.dart';
import 'package:nearbae/features/session/presentation/bloc/session_bloc.dart';
import 'package:nearbae/features/session/presentation/bloc/session_event.dart';
import 'package:nearbae/features/session/presentation/bloc/session_state.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Root Nearbae application widget.
class NearbaeApp extends StatefulWidget {
  const new({super.key, this.router, this.appLinks});

  /// Optional router override for tests.
  final GoRouter? router;

  /// Optional deep-link source override for tests.
  final AppLinks? appLinks;

  @override
  State<NearbaeApp> createState() => _NearbaeAppState();
}

class _NearbaeAppState extends State<NearbaeApp> {
  late final AuthRepository _authRepository = getIt<AuthRepository>();
  late final AppLinks _appLinks = widget.appLinks ?? getIt<AppLinks>();
  late final PendingEmailCubit _pendingEmailCubit = PendingEmailCubit();
  late final EmailLinkCubit _emailLinkCubit = EmailLinkCubit(
    authRepository: _authRepository,
    pendingEmailCubit: _pendingEmailCubit,
  );
  late final SessionBloc _sessionBloc = SessionBloc(
    authRepository: _authRepository,
    sessionRepository: getIt<SessionRepository>(),
  )..add(const SessionStarted());
  late final OnboardingStatusCubit _onboardingStatusCubit =
      OnboardingStatusCubit();
  late final GoRouterRefreshStream? _refreshListenable = widget.router == null
      ? GoRouterRefreshStream(_sessionBloc.stream)
      : null;
  late final GoRouter _router =
      widget.router ??
      createAppRouter(
        sessionBloc: _sessionBloc,
        authRepository: _authRepository,
        onboardingStatusCubit: _onboardingStatusCubit,
        refreshListenable: _refreshListenable,
      );

  @override
  void dispose() {
    if (widget.router == null) {
      _router.dispose();
    }
    _refreshListenable?.dispose();
    unawaited(_emailLinkCubit.close());
    unawaited(_pendingEmailCubit.close());
    unawaited(_onboardingStatusCubit.close());
    unawaited(_sessionBloc.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>.value(value: getIt<ThemeCubit>()),
        BlocProvider<ServerStatusCubit>.value(
          value: getIt<ServerStatusCubit>(),
        ),
        BlocProvider<OnboardingStatusCubit>.value(
          value: _onboardingStatusCubit,
        ),
        BlocProvider<SessionBloc>.value(value: _sessionBloc),
        BlocProvider<PendingEmailCubit>.value(value: _pendingEmailCubit),
        BlocProvider<EmailLinkCubit>.value(value: _emailLinkCubit),
        BlocProvider<EmailLinkSendCubit>(
          create: (_) => EmailLinkSendCubit(
            _authRepository,
            pendingEmailCubit: _pendingEmailCubit,
          ),
        ),
      ],
      child: EmailLinkListener(
        appLinks: _appLinks,
        emailLinkCubit: _emailLinkCubit,
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            return MaterialApp.router(
              onGenerateTitle: (context) => context.l10n.app_title,
              debugShowCheckedModeBanner: false,
              theme: NbTheme.light(),
              darkTheme: NbTheme.dark(),
              themeMode: themeMode,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: _router,
              builder: (context, child) {
                return MultiBlocListener(
                  listeners: [
                    BlocListener<SessionBloc, SessionState>(
                      // Clear only on actual sign-out so a cold-start email
                      // link can still read the persisted pending email.
                      listenWhen: clearsPendingEmail,
                      listener: (_, _) => unawaited(_pendingEmailCubit.clear()),
                    ),
                    BlocListener<EmailLinkCubit, EmailLinkState>(
                      listener: (context, linkState) {
                        switch (linkState) {
                          case EmailLinkNeedsEmail():
                            _router.go(AppRoutes.signInLinkConfirm);
                          case EmailLinkInvalid():
                            _router.go(AppRoutes.signInLinkInvalid);
                          case EmailLinkError(:final failure):
                            ScaffoldMessenger.maybeOf(context)
                              ?..hideCurrentSnackBar()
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
                          case EmailLinkIdle() ||
                              EmailLinkSubmitting() ||
                              EmailLinkSucceeded():
                            break;
                        }
                      },
                    ),
                  ],
                  child: NbTextScaleClamp(
                    child: Stack(
                      children: [
                        ?child,
                        const Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          child: ConnectingBanner(),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// Whether a session transition is a real sign-out that must clear the
/// pending email-link address (ADR 0028 item 8).
///
/// The cold start (`Unknown` → `SignedOut`) keeps it, so a link opened after
/// the app was killed can still finish sign-in.
@visibleForTesting
bool clearsPendingEmail(SessionState previous, SessionState current) =>
    current is SessionSignedOut &&
    previous is! SessionUnknown &&
    previous is! SessionSignedOut;
