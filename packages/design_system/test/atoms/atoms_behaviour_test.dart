import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden.dart';

void main() {
  group('NbButton', () {
    testWidgets('calls onPressed and meets the 52 px height', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        nbTestApp(NbButton(label: 'Go', onPressed: () => taps++)),
      );
      await tester.tap(find.text('Go'));
      await tester.pumpAndSettle();
      expect(taps, 1);
      expect(
        tester.getSize(find.byType(NbButton)).height,
        greaterThanOrEqualTo(NbSizes.buttonHeight),
      );
    });

    testWidgets('ignores taps while loading or disabled', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        nbTestApp(
          Column(
            children: [
              NbButton(label: 'A', onPressed: () => taps++, isLoading: true),
              const NbButton(label: 'B', onPressed: null),
            ],
          ),
        ),
      );
      await tester.tap(find.byType(NbButton).first);
      await tester.tap(find.text('B'));
      await tester.pump();
      expect(taps, 0);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('tonal compact button meets 48 px height and calls onPressed', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        nbTestApp(
          NbButton(
            label: 'Ask',
            variant: NbButtonVariant.tonal,
            compact: true,
            isExpanded: false,
            onPressed: () => taps++,
          ),
        ),
      );
      await tester.tap(find.text('Ask'));
      await tester.pumpAndSettle();
      expect(taps, 1);
      expect(
        tester.getSize(find.byType(NbButton)).height,
        greaterThanOrEqualTo(NbSizes.minTapTarget),
      );
    });

    testWidgets('exposes button semantics with its label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        nbTestApp(NbButton(label: 'Go', onPressed: () {})),
      );
      expect(
        tester.getSemantics(find.byType(NbButton)),
        matchesSemantics(
          label: 'Go',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasFocusAction: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });
  });

  testWidgets('NbIconButton is a 48 px labelled target', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      nbTestApp(
        NbIconButton(
          icon: NbIcons.bell,
          semanticLabel: 'Notifications',
          onPressed: () => taps++,
        ),
      ),
    );
    expect(tester.getSize(find.byType(NbIconButton)), const Size(48, 48));
    expect(find.bySemanticsLabel('Notifications'), findsOneWidget);
    await tester.tap(find.byType(NbIconButton));
    expect(taps, 1);
  });

  testWidgets('screen readers can activate NbIconButton and NbToggle', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    bool? next;
    await tester.pumpWidget(
      nbTestApp(
        Column(
          children: [
            NbIconButton(
              icon: NbIcons.bell,
              semanticLabel: 'Notifications',
              onPressed: () => taps++,
            ),
            NbToggle(
              value: false,
              onChanged: (v) => next = v,
              semanticLabel: 'Messages',
            ),
          ],
        ),
      ),
    );
    tester.semantics
      ..tap(find.semantics.byLabel('Notifications'))
      ..tap(find.semantics.byLabel('Messages'));
    expect(taps, 1);
    expect(next, isTrue);
    handle.dispose();
  });

  testWidgets('NbIconButton shows the unread dot only when asked', (
    tester,
  ) async {
    Widget bell({required bool hasDot}) => nbTestApp(
      NbIconButton(
        icon: NbIcons.bell,
        semanticLabel: 'Notifications',
        hasDot: hasDot,
        onPressed: () {},
      ),
    );
    await tester.pumpWidget(bell(hasDot: false));
    expect(find.byType(NbUnreadDot), findsNothing);
    await tester.pumpWidget(bell(hasDot: true));
    expect(find.byType(NbUnreadDot), findsOneWidget);
    expect(tester.getSize(find.byType(NbIconButton)), const Size(48, 48));
  });

  testWidgets('NbChip reports selection and plays a selection haptic', (
    tester,
  ) async {
    final haptics = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        haptics.add(call);
        return null;
      },
    );
    var selected = 0;
    await tester.pumpWidget(
      nbTestApp(
        NbChip(label: 'Zepto', isSelected: false, onSelected: () => selected++),
      ),
    );
    await tester.tap(find.text('Zepto'));
    expect(selected, 1);
    expect(haptics.any((c) => c.method == 'HapticFeedback.vibrate'), isTrue);
    expect(tester.getSize(find.byType(NbChip)).height, NbSizes.chipHeight);
  });

  testWidgets('NbToggle flips its value', (tester) async {
    bool? next;
    await tester.pumpWidget(
      nbTestApp(
        NbToggle(
          value: false,
          onChanged: (v) => next = v,
          semanticLabel: 'Only my circle',
        ),
      ),
    );
    await tester.tap(find.byType(NbToggle));
    expect(next, isTrue);
    expect(tester.getSize(find.byType(NbToggle)).height, NbSizes.minTapTarget);
  });

  testWidgets('NbInput forwards text changes', (tester) async {
    String? text;
    await tester.pumpWidget(
      nbTestApp(NbInput(hint: 'Email', onChanged: (v) => text = v)),
    );
    await tester.enterText(find.byType(TextField), 'a@b.co');
    expect(text, 'a@b.co');
  });

  testWidgets('NbInput applies inputFormatters', (tester) async {
    String? text;
    await tester.pumpWidget(
      nbTestApp(
        NbInput(
          hint: 'Amount',
          onChanged: (v) => text = v,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), '12ab3');
    expect(text, '123');
    expect(
      tester.widget<TextField>(find.byType(TextField)).inputFormatters,
      hasLength(1),
    );
  });

  test('NbAvatar initial handles empty and lower-case names', () {
    expect(const NbAvatar(name: 'riya').initial, 'R');
    expect(const NbAvatar(name: '  ').initial, '?');
  });

  testWidgets('NbBadge upper-cases its label', (tester) async {
    await tester.pumpWidget(nbTestApp(const NbBadge(label: 'Host')));
    expect(find.text('HOST'), findsOneWidget);
  });

  testWidgets('NbSkeleton is static under reduce motion', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: nbTestApp(const NbSkeleton(width: 100)),
      ),
    );
    // pumpAndSettle would time out if the pulse were still running.
    await tester.pumpAndSettle();
    expect(find.byType(NbSkeleton), findsOneWidget);
  });

  testWidgets('NbLogo renders the brand SVG with a label', (tester) async {
    await tester.pumpWidget(nbTestApp(const NbLogo(semanticLabel: 'Nearbae')));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Nearbae'), findsOneWidget);
  });

  group('NbPressable', () {
    testWidgets('enabled requests focus and activates on Enter', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        nbTestApp(
          NbPressable(onTap: () => taps++, child: const Text('Press me')),
        ),
      );
      final focusNode = Focus.of(tester.element(find.text('Press me')));
      expect(focusNode.canRequestFocus, isTrue);
      focusNode.requestFocus();
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('disabled is not focusable and ignores Enter', (tester) async {
      await tester.pumpWidget(
        nbTestApp(const NbPressable(onTap: null, child: Text('Disabled'))),
      );
      final focusNode = Focus.of(tester.element(find.text('Disabled')));
      expect(focusNode.canRequestFocus, isFalse);
      focusNode.requestFocus();
      await tester.pump();
      expect(focusNode.hasFocus, isFalse);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('NbBadge ellipsizes long label at 360 wide and 1.3x', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 640),
          textScaler: TextScaler.linear(1.3),
        ),
        child: nbTestApp(
          const SizedBox(
            width: 360,
            child: Row(
              children: [
                Flexible(
                  child: NbBadge(
                    label:
                        'Very long badge label that would otherwise '
                        'overflow a 360 px screen',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('NbChip can be chosen with a screen reader', (tester) async {
    final handle = tester.ensureSemantics();
    var chosen = 0;
    await tester.pumpWidget(
      nbTestApp(
        NbChip(label: 'Spam', isSelected: false, onSelected: () => chosen++),
      ),
    );
    final node = tester.getSemantics(find.bySemanticsLabel('Spam'));
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    tester.semantics.tap(find.semantics.byLabel('Spam'));
    expect(chosen, 1);
    handle.dispose();
  });
}
