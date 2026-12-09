import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/features/home/presentation/pages/home_placeholder_page.dart';
import 'package:nearbae/features/onboarding/presentation/cubit/onboarding_status_cubit.dart';
import 'package:nearbae/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:nearbae/features/onboarding/presentation/pages/splash_page.dart';

/// Creates the application [GoRouter] starting at [initialLocation].
GoRouter createAppRouter({String initialLocation = AppRoutes.splash}) =>
    GoRouter(
      initialLocation: initialLocation,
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
          // TODO(phase-2-A4): replace with SignInPage.
          builder: (context, state) => const HomePlaceholderPage(),
        ),
        GoRoute(
          path: AppRoutes.home,
          builder: (context, state) => const HomePlaceholderPage(),
        ),
      ],
    );
