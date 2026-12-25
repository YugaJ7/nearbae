import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/platform/link_launcher.dart';
import 'package:nearbae/features/account/presentation/pages/account_suspended_page.dart';
import 'package:nearbae/features/help/presentation/pages/help_safety_page.dart';
import 'package:nearbae/features/help/presentation/pages/open_source_page.dart';
import 'package:nearbae/features/help/presentation/pages/update_required_page.dart';
import 'package:nearbae/features/session/presentation/bloc/session_bloc.dart';
import 'package:nearbae/features/session/presentation/bloc/session_event.dart';
import 'package:nearbae/features/session/presentation/bloc/session_state.dart';

import '../../helpers/routed_page.dart';
import '../../helpers/session_harness.dart';

/// Records what was opened; answers [works].
class _FakeLinkLauncher implements LinkLauncher {
  bool works = true;
  final List<String> opened = [];

  Future<bool> _open(String what) async {
    opened.add(what);
    return works;
  }

  @override
  Future<bool> openWeb(String url) => _open(url);

  @override
  Future<bool> emailSupport({required String subject}) =>
      _open('mail:$subject');

  @override
  Future<bool> openStoreListing() => _open('store');
}

void main() {
  late _FakeLinkLauncher launcher;

  setUp(() => launcher = _FakeLinkLauncher());

  Future<void> pump(
    WidgetTester tester,
    Widget page, {
    Widget Function(Widget child)? wrap,
  }) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(routedPage(page, textScale: 1.3, wrap: wrap));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  testWidgets('Help emails support, or shows the address', (tester) async {
    await pump(tester, HelpSafetyPage(launcher: launcher));
    await tester.tap(find.text('Email support'));
    await tester.pumpAndSettle();
    expect(launcher.opened, ['mail:Nearbae help']);
    expect(find.textContaining('nearbae.help@gmail.com'), findsNothing);

    launcher.works = false;
    await tester.tap(find.text('Email support'));
    await tester.pumpAndSettle();
    expect(find.textContaining('nearbae.help@gmail.com'), findsOneWidget);
  });

  testWidgets('Open source opens the repository and the licences', (
    tester,
  ) async {
    launcher.works = false;
    await pump(tester, OpenSourcePage(launcher: launcher));
    await tester.tap(find.text('View project on GitHub'));
    await tester.pumpAndSettle();
    expect(launcher.opened, ['https://github.com/YugaJ7/nearbae']);
    expect(find.text('Couldn’t open the link.'), findsOneWidget);

    await tester.tap(find.text('Third-party licences'));
    await tester.pump();
    await tester.pump();
    expect(find.byType(LicensePage), findsOneWidget);
  });

  testWidgets('Update opens the store, or explains', (tester) async {
    await pump(tester, UpdateRequiredPage(launcher: launcher));
    await tester.tap(find.text('Update Nearbae'));
    await tester.pumpAndSettle();
    expect(launcher.opened, ['store']);

    launcher.works = false;
    await tester.tap(find.text('Update Nearbae'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Couldn’t open the Play Store'), findsOneWidget);
  });

  testWidgets('Suspended: support, deletion and log out still work', (
    tester,
  ) async {
    final session = SessionHarness();
    addTearDown(session.dispose);
    await pump(
      tester,
      AccountSuspendedPage(launcher: launcher),
      wrap: (child) =>
          BlocProvider<SessionBloc>.value(value: session.bloc, child: child),
    );
    await tester.tap(find.text('Email support'));
    await tester.pumpAndSettle();
    expect(launcher.opened, ['mail:Suspended account']);

    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    verify(session.auth.signOut).called(1);

    await tester.tap(find.text('Delete account'));
    await tester.pumpAndSettle();
    expect(find.text('at:/account/delete'), findsOneWidget);
  });

  testWidgets('Suspended: coming back to the app checks again', (tester) async {
    final session = SessionHarness();
    addTearDown(session.dispose);
    await tester.runAsync(session.start);
    session.bloc.add(const SessionSuspended());
    await pump(
      tester,
      AccountSuspendedPage(launcher: launcher),
      wrap: (child) =>
          BlocProvider<SessionBloc>.value(value: session.bloc, child: child),
    );
    clearInteractions(session.sessions);

    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    verify(session.sessions.startSession).called(1);
    expect(session.bloc.state, isA<SessionReady>());
  });
}
