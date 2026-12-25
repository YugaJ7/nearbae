import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden.dart';

Widget _reduced(Widget child) => MediaQuery(
  data: const MediaQueryData(disableAnimations: true),
  child: child,
);

double _opacityOf(WidgetTester tester, Type owner) => tester
    .widget<FadeTransition>(
      find
          .descendant(
            of: find.byType(owner),
            matching: find.byType(FadeTransition),
          )
          .first,
    )
    .opacity
    .value;

void main() {
  group('NbCountUp', () {
    Widget counter(int amount) =>
        NbCountUp(amount: amount, builder: (context, value) => Text('$value'));

    testWidgets('counts from zero, then from the previous figure', (
      tester,
    ) async {
      await tester.pumpWidget(nbTestApp(counter(200)));
      expect(find.text('0'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('200'), findsOneWidget);

      await tester.pumpWidget(nbTestApp(counter(240)));
      expect(find.text('200'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('240'), findsOneWidget);
    });

    testWidgets('shows the figure at once under reduce motion', (tester) async {
      await tester.pumpWidget(nbTestApp(_reduced(counter(200))));
      expect(find.text('200'), findsOneWidget);
    });
  });

  group('NbEntrance', () {
    Widget list(int count) => ListView(
      children: [
        for (var i = 0; i < count; i++)
          NbEntrance(
            key: ValueKey(i),
            id: '$i',
            index: i,
            child: SizedBox(height: 40, child: Text('row $i')),
          ),
      ],
    );

    testWidgets('fades items in and never replays the entrance', (
      tester,
    ) async {
      final isShown = ValueNotifier(true);
      addTearDown(isShown.dispose);
      await tester.pumpWidget(
        nbTestApp(
          ValueListenableBuilder(
            valueListenable: isShown,
            builder: (_, shown, _) => shown ? list(1) : const SizedBox(),
          ),
        ),
      );
      expect(_opacityOf(tester, NbEntrance), 0);
      await tester.pumpAndSettle();
      expect(_opacityOf(tester, NbEntrance), 1);

      isShown.value = false;
      await tester.pump();
      isShown.value = true;
      await tester.pump();
      expect(_opacityOf(tester, NbEntrance), 1);
    });

    testWidgets('shows items at once under reduce motion', (tester) async {
      await tester.pumpWidget(nbTestApp(_reduced(list(1))));
      expect(_opacityOf(tester, NbEntrance), 1);
    });

    testWidgets('shows items far down the list at once', (tester) async {
      await tester.pumpWidget(
        nbTestApp(
          const NbEntrance(
            id: 'far',
            index: NbMotion.staggerMaxItems,
            child: Text('far'),
          ),
        ),
      );
      expect(_opacityOf(tester, NbEntrance), 1);
    });

    testWidgets('reads the item to screen readers from the first frame', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(nbTestApp(list(1)));
      expect(find.bySemanticsLabel('row 0'), findsOneWidget);
      await tester.pumpAndSettle();
      handle.dispose();
    });
  });

  group('NbFadeThrough', () {
    Widget tabs(int index) =>
        NbFadeThrough(trigger: index, child: Text('tab $index'));

    testWidgets('fades only when the trigger changes', (tester) async {
      await tester.pumpWidget(nbTestApp(tabs(0)));
      expect(_opacityOf(tester, NbFadeThrough), 1);
      await tester.pumpWidget(nbTestApp(tabs(0)));
      expect(_opacityOf(tester, NbFadeThrough), 1);
      await tester.pumpWidget(nbTestApp(tabs(1)));
      expect(_opacityOf(tester, NbFadeThrough), 0);
      await tester.pumpAndSettle();
      expect(_opacityOf(tester, NbFadeThrough), 1);
    });

    testWidgets('does not fade under reduce motion', (tester) async {
      await tester.pumpWidget(nbTestApp(_reduced(tabs(0))));
      await tester.pumpWidget(nbTestApp(_reduced(tabs(1))));
      expect(_opacityOf(tester, NbFadeThrough), 1);
    });
  });
}
