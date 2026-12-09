import 'package:go_router/go_router.dart';
import 'package:nearbae/features/home/presentation/pages/home_placeholder_page.dart';

/// Creates the application [GoRouter].
GoRouter createAppRouter() => GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomePlaceholderPage(),
    ),
  ],
);
