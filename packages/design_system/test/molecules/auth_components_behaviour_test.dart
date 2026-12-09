import 'dart:math' as math;
import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden.dart';

double _linearize(double channel) => channel <= 0.03928
    ? channel / 12.92
    : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();

double _relativeLuminance(Color c) {
  final r = _linearize(c.r);
  final g = _linearize(c.g);
  final b = _linearize(c.b);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

double _wcagContrast(Color a, Color b) {
  final la = _relativeLuminance(a);
  final lb = _relativeLuminance(b);
  final lighter = math.max(la, lb);
  final darker = math.min(la, lb);
  return (lighter + 0.05) / (darker + 0.05);
}

Widget _constrained360(Widget child) => nbTestApp(
  MediaQuery(
    data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
    child: SizedBox(width: 360, child: child),
  ),
);

void main() {
  group('NbCheckbox', () {
    testWidgets('toggles on tap and meets 48 px target', (tester) async {
      bool? latest;
      await tester.pumpWidget(
        nbTestApp(
          NbCheckbox(
            value: false,
            onChanged: (v) => latest = v,
            semanticLabel: 'Accept terms',
          ),
        ),
      );

      final box = find.byType(NbCheckbox);
      final size = tester.getSize(box);
      expect(size.width, greaterThanOrEqualTo(NbSizes.minTapTarget));
      expect(size.height, greaterThanOrEqualTo(NbSizes.minTapTarget));

      await tester.tap(box);
      expect(latest, isTrue);
    });

    testWidgets('ignores taps and reports disabled when onChanged is null', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        nbTestApp(
          const NbCheckbox(
            value: true,
            onChanged: null,
            semanticLabel: 'Accept terms',
          ),
        ),
      );

      final node = tester.getSemantics(find.bySemanticsLabel('Accept terms'));
      final data = node.getSemanticsData();
      expect(data.flagsCollection.isEnabled, Tristate.isFalse);
      expect(data.flagsCollection.isChecked, CheckedState.isTrue);

      await tester.tap(find.byType(NbCheckbox));
      handle.dispose();
    });
  });

  group('ConsentCheckRow', () {
    testWidgets('tapping plain text toggles; tapping link calls onTap only', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var changedCount = 0;
      bool? latestValue;
      var termsTapped = 0;
      var privacyTapped = 0;

      await tester.pumpWidget(
        nbTestApp(
          ConsentCheckRow(
            value: false,
            onChanged: (v) {
              changedCount++;
              latestValue = v;
            },
            segments: [
              const NbTextSegment('I agree to the '),
              NbTextSegment('Terms of Service', onTap: () => termsTapped++),
              const NbTextSegment(' and '),
              NbTextSegment('Privacy Policy', onTap: () => privacyTapped++),
              const NbTextSegment('.'),
            ],
          ),
        ),
      );

      // Each link has its own button semantics node.
      final termsNode = tester.getSemantics(
        find.bySemanticsLabel('Terms of Service'),
      );
      expect(termsNode.getSemanticsData().flagsCollection.isButton, isTrue);

      final privacyNode = tester.getSemantics(
        find.bySemanticsLabel('Privacy Policy'),
      );
      expect(privacyNode.getSemanticsData().flagsCollection.isButton, isTrue);

      // Tap link -> calls link onTap, does NOT toggle checkbox.
      await tester.tap(find.bySemanticsLabel('Terms of Service'));
      expect(termsTapped, 1);
      expect(privacyTapped, 0);
      expect(changedCount, 0);

      // Tap non-link text -> toggles checkbox.
      await tester.tapAt(
        tester.getTopLeft(find.byType(RichText).first) + const Offset(8, 10),
      );
      expect(changedCount, 1);
      expect(latestValue, isTrue);

      handle.dispose();
    });
  });

  group('NbGoogleButton', () {
    testWidgets('calls onPressed when enabled and has button semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var presses = 0;

      await tester.pumpWidget(
        nbTestApp(
          NbGoogleButton(
            label: 'Continue with Google',
            onPressed: () => presses++,
          ),
        ),
      );

      final node = tester.getSemantics(
        find.bySemanticsLabel('Continue with Google'),
      );
      expect(node.getSemanticsData().flagsCollection.isButton, isTrue);
      expect(
        node.getSemanticsData().flagsCollection.isEnabled,
        Tristate.isTrue,
      );

      await tester.tap(find.byType(NbGoogleButton));
      expect(presses, 1);
      handle.dispose();
    });

    testWidgets('loading shows CircularProgressIndicator and ignores taps', (
      tester,
    ) async {
      var presses = 0;

      await tester.pumpWidget(
        nbTestApp(
          NbGoogleButton(
            label: 'Continue with Google',
            isLoading: true,
            onPressed: () => presses++,
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(NbGoogleButton));
      expect(presses, 0);
    });
  });

  group('NbChoiceChipGroup', () {
    testWidgets(
      'selects chip, exposes selected semantics, and disables when null',
      (tester) async {
      final handle = tester.ensureSemantics();
      String? picked;

      await tester.pumpWidget(
        nbTestApp(
          NbChoiceChipGroup<String>(
            options: const [
              ('w', 'Woman'),
              ('m', 'Man'),
              ('nb', 'Non-binary'),
              ('p', 'Prefer not to say'),
            ],
            selected: 'm',
            onSelected: (v) => picked = v,
          ),
        ),
      );

      final womanData = tester
          .getSemantics(find.bySemanticsLabel('Woman'))
          .getSemanticsData();
      final manData = tester
          .getSemantics(find.bySemanticsLabel('Man'))
          .getSemanticsData();

      expect(womanData.flagsCollection.isSelected, Tristate.isFalse);
      expect(manData.flagsCollection.isSelected, Tristate.isTrue);

      await tester.tap(find.text('Woman'));
      expect(picked, 'w');

      // Disabled when onSelected is null.
      picked = null;
      await tester.pumpWidget(
        nbTestApp(
          const NbChoiceChipGroup<String>(
            options: [('w', 'Woman'), ('m', 'Man')],
            selected: 'm',
            onSelected: null,
          ),
        ),
      );
      await tester.tap(find.text('Woman'));
      expect(picked, isNull);
      handle.dispose();
    });
  });

  group('NbAvatarColorPicker', () {
    testWidgets('calls onSelected, reports selected state and labels', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      NbAvatarColor? picked;

      await tester.pumpWidget(
        nbTestApp(
          NbAvatarColorPicker(
            initial: 'Aman',
            selected: NbAvatarColor.blue,
            onSelected: (c) => picked = c,
            semanticLabelFor: (c) => 'Colour ${c.id}',
          ),
        ),
      );

      for (final color in NbAvatarColor.values) {
        final node = tester.getSemantics(
          find.bySemanticsLabel('Colour ${color.id}'),
        );
        final data = node.getSemanticsData();
        expect(
          data.flagsCollection.isChecked,
          color == NbAvatarColor.blue
              ? CheckedState.isTrue
              : CheckedState.isFalse,
        );
      }

      await tester.tap(find.bySemanticsLabel('Colour coral'));
      expect(picked, NbAvatarColor.coral);
      handle.dispose();
    });

    testWidgets('all NbAvatarColor pairs meet WCAG 4.5:1 in light and dark', (
      tester,
    ) async {
      for (final (themeName, theme) in [
        ('light', NbTheme.light()),
        ('dark', NbTheme.dark()),
      ]) {
        await tester.pumpWidget(
          nbTestApp(
            NbAvatarColorPicker(
              initial: 'A',
              selected: NbAvatarColor.blue,
              onSelected: (_) {},
              semanticLabelFor: (c) => c.id,
            ),
            theme: theme,
          ),
        );

        final avatars = tester.widgetList<NbAvatar>(find.byType(NbAvatar));
        expect(avatars.length, NbAvatarColor.values.length);

        var idx = 0;
        for (final avatar in avatars) {
          final fill = avatar.fillColor!;
          final fg = avatar.foregroundColor!;
          final ratio = _wcagContrast(fg, fill);
          expect(
            ratio,
            greaterThanOrEqualTo(4.5),
            reason:
                '$themeName ${NbAvatarColor.values[idx].id}: '
                'contrast $ratio < 4.5 ($fg on $fill)',
          );
          idx++;
        }
      }
    });
  });

  group('NbPageDots', () {
    testWidgets(
      'uses passed semanticLabel and builds nothing when count == 0',
      (tester) async {
      await tester.pumpWidget(
        nbTestApp(
          const NbPageDots(
            count: 3,
            index: 1,
            semanticLabel: 'Page 2 of 3',
          ),
        ),
      );
      expect(find.bySemanticsLabel('Page 2 of 3'), findsOneWidget);

      await tester.pumpWidget(
        nbTestApp(
          const NbPageDots(
            count: 0,
            index: 0,
            semanticLabel: 'No pages',
          ),
        ),
      );
      expect(find.byType(SizedBox), findsOneWidget);
      expect(find.bySemanticsLabel('No pages'), findsNothing);
    });
  });

  group('No overflow at 360 px width and 1.3x text scale', () {
    testWidgets('NbCheckbox does not overflow', (tester) async {
      await tester.pumpWidget(
        _constrained360(
          NbCheckbox(
            value: true,
            onChanged: (_) {},
            semanticLabel: 'Consent',
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('ConsentCheckRow with long text does not overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        _constrained360(
          ConsentCheckRow(
            value: false,
            onChanged: (_) {},
            segments: [
              const NbTextSegment(
                'I confirm that I have read and accept the complete ',
              ),
              NbTextSegment('Terms of Service', onTap: () {}),
              const NbTextSegment(' and the '),
              NbTextSegment('Privacy and Data Policy', onTap: () {}),
              const NbTextSegment(' for neighbourhood orders.'),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('NbGoogleButton with long label does not overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        _constrained360(
          NbGoogleButton(
            label: 'Continue with your verified Google account now',
            onPressed: () {},
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('NbPageDots does not overflow', (tester) async {
      await tester.pumpWidget(
        _constrained360(
          const NbPageDots(
            count: 5,
            index: 2,
            semanticLabel: 'Page 3 of 5',
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'NbOnboardingSlide with long text and hint does not overflow',
      (tester) async {
      await tester.pumpWidget(
        _constrained360(
          const SizedBox(
            height: 400,
            child: NbOnboardingSlide(
              illustration: SizedBox(width: 160, height: 160),
              title: 'Skip the extra delivery fee every single time',
              body:
                  'Add your small order to a neighbour’s cart nearby and reach '
                  'the free-delivery minimum together without extra fees.',
              hint: '₹50 snack · ₹30 fee saved on average across campus',
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('NbAvatarColorPicker does not overflow', (tester) async {
      await tester.pumpWidget(
        _constrained360(
          NbAvatarColorPicker(
            initial: 'Aman',
            selected: NbAvatarColor.teal,
            onSelected: (_) {},
            semanticLabelFor: (c) => c.id,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('NbChoiceChipGroup with 4 options does not overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        _constrained360(
          NbChoiceChipGroup<String>(
            options: const [
              ('woman', 'Woman'),
              ('man', 'Man'),
              ('non_binary', 'Non-binary'),
              ('prefer_not', 'Prefer not to say'),
            ],
            selected: 'man',
            onSelected: (_) {},
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
