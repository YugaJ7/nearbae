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
import 'package:nearbae/core/config/app_env.dart';
import 'package:nearbae/core/di/injection.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/failure_message.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/push/push_route_guard.dart';
import 'package:nearbae/core/push/push_service.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/core/realtime/realtime_lifecycle_controller.dart';
import 'package:nearbae/core/realtime/realtime_scope.dart';
import 'package:nearbae/core/status/server_status_cubit.dart';
import 'package:nearbae/core/status/update_required_notifier.dart';
import 'package:nearbae/features/auth/domain/auth_account.dart';
import 'package:nearbae/features/auth/domain/auth_repository.dart';
import 'package:nearbae/features/auth/presentation/cubit/email_link_cubit.dart';
import 'package:nearbae/features/auth/presentation/cubit/email_link_send_cubit.dart';
import 'package:nearbae/features/auth/presentation/cubit/pending_email_cubit.dart';
import 'package:nearbae/features/circles/presentation/cubit/circle_onboarding_cubit.dart';
import 'package:nearbae/features/circles/presentation/cubit/pending_invite_cubit.dart';
import 'package:nearbae/features/location/presentation/cubit/location_cubit.dart';
import 'package:nearbae/features/notifications/presentation/cubit/unread_notifications_cubit.dart';
import 'package:nearbae/features/onboarding/presentation/cubit/onboarding_status_cubit.dart';
import 'package:nearbae/features/push_permission/presentation/cubit/push_permission_status_cubit.dart';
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
  late final PushService? _pushService = getIt.isRegistered<PushService>()
      ? getIt<PushService>()
      : null;
  late final AuthRepository _authRepository = _PushSignOutAuthRepository(
    inner: getIt<AuthRepository>(),
    onBeforeSignOut: () async {
      await _pushService?.unregisterToken();
    },
  );
  late final AppEnv? _env = getIt.isRegistered<AppEnv>()
      ? getIt<AppEnv>()
      : null;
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
  late final PushPermissionStatusCubit _pushPermissionStatusCubit =
      PushPermissionStatusCubit();
  late final CircleOnboardingCubit _circleOnboardingCubit =
      getIt.isRegistered<CircleOnboardingCubit>()
      ? getIt<CircleOnboardingCubit>()
      : CircleOnboardingCubit();
  late final PendingInviteCubit _pendingInviteCubit =
      getIt.isRegistered<PendingInviteCubit>()
      ? getIt<PendingInviteCubit>()
      : PendingInviteCubit();
  late final LocationCubit _locationCubit = getIt<LocationCubit>();
  late final UnreadNotificationsCubit? _unreadCubit =
      getIt.isRegistered<UnreadNotificationsCubit>()
      ? getIt<UnreadNotificationsCubit>()
      : null;
  late final GoRouterRefreshStream? _sessionRefresh = widget.router == null
      ? GoRouterRefreshStream(_sessionBloc.stream)
      : null;
  late final GoRouterRefreshStream? _circleRefresh = widget.router == null
      ? GoRouterRefreshStream(_circleOnboardingCubit.stream)
      : null;
  late final GoRouterRefreshStream? _inviteRefresh = widget.router == null
      ? GoRouterRefreshStream(_pendingInviteCubit.stream)
      : null;
  late final GoRouterRefreshStream? _locationRefresh = widget.router == null
      ? GoRouterRefreshStream(_locationCubit.stream)
      : null;
  late final GoRouterRefreshStream? _pushPermissionRefresh =
      widget.router == null
      ? GoRouterRefreshStream(_pushPermissionStatusCubit.stream)
      : null;
  late final UpdateRequiredNotifier? _updateRequired =
      getIt.isRegistered<UpdateRequiredNotifier>()
      ? getIt<UpdateRequiredNotifier>()
      : null;
  late final Listenable? _refreshListenable = widget.router == null
      ? Listenable.merge([
          _sessionRefresh,
          _circleRefresh,
          _inviteRefresh,
          _locationRefresh,
          _pushPermissionRefresh,
          _updateRequired,
        ])
      : null;
  late final GoRouter _router =
      widget.router ??
      createAppRouter(
        sessionBloc: _sessionBloc,
        authRepository: _authRepository,
        onboardingStatusCubit: _onboardingStatusCubit,
        circleOnboardingCubit: _circleOnboardingCubit,
        pendingInviteCubit: _pendingInviteCubit,
        pushPermissionStatusCubit: _pushPermissionStatusCubit,
        pushService: _pushService,
        refreshListenable: _refreshListenable,
        updateRequired: _updateRequired,
        circlesEnabled: _env?.circlesEnabled ?? false,
        enableDevTools: _env?.enableDevTools ?? false,
      );
  bool _pushInitialized = false;

  void _ensurePushInitialized(BuildContext context) {
    if (_pushInitialized || _pushService == null) return;
    final l10n = AppLocalizations.of(context);
    _pushInitialized = true;
    unawaited(_pushService.init(l10n: l10n, onNavigate: _handlePushNavigation));
  }

  void _handlePushNavigation(PushTapDestination destination) {
    if (!mounted) return;
    final notificationId = destination.notificationId;
    if (notificationId != null) {
      unawaited(_unreadCubit?.markRead(notificationId));
    }
    _router.go(destination.route);
    if (destination.expiredIncomingRequest) {
      final navContext = _router.routerDelegate.navigatorKey.currentContext;
      if (navContext != null && navContext.mounted) {
        NbSnackBar.show(
          navContext,
          navContext.l10n.requests_incoming_expired_toast,
        );
      }
    }
  }

  Future<void> _clearOnSignOut() async {
    _unreadCubit?.stop();
    await _pendingEmailCubit.clear();
    _circleOnboardingCubit.reset();
    await _circleOnboardingCubit.clear();
    await _pendingInviteCubit.clear();
    await _locationCubit.clear();
  }

  @override
  void dispose() {
    if (widget.router == null) {
      _router.dispose();
    }
    _locationRefresh?.dispose();
    _pushPermissionRefresh?.dispose();
    _sessionRefresh?.dispose();
    _circleRefresh?.dispose();
    _inviteRefresh?.dispose();
    unawaited(_unreadCubit?.close());
    unawaited(_locationCubit.close());
    unawaited(_pushPermissionStatusCubit.close());
    unawaited(_pendingInviteCubit.close());
    unawaited(_circleOnboardingCubit.close());
    unawaited(_emailLinkCubit.close());
    unawaited(_pendingEmailCubit.close());
    unawaited(_onboardingStatusCubit.close());
    unawaited(_sessionBloc.close());
    super.dispose();
  }

  Widget _wrapRealtime(Widget child) {
    if (!getIt.isRegistered<RealtimeClient>() ||
        !getIt.isRegistered<RealtimeLifecycleController>()) {
      return child;
    }
    return RealtimeScope(
      realtimeClient: getIt<RealtimeClient>(),
      lifecycleController: getIt<RealtimeLifecycleController>(),
      child: child,
    );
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
        BlocProvider<PushPermissionStatusCubit>.value(
          value: _pushPermissionStatusCubit,
        ),
        BlocProvider<CircleOnboardingCubit>.value(
          value: _circleOnboardingCubit,
        ),
        BlocProvider<PendingInviteCubit>.value(value: _pendingInviteCubit),
        BlocProvider<LocationCubit>.value(value: _locationCubit),
        if (_unreadCubit case final unreadCubit?)
          BlocProvider<UnreadNotificationsCubit>.value(value: unreadCubit),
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
        pendingInviteCubit: _pendingInviteCubit,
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
                _ensurePushInitialized(context);
                return MultiBlocListener(
                  listeners: [
                    BlocListener<SessionBloc, SessionState>(
                      listenWhen: (_, current) => current is SessionReady,
                      listener: (_, _) {
                        _unreadCubit?.start();
                        unawaited(_pushService?.onSessionReady());
                      },
                    ),
                    BlocListener<SessionBloc, SessionState>(
                      // Clear only on actual sign-out so a cold-start email
                      // link can still read the persisted pending email.
                      // Keep theme, onboarding-seen, and push-permission flag.
                      listenWhen: clearsPendingEmail,
                      listener: (_, _) => unawaited(_clearOnSignOut()),
                    ),
                    BlocListener<EmailLinkCubit, EmailLinkState>(
                      listener: (context, linkState) {
                        switch (linkState) {
                          case EmailLinkNeedsEmail():
                            _router.go(AppRoutes.signInLinkConfirm);
                          case EmailLinkInvalid():
                            _router.go(AppRoutes.signInLinkInvalid);
                          case EmailLinkError(:final failure):
                            NbSnackBar.show(
                              context,
                              failureMessage(
                                context.l10n,
                                failure,
                                supportEmail: AppContact.supportEmail,
                              ),
                            );
                          case EmailLinkSucceeded():
                            // Same account as a failed start: no account
                            // change is emitted, so ask for the retry.
                            _sessionBloc.add(const SessionRetryRequested());
                          case EmailLinkIdle() || EmailLinkSubmitting():
                            break;
                        }
                      },
                    ),
                  ],
                  child: _wrapRealtime(
                    NbTextScaleClamp(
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

final class _PushSignOutAuthRepository implements AuthRepository {
  const new({required this._inner, required this.onBeforeSignOut});

  final AuthRepository _inner;
  final Future<void> Function() onBeforeSignOut;

  @override
  Stream<AuthAccount?> accountChanges() => _inner.accountChanges();

  @override
  AuthAccount? get currentAccount => _inner.currentAccount;

  @override
  Future<Result<void, AppFailure>> signInWithGoogle() =>
      _inner.signInWithGoogle();

  @override
  Future<Result<void, AppFailure>> sendEmailLink(String email) =>
      _inner.sendEmailLink(email);

  @override
  bool isEmailSignInLink(Uri link) => _inner.isEmailSignInLink(link);

  @override
  Future<Result<void, AppFailure>> signInWithEmailLink({
    required String email,
    required Uri link,
  }) => _inner.signInWithEmailLink(email: email, link: link);

  @override
  Future<void> signOut() async {
    // Unregistering the device token is best effort: offline or while the
    // server is waking up it must not hold the user on the logout screen.
    try {
      await onBeforeSignOut().timeout(_unregisterTimeout);
    } on Object {
      // Ignored: the 60-day token TTL cleans up a token that stays behind.
    }
    await _inner.signOut();
  }
}

/// Longest wait for the device-token unregister before signing out anyway.
const Duration _unregisterTimeout = Duration(seconds: 3);
