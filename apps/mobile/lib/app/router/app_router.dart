import 'dart:async';

import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/app/router/session_redirect.dart';
import 'package:nearbae/core/config/app_contact.dart';
import 'package:nearbae/core/di/injection.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/failure_message.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/observability/analytics.dart';
import 'package:nearbae/core/observability/analytics_events.dart';
import 'package:nearbae/core/platform/link_launcher.dart';
import 'package:nearbae/core/platform/mail_app_launcher.dart';
import 'package:nearbae/core/push/push_service.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/core/status/update_required_notifier.dart';
import 'package:nearbae/features/account/presentation/cubit/delete_account_cubit.dart';
import 'package:nearbae/features/account/presentation/pages/account_suspended_page.dart';
import 'package:nearbae/features/account/presentation/pages/delete_account_page.dart';
import 'package:nearbae/features/auth/domain/auth_repository.dart';
import 'package:nearbae/features/auth/presentation/cubit/email_link_cubit.dart';
import 'package:nearbae/features/auth/presentation/cubit/email_link_send_cubit.dart';
import 'package:nearbae/features/auth/presentation/cubit/sign_in_cubit.dart';
import 'package:nearbae/features/auth/presentation/pages/check_email_page.dart';
import 'package:nearbae/features/auth/presentation/pages/email_entry_page.dart';
import 'package:nearbae/features/auth/presentation/pages/link_confirm_email_page.dart';
import 'package:nearbae/features/auth/presentation/pages/link_invalid_page.dart';
import 'package:nearbae/features/auth/presentation/pages/sign_in_page.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae/features/circles/presentation/bloc/circle_search_bloc.dart';
import 'package:nearbae/features/circles/presentation/cubit/circle_onboarding_cubit.dart';
import 'package:nearbae/features/circles/presentation/cubit/invite_cubit.dart';
import 'package:nearbae/features/circles/presentation/cubit/join_circle_cubit.dart';
import 'package:nearbae/features/circles/presentation/cubit/pending_invite_cubit.dart';
import 'package:nearbae/features/circles/presentation/cubit/request_circle_cubit.dart';
import 'package:nearbae/features/circles/presentation/pages/choose_circle_page.dart';
import 'package:nearbae/features/circles/presentation/pages/invite_friends_page.dart';
import 'package:nearbae/features/circles/presentation/pages/request_circle_page.dart';
import 'package:nearbae/features/circles/presentation/pages/verify_circle_page.dart';
import 'package:nearbae/features/dev/presentation/cubit/dev_menu_cubit.dart';
import 'package:nearbae/features/dev/presentation/pages/dev_menu_page.dart';
import 'package:nearbae/features/group/data/delivery_app_launcher.dart';
import 'package:nearbae/features/group/data/group_chat_stream.dart';
import 'package:nearbae/features/group/domain/chat_outbox.dart';
import 'package:nearbae/features/group/domain/chat_repository.dart';
import 'package:nearbae/features/group/presentation/bloc/group_bloc.dart';
import 'package:nearbae/features/group/presentation/chat/chat_bloc.dart';
import 'package:nearbae/features/group/presentation/pages/group_page.dart';
import 'package:nearbae/features/help/presentation/pages/help_safety_page.dart';
import 'package:nearbae/features/help/presentation/pages/open_source_page.dart';
import 'package:nearbae/features/help/presentation/pages/update_required_page.dart';
import 'package:nearbae/features/home/presentation/pages/home_page.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/intent/presentation/cubit/intent_sheet_cubit.dart';
import 'package:nearbae/features/intent/presentation/cubit/live_intent_cubit.dart';
import 'package:nearbae/features/intent/presentation/pages/intent_sheet.dart';
import 'package:nearbae/features/legal/domain/legal_document.dart';
import 'package:nearbae/features/legal/presentation/pages/legal_acceptance_page.dart';
import 'package:nearbae/features/legal/presentation/pages/legal_document_page.dart';
import 'package:nearbae/features/location/domain/location_service.dart';
import 'package:nearbae/features/location/presentation/cubit/location_cubit.dart';
import 'package:nearbae/features/location/presentation/pages/set_location_page.dart';
import 'package:nearbae/features/match/presentation/cubit/match_cubit.dart';
import 'package:nearbae/features/match/presentation/pages/match_page.dart';
import 'package:nearbae/features/nearby/presentation/bloc/nearby_bloc.dart';
import 'package:nearbae/features/nearby/presentation/pages/nearby_page.dart';
import 'package:nearbae/features/nearby/presentation/widgets/nearby_results_view.dart';
import 'package:nearbae/features/notifications/presentation/cubit/inbox_cubit.dart';
import 'package:nearbae/features/notifications/presentation/pages/inbox_page.dart';
import 'package:nearbae/features/onboarding/presentation/cubit/onboarding_status_cubit.dart';
import 'package:nearbae/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:nearbae/features/onboarding/presentation/pages/splash_page.dart';
import 'package:nearbae/features/orders/presentation/cubit/order_history_cubit.dart';
import 'package:nearbae/features/orders/presentation/pages/order_history_page.dart';
import 'package:nearbae/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:nearbae/features/profile/presentation/pages/profile_page.dart';
import 'package:nearbae/features/profile/presentation/pages/profile_setup_page.dart';
import 'package:nearbae/features/push_permission/presentation/cubit/push_permission_status_cubit.dart';
import 'package:nearbae/features/push_permission/presentation/pages/push_permission_page.dart';
import 'package:nearbae/features/ratings/presentation/cubit/rating_cubit.dart';
import 'package:nearbae/features/ratings/presentation/pages/rating_page.dart';
import 'package:nearbae/features/requests/presentation/cubit/incoming_request_cubit.dart';
import 'package:nearbae/features/requests/presentation/cubit/outgoing_requests_cubit.dart';
import 'package:nearbae/features/requests/presentation/pages/incoming_request_page.dart';
import 'package:nearbae/features/requests/presentation/widgets/incoming_request_listener.dart';
import 'package:nearbae/features/safety/presentation/cubit/blocked_users_cubit.dart';
import 'package:nearbae/features/safety/presentation/pages/blocked_users_page.dart';
import 'package:nearbae/features/session/presentation/bloc/session_bloc.dart';
import 'package:nearbae/features/session/presentation/bloc/session_event.dart';
import 'package:nearbae/features/session/presentation/bloc/session_state.dart';
import 'package:nearbae/features/settings/presentation/cubit/notification_settings_cubit.dart';
import 'package:nearbae/features/settings/presentation/pages/notification_settings_page.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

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
  CircleOnboardingCubit? circleOnboardingCubit,
  LocationCubit? locationCubit,
  PendingInviteCubit? pendingInviteCubit,
  PushPermissionStatusCubit? pushPermissionStatusCubit,
  PushService? pushService,
  Listenable? refreshListenable,
  UpdateRequiredNotifier? updateRequired,
  OpenMailApp openMail = openMailApp,
  String initialLocation = AppRoutes.splash,
  bool circlesEnabled = false,
  bool enableDevTools = false,
}) {
  final isCirclesEnabled = circlesEnabled;
  final isDevToolsEnabled = !kReleaseMode && enableDevTools;
  Future<void>? pendingRefresh;
  Future<void> refreshSession() {
    final existing = pendingRefresh;
    if (existing != null) return existing;
    final completer = Completer<void>();
    final future = completer.future.timeout(
      const Duration(seconds: 5),
      onTimeout: () {},
    );
    pendingRefresh = future;
    sessionBloc.add(SessionRefreshRequested(completer: completer));
    unawaited(
      future.whenComplete(() {
        if (identical(pendingRefresh, future)) {
          pendingRefresh = null;
        }
      }),
    );
    return future;
  }

  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final circleSkipped =
          circleOnboardingCubit?.skipped ??
          _maybeRead<CircleOnboardingCubit>(context)?.skipped ??
          false;
      final location = locationCubit ?? _maybeRead<LocationCubit>(context);
      final hasLocation = location?.hasLocation ?? false;
      final locationSkipped = location?.skipped ?? false;
      final pendingCode =
          pendingInviteCubit?.state ??
          _maybeRead<PendingInviteCubit>(context)?.state;
      final pushPermissionPrompted =
          pushPermissionStatusCubit?.state ??
          _maybeRead<PushPermissionStatusCubit>(context)?.state ??
          true;
      return resolveOnboardingRedirect(
        location: state.uri.path,
        session: sessionBloc.state,
        onboardingSeen: onboardingStatusCubit.state,
        circlesEnabled: isCirclesEnabled,
        circleSkipped: circleSkipped,
        hasLocation: hasLocation,
        locationSkipped: locationSkipped,
        pendingInviteCode: pendingCode,
        pushPermissionPrompted: pushPermissionPrompted,
        updateRequired: updateRequired?.value ?? false,
      );
    },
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
          create: (_) => SignInCubit(
            authRepository,
            onSignedIn: () {
              sessionBloc.add(const SessionRetryRequested());
              if (getIt.isRegistered<AnalyticsService>()) {
                unawaited(
                  getIt<AnalyticsService>().logEvent(AnalyticsEvents.signIn, {
                    'method': 'google',
                  }),
                );
              }
            },
          ),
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
      if (isCirclesEnabled) ...[
        GoRoute(
          path: AppRoutes.circles,
          builder: (context, state) {
            final near = _maybeRead<LocationCubit>(context)
                ?.state
                .savedLocation
                ?.point;
            return BlocProvider<CircleSearchBloc>(
              create: (_) =>
                  getIt<CircleSearchBloc>()
                    ..add(CircleSearchEvent.started(near: near)),
              child: ChooseCirclePage(
                onSkip: () {
                  context.read<CircleOnboardingCubit>().skip();
                  final location = context.read<LocationCubit>();
                  context.go(
                    _nextOnboardingRoute(
                      session: context.read<SessionBloc>().state,
                      onboardingSeen: context
                          .read<OnboardingStatusCubit>()
                          .state,
                      circlesEnabled: isCirclesEnabled,
                      circleSkipped: true,
                      hasLocation: location.hasLocation,
                      locationSkipped: location.skipped,
                    ),
                  );
                },
                onCircleSelected: (circle) {
                  final uri = Uri(
                    path: AppRoutes.circlesVerify,
                    queryParameters: <String, String>{
                      'circleId': circle.id,
                      'name': circle.name,
                    },
                  );
                  context.go(uri.toString());
                },
                onRequestCircle: () => context.go(AppRoutes.circlesRequest),
                onBack: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    final canContinueLocation = context
                        .read<LocationCubit>()
                        .canContinue;
                    context.go(
                      canContinueLocation ? AppRoutes.home : AppRoutes.location,
                    );
                  }
                },
              ),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.circlesRequest,
          builder: (context, state) {
            void handleBack() {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.circles);
              }
            }

            return PopScope(
              canPop: false,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop) handleBack();
              },
              child: BlocProvider<RequestCircleCubit>(
                create: (_) => getIt<RequestCircleCubit>(),
                child: RequestCirclePage(
                  onCreated: (myCircle) {
                    unawaited(refreshSession());
                    context.go(
                      AppRoutes.circlesInvitePath(
                        myCircle.circle.id,
                        name: myCircle.circle.name,
                      ),
                    );
                  },
                  onBack: handleBack,
                ),
              ),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.circlesVerify,
          builder: (context, state) {
            final qp = state.uri.queryParameters;
            final pendingCode = _maybeRead<PendingInviteCubit>(context)?.state;
            final initialCode = qp['code'] ?? pendingCode;
            void handleBack() {
              unawaited(
                _maybeRead<PendingInviteCubit>(context)?.clear() ??
                    Future<void>.value(),
              );
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.circles);
              }
            }

            return PopScope(
              canPop: false,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop) handleBack();
              },
              child: BlocProvider<JoinCircleCubit>(
                create: (_) => getIt<JoinCircleCubit>(),
                child: VerifyCirclePage(
                  circleId: qp['circleId'],
                  circleName: qp['name'],
                  initialCode: initialCode,
                  onJoined: (_) => unawaited(
                    _awaitRefreshAndGo(
                      context,
                      refresh: refreshSession,
                      clearPendingInvite: true,
                      circlesEnabled: isCirclesEnabled,
                    ),
                  ),
                  onBack: handleBack,
                ),
              ),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.circlesInvite,
          builder: (context, state) {
            final circleId = state.pathParameters['circleId'] ?? '';
            final name = state.uri.queryParameters['name'] ?? '';
            void handleBack() {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.circles);
              }
            }

            return PopScope(
              canPop: false,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop) handleBack();
              },
              child: BlocProvider<InviteCubit>(
                create: (_) {
                  final cubit = getIt<InviteCubit>();
                  unawaited(cubit.load(circleId));
                  return cubit;
                },
                child: InviteFriendsPage(
                  circleId: circleId,
                  circleName: name,
                  onDone: () {
                    final sessionState = context.read<SessionBloc>().state;
                    final alreadyVerified =
                        sessionState is SessionReady &&
                        sessionState.user.verified;
                    if (alreadyVerified) {
                      final circleSkipped = context
                          .read<CircleOnboardingCubit>()
                          .skipped;
                      final location = context.read<LocationCubit>();
                      context.go(
                        _nextOnboardingRoute(
                          session: sessionState,
                          onboardingSeen: context
                              .read<OnboardingStatusCubit>()
                              .state,
                          circlesEnabled: isCirclesEnabled,
                          circleSkipped: circleSkipped,
                          hasLocation: location.hasLocation,
                          locationSkipped: location.skipped,
                        ),
                      );
                      return;
                    }
                    unawaited(
                      _awaitRefreshAndGo(
                        context,
                        refresh: refreshSession,
                        clearPendingInvite: false,
                        circlesEnabled: isCirclesEnabled,
                      ),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ],
      GoRoute(
        path: AppRoutes.location,
        builder: (context, state) {
          final onBack = context.canPop() ? () => context.pop() : null;
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) onBack?.call();
            },
            child: SetLocationPage(
              onSaved: () {
                final circleSkipped = context
                    .read<CircleOnboardingCubit>()
                    .skipped;
                final location = context.read<LocationCubit>();
                context.go(
                  _nextOnboardingRoute(
                    session: context.read<SessionBloc>().state,
                    onboardingSeen: context.read<OnboardingStatusCubit>().state,
                    circlesEnabled: isCirclesEnabled,
                    circleSkipped: circleSkipped,
                    hasLocation: true,
                    locationSkipped: location.skipped,
                  ),
                );
              },
              onSkip: () {
                context.read<LocationCubit>().skip();
                context.go(AppRoutes.home);
              },
              onBack: onBack,
            ),
          );
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            _MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) {
                  Widget buildHome(BuildContext homeContext) => HomePage(
                    circlesEnabled: isCirclesEnabled,
                    onOpenDevMenu: isDevToolsEnabled
                        ? () => unawaited(homeContext.push(AppRoutes.devMenu))
                        : null,
                    onOpenNearby: () => _openNearbyFromHome(homeContext),
                    onStartSearching: () =>
                        unawaited(_startSearchingFromHome(homeContext)),
                    onEditIntent: (intent) =>
                        unawaited(_editIntentFromHome(homeContext, intent)),
                  );

                  if (!getIt.isRegistered<LiveIntentCubit>()) {
                    return Builder(builder: buildHome);
                  }

                  return BlocProvider<LiveIntentCubit>(
                    create: (_) {
                      final cubit = getIt<LiveIntentCubit>();
                      unawaited(cubit.load());
                      return cubit;
                    },
                    child: Builder(builder: buildHome),
                  );
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.nearby,
                builder: (context, state) {
                  final renewOnOpen = state.uri.queryParameters['renew'] == '1';
                  return MultiBlocProvider(
                    providers: [
                      BlocProvider<LiveIntentCubit>(
                        create: (_) {
                          final cubit = getIt<LiveIntentCubit>();
                          unawaited(cubit.load());
                          return cubit;
                        },
                      ),
                      BlocProvider<NearbyBloc>(
                        create: (_) => getIt<NearbyBloc>(),
                      ),
                      BlocProvider<OutgoingRequestsCubit>(
                        create: (_) {
                          final cubit = getIt<OutgoingRequestsCubit>();
                          unawaited(cubit.loadPending());
                          return cubit;
                        },
                      ),
                    ],
                    child: _NearbyRouteScope(renewOnOpen: renewOnOpen),
                  );
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.incomingRequest,
        builder: (context, state) {
          final requestId = state.pathParameters['requestId'] ?? '';
          return BlocProvider<IncomingRequestCubit>(
            create: (_) {
              final cubit = getIt<IncomingRequestCubit>();
              unawaited(cubit.load(requestId));
              return cubit;
            },
            child: IncomingRequestPage(requestId: requestId),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.match,
        builder: (context, state) {
          final groupId = state.pathParameters['groupId'] ?? '';
          return BlocProvider<MatchCubit>(
            key: ValueKey(groupId),
            create: (_) {
              // Home offers "Open your group" from the session.
              sessionBloc.add(const SessionRefreshRequested());
              final cubit = getIt<MatchCubit>();
              unawaited(cubit.load(groupId));
              return cubit;
            },
            child: MatchPage(groupId: groupId),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.group,
        builder: (context, state) {
          final groupId = state.pathParameters['groupId'] ?? '';
          final userId = switch (sessionBloc.state) {
            SessionReady(:final user) => user.id,
            _ => '',
          };
          final realtime = getIt<RealtimeClient>();
          return MultiBlocProvider(
            key: ValueKey(groupId),
            providers: [
              BlocProvider<GroupBloc>(
                create: (_) => getIt<GroupBloc>()
                  ..add(
                    GroupEvent.started(groupId: groupId, currentUserId: userId),
                  ),
              ),
              BlocProvider<ChatBloc>(
                create: (_) => ChatBloc(
                  chatRepository: getIt<ChatRepository>(),
                  outboxStore: getIt<OutboxStore>(),
                  groupId: groupId,
                  myUserId: userId,
                  incoming: groupChatMessages(realtime, groupId),
                  reconnected: realtime.onConnected,
                )..add(const ChatEvent.load()),
              ),
            ],
            // Entering or ending a group changes the session's active group
            // and savings, which Home shows.
            child: BlocListener<GroupBloc, GroupState>(
              listenWhen: (previous, current) =>
                  previous.runtimeType != current.runtimeType &&
                  (current is GroupReady || current is GroupEnded),
              listener: (_, _) =>
                  sessionBloc.add(const SessionRefreshRequested()),
              child: GroupPage(
                groupId: groupId,
                currentUserId: userId,
                deliveryAppLauncher: getIt<DeliveryAppLauncher>(),
              ),
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.rating,
        builder: (context, state) {
          final promptId = state.pathParameters['promptId'] ?? '';
          return BlocProvider<RatingCubit>(
            key: ValueKey(promptId),
            create: (_) {
              final cubit = getIt<RatingCubit>();
              unawaited(cubit.load(promptId));
              return cubit;
            },
            child: RatingPage(promptId: promptId),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.orders,
        builder: (context, state) => BlocProvider<OrderHistoryCubit>(
          create: (_) {
            final cubit = getIt<OrderHistoryCubit>();
            unawaited(cubit.load());
            return cubit;
          },
          child: const OrderHistoryPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) => BlocProvider<InboxCubit>(
          create: (_) {
            final cubit = getIt<InboxCubit>();
            unawaited(cubit.load());
            return cubit;
          },
          child: const InboxPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.notificationSettings,
        builder: (context, state) => BlocProvider<NotificationSettingsCubit>(
          create: (_) {
            final cubit = getIt<NotificationSettingsCubit>();
            unawaited(cubit.load());
            return cubit;
          },
          child: const NotificationSettingsPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.profileEdit,
        builder: (context, state) => const EditProfilePage(),
      ),
      GoRoute(
        path: AppRoutes.blockedUsers,
        builder: (context, state) => BlocProvider<BlockedUsersCubit>(
          create: (_) {
            final cubit = getIt<BlockedUsersCubit>();
            unawaited(cubit.load());
            return cubit;
          },
          child: const BlockedUsersPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.deleteAccount,
        builder: (context, state) => BlocProvider<DeleteAccountCubit>(
          create: (_) => getIt<DeleteAccountCubit>(),
          child: const DeleteAccountPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.accountSuspended,
        builder: (context, state) =>
            AccountSuspendedPage(launcher: getIt<LinkLauncher>()),
      ),
      GoRoute(
        path: AppRoutes.updateRequired,
        builder: (context, state) =>
            UpdateRequiredPage(launcher: getIt<LinkLauncher>()),
      ),
      GoRoute(
        path: AppRoutes.help,
        builder: (context, state) =>
            HelpSafetyPage(launcher: getIt<LinkLauncher>()),
      ),
      GoRoute(
        path: AppRoutes.openSource,
        builder: (context, state) =>
            OpenSourcePage(launcher: getIt<LinkLauncher>()),
      ),
      GoRoute(
        path: AppRoutes.pushPermission,
        builder: (context, state) {
          final statusCubit =
              pushPermissionStatusCubit ??
              _maybeRead<PushPermissionStatusCubit>(context);
          final resolvedPushService =
              pushService ??
              (getIt.isRegistered<PushService>() ? getIt<PushService>() : null);
          return PushPermissionPage(
            onAllow: () => unawaited(() async {
              await resolvedPushService?.requestPermission();
              statusCubit?.markPrompted();
            }()),
            onNotNow: () => statusCubit?.markPrompted(),
          );
        },
      ),
      if (isDevToolsEnabled)
        GoRoute(
          path: AppRoutes.devMenu,
          builder: (context, state) => BlocProvider<DevMenuCubit>(
            create: (_) => getIt<DevMenuCubit>(),
            child: DevMenuPage(
              onBack: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRoutes.home);
                }
              },
            ),
          ),
        ),
    ],
  );
}

T? _maybeRead<T>(BuildContext context) {
  try {
    return context.read<T>();
  } on ProviderNotFoundException {
    return null;
  }
}

String _nextOnboardingRoute({
  required SessionState session,
  required bool onboardingSeen,
  required bool circlesEnabled,
  required bool circleSkipped,
  required bool hasLocation,
  required bool locationSkipped,
}) =>
    resolveOnboardingRedirect(
      location: AppRoutes.home,
      session: session,
      onboardingSeen: onboardingSeen,
      circlesEnabled: circlesEnabled,
      circleSkipped: circleSkipped,
      hasLocation: hasLocation,
      locationSkipped: locationSkipped,
    ) ??
    AppRoutes.home;

Future<void> _awaitRefreshAndGo(
  BuildContext context, {
  required Future<void> Function() refresh,
  required bool clearPendingInvite,
  required bool circlesEnabled,
}) async {
  final sessionBloc = context.read<SessionBloc>();
  final onboardingStatusCubit = context.read<OnboardingStatusCubit>();
  final circleOnboardingCubit = context.read<CircleOnboardingCubit>();
  final locationCubit = context.read<LocationCubit>();
  final pendingInviteCubit = clearPendingInvite
      ? _maybeRead<PendingInviteCubit>(context)
      : null;
  final router = GoRouter.of(context);

  if (pendingInviteCubit != null) {
    unawaited(pendingInviteCubit.clear());
  }
  await refresh();
  if (!context.mounted) return;
  router.go(
    _nextOnboardingRoute(
      session: sessionBloc.state,
      onboardingSeen: onboardingStatusCubit.state,
      circlesEnabled: circlesEnabled,
      circleSkipped: circleOnboardingCubit.skipped,
      hasLocation: locationCubit.hasLocation,
      locationSkipped: locationCubit.skipped,
    ),
  );
}

bool _didActionFail(SessionState previous, SessionState current) {
  if (current is! SessionReady || current.actionFailure == null) return false;
  if (previous is! SessionReady) return true;
  return previous.actionFailure != current.actionFailure;
}

void _showFailureSnackBar(BuildContext context, AppFailure failure) {
  NbSnackBar.show(
    context,
    failureMessage(
      context.l10n,
      failure,
      supportEmail: AppContact.supportEmail,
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
  final snackBar = NbSnackBar.build(
    context,
    message: context.l10n.auth_check_no_mail_app,
  );
  if (await openMail()) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(snackBar);
}

void _openNearbyFromHome(BuildContext context) {
  context.go(AppRoutes.nearby);
}

class _MainShell extends StatelessWidget {
  const new({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.nbColors;
    final currentIndex = navigationShell.currentIndex;

    return Scaffold(
      // Mounted once for all tabs: the indexed stack keeps every branch alive,
      // so a listener per page would push the incoming screen twice.
      body: IncomingRequestListener(
        child: NbFadeThrough(trigger: currentIndex, child: navigationShell),
      ),
      bottomNavigationBar: NbBottomNav(
        currentIndex: currentIndex,
        activeColor: currentIndex == 0 ? colors.textPrimary : colors.bgAccent,
        onTap: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == currentIndex,
        ),
        items: [
          NbBottomNavItem(icon: NbIcons.home, label: l10n.nav_home),
          NbBottomNavItem(icon: NbIcons.mapPin, label: l10n.nav_nearby),
          NbBottomNavItem(icon: NbIcons.user, label: l10n.nav_profile),
        ],
      ),
    );
  }
}

Future<void> _startSearchingFromHome(BuildContext context) async {
  final intent = await _openIntentSheet(context);
  if (intent == null || !context.mounted) return;
  final liveCubit = _maybeRead<LiveIntentCubit>(context);
  if (liveCubit != null && !liveCubit.isClosed) {
    liveCubit.setIntent(intent);
  }
  _openNearbyFromHome(context);
}

Future<void> _editIntentFromHome(
  BuildContext context,
  LiveIntent intent,
) async {
  final updated = await _openIntentSheet(context, editing: intent);
  if (updated == null || !context.mounted) return;
  final liveCubit = _maybeRead<LiveIntentCubit>(context);
  if (liveCubit != null && !liveCubit.isClosed) {
    liveCubit.setIntent(updated);
  }
}

/// Longest wait for the profile that names the user's current group.
const Duration _activeGroupLookupTimeout = Duration(seconds: 10);

/// Opens the group the user is in, asking the server which one when the
/// session does not know it yet. Goes Home when there is none any more.
Future<void> _openActiveGroup(BuildContext context) async {
  final session = context.read<SessionBloc>();
  String? activeGroupId() => switch (session.state) {
    SessionReady(:final user) => user.activeGroupId,
    _ => null,
  };
  if (activeGroupId() == null) {
    final refreshed = Completer<void>();
    session.add(SessionRefreshRequested(completer: refreshed));
    // The event is dropped while another refresh runs, hence the timeout.
    await refreshed.future.timeout(_activeGroupLookupTimeout, onTimeout: () {});
    if (!context.mounted) return;
  }
  final groupId = activeGroupId();
  if (groupId == null) {
    context.go(AppRoutes.home);
    return;
  }
  unawaited(context.push(AppRoutes.group.replaceFirst(':groupId', groupId)));
}

Future<LiveIntent?> _openIntentSheet(
  BuildContext context, {
  LiveIntent? editing,
  LiveIntent? postAgainFrom,
}) async {
  final savedLocation = _maybeRead<LocationCubit>(context)?.state.savedLocation;
  final locationService = getIt.isRegistered<LocationService>()
      ? getIt<LocationService>()
      : null;
  final cubit = getIt<IntentSheetCubit>();
  if (editing != null) {
    cubit.initForEdit(editing, savedLocation: savedLocation);
  } else if (postAgainFrom != null) {
    cubit
      ..initForCreate(savedLocation: savedLocation)
      ..setPlatform(postAgainFrom.platform)
      ..setCartValueInr(postAgainFrom.cartValueInr)
      ..setFreeDeliveryGapInr(postAgainFrom.freeDeliveryGapInr)
      ..setRadiusM(postAgainFrom.radiusM);
  } else {
    cubit.initForCreate(savedLocation: savedLocation);
  }

  try {
    return await showModalBottomSheet<LiveIntent>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => BlocProvider<IntentSheetCubit>.value(
        value: cubit,
        child: IntentSheet(
          onClose: () => Navigator.of(sheetContext).pop(),
          onSubmitted: (intent) => Navigator.of(sheetContext).pop(intent),
          onOpenGroup: () {
            Navigator.of(sheetContext).pop();
            unawaited(_openActiveGroup(context));
          },
          onOpenAppSettings: () => unawaited(
            locationService?.openAppSettings() ?? Future<void>.value(),
          ),
          onOpenLocationSettings: () => unawaited(
            locationService?.openLocationSettings() ?? Future<void>.value(),
          ),
        ),
      ),
    );
  } finally {
    await cubit.close();
  }
}

class _NearbyRouteScope extends StatefulWidget {
  const new({required this.renewOnOpen});

  final bool renewOnOpen;

  @override
  State<_NearbyRouteScope> createState() => _NearbyRouteScopeState();
}

class _NearbyRouteScopeState extends State<_NearbyRouteScope> {
  bool _nearbyStarted = false;
  bool _renewTriggered = false;
  String? _lastIntentId;
  StreamSubscription<LiveIntent>? _widenedSub;

  @override
  void initState() {
    super.initState();
    // Auto-widen changes the intent's radius on the server; keep the live strip
    // in step so a later Edit starts from the widened range (ADR 0031).
    _widenedSub = context.read<NearbyBloc>().intentWidened.listen((intent) {
      if (mounted) context.read<LiveIntentCubit>().setIntent(intent);
    });
  }

  @override
  void dispose() {
    unawaited(_widenedSub?.cancel());
    super.dispose();
  }

  GeoPoint _fallbackPoint(BuildContext context) =>
      _maybeRead<LocationCubit>(context)?.state.savedLocation?.point ??
      const GeoPoint(lat: 0, lng: 0);

  void _startNearby(
    BuildContext context, {
    required String intentId,
    required RadiusM radius,
  }) {
    _nearbyStarted = true;
    _lastIntentId = intentId;
    context.read<NearbyBloc>().add(
      NearbyEvent.started(
        intentId: intentId,
        initialRadius: radius,
        at: _fallbackPoint(context),
      ),
    );
  }

  Future<void> _openCreateOrPostAgain(
    BuildContext context, {
    LiveIntent? previous,
  }) async {
    final intent = await _openIntentSheet(context, postAgainFrom: previous);
    if (intent == null || !context.mounted) return;
    context.read<LiveIntentCubit>().setIntent(intent);
    _startNearby(context, intentId: intent.id, radius: intent.radiusM);
  }

  Future<void> _openEdit(BuildContext context, LiveIntent intent) async {
    final updated = await _openIntentSheet(context, editing: intent);
    if (updated == null || !context.mounted) return;
    context.read<LiveIntentCubit>().setIntent(updated);
    _startNearby(context, intentId: updated.id, radius: updated.radiusM);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LiveIntentCubit, LiveIntentState>(
      listener: (context, state) {
        switch (state) {
          case LiveIntentActive(:final intent):
            if (widget.renewOnOpen && !_renewTriggered) {
              _renewTriggered = true;
              unawaited(context.read<LiveIntentCubit>().renew());
            }
            if (!_nearbyStarted || _lastIntentId != intent.id) {
              _startNearby(
                context,
                intentId: intent.id,
                radius: intent.radiusM,
              );
            }
          case LiveIntentNone() ||
              LiveIntentOffline() ||
              LiveIntentServerWaking() ||
              LiveIntentBlocked() ||
              LiveIntentFailure():
            if (!_nearbyStarted) {
              _startNearby(context, intentId: '', radius: RadiusM.m50);
            }
          case LiveIntentInitial() || LiveIntentLoading() || LiveIntentEnded():
            break;
        }
      },
      child: NearbyPage(
        hasOutgoingRequests: true,
        onPersonTap: (person) => unawaited(
          showNearbyPersonAskSheet(
            context,
            person,
            onAsk: () => unawaited(
              context.read<OutgoingRequestsCubit>().ask(person.intentId),
            ),
          ),
        ),
        onOpenGroup: () => unawaited(_openActiveGroup(context)),
        onCreateIntent: () => unawaited(_openCreateOrPostAgain(context)),
        onEditIntent: (intent) => unawaited(_openEdit(context, intent)),
        onPostAgain: (previous) =>
            unawaited(_openCreateOrPostAgain(context, previous: previous)),
        onWaitInBackground: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go(AppRoutes.home);
          }
        },
      ),
    );
  }
}
