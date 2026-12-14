import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/circles/presentation/widgets/join_circle_prompt.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

Widget _wrap({
  required VoidCallback onJoin,
  ThemeData? theme,
  TextScaler? textScaler,
}) {
  return MaterialApp(
    theme: theme ?? NbTheme.light(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(disableAnimations: true, textScaler: textScaler),
      child: child!,
    ),
    home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(NbSpacing.lg),
        child: JoinCirclePrompt(onJoin: onJoin),
      ),
    ),
  );
}

void main() {
  testWidgets('renders title, body, and fires onJoin on tap', (tester) async {
    var tapped = 0;

    await tester.pumpWidget(_wrap(onJoin: () => tapped++));
    await tester.pumpAndSettle();

    expect(find.text('Join a circle to get verified'), findsOneWidget);
    expect(
      find.text('Pool orders with neighbours in your hostel, PG or society.'),
      findsOneWidget,
    );
    expect(find.text('Join a circle'), findsOneWidget);

    await tester.tap(find.text('Join a circle'));
    expect(tapped, 1);
  });

  testWidgets('does not overflow at 360px wide and 1.3x text scale (dark)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _wrap(
        onJoin: () {},
        theme: NbTheme.dark(),
        textScaler: const TextScaler.linear(1.3),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
