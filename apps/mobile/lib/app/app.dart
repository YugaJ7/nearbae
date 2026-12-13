import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/app/router/app_router.dart';
import 'package:nearbae/app/theme/theme_cubit.dart';
import 'package:nearbae/app/widgets/connecting_banner.dart';
import 'package:nearbae/core/di/injection.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/status/server_status_cubit.dart';
import 'package:nearbae/features/auth/domain/auth_repository.dart';
import 'package:nearbae/features/auth/presentation/cubit/email_link_send_cubit.dart';
import 'package:nearbae/features/onboarding/presentation/cubit/onboarding_status_cubit.dart';
import 'package:nearbae/features/session/domain/session_repository.dart';
import 'package:nearbae/features/session/presentation/bloc/session_bloc.dart';
import 'package:nearbae/features/session/presentation/bloc/session_event.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Root Nearbae application widget.
class NearbaeApp extends StatefulWidget {
  const new({super.key, this.router});

  /// Optional router override for tests.
  final GoRouter? router;

  @override
  State<NearbaeApp> createState() => _NearbaeAppState();
}

class _NearbaeAppState extends State<NearbaeApp> {
  late final AuthRepository _authRepository = getIt<AuthRepository>();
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
        BlocProvider<EmailLinkSendCubit>(
          create: (_) => EmailLinkSendCubit(_authRepository),
        ),
      ],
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
              return NbTextScaleClamp(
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
              );
            },
          );
        },
      ),
    );
  }
}
