import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/features/home/presentation/pages/home_placeholder_page.dart';
import 'package:nearbae/features/legal/domain/legal_document.dart';
import 'package:nearbae/features/legal/presentation/pages/legal_acceptance_page.dart';
import 'package:nearbae/features/legal/presentation/pages/legal_document_page.dart';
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
          path: AppRoutes.legalAccept,
          builder: (context, state) => LegalAcceptancePage(
            isUpdate: state.uri.queryParameters['update'] == '1',
            onOpenDocument: (d) => context.push(
              d == LegalDocument.terms
                  ? AppRoutes.legalTerms
                  : AppRoutes.legalPrivacy,
            ),
            onAccepted: () {
              // TODO(phase-2-A3): submit acceptance via SessionBloc and
              // continue onboarding.
            },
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
          path: AppRoutes.home,
          builder: (context, state) => const HomePlaceholderPage(),
        ),
      ],
    );
