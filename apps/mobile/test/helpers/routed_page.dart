import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// [page] at `/page`, in an app where every other location renders its path as
/// text (`at:/profile`), so tests can see where a screen navigates.
Widget routedPage(
  Widget page, {
  double textScale = 1,
  ThemeData? theme,
  Widget Function(Widget child)? wrap,
}) {
  final app = MaterialApp.router(
    debugShowCheckedModeBanner: false,
    theme: theme ?? NbTheme.light(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        disableAnimations: true,
        textScaler: TextScaler.linear(textScale),
      ),
      child: child!,
    ),
    routerConfig: GoRouter(
      initialLocation: '/page',
      routes: [
        GoRoute(path: '/page', builder: (_, _) => page),
        GoRoute(
          path: '/:rest(.*)',
          builder: (_, state) => Scaffold(body: Text('at:${state.uri.path}')),
        ),
      ],
    ),
  );
  return wrap?.call(app) ?? app;
}
