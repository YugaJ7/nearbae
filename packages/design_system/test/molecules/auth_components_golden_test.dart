@Tags(['golden'])
library;

import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden.dart';
import '../helpers/precache_images.dart';

void _noop() {}

void _noopBool(bool _) {}

void _noopColor(NbAvatarColor _) {}

void _noopString(String _) {}

String _colorLabel(NbAvatarColor c) => c.id;

void main() {
  group('auth components goldens', () {
    nbGoldenTest(
      'NbCheckbox',
      fileName: 'auth_checkbox',
      scenarios: {
        'unchecked': () => const NbCheckbox(
          value: false,
          onChanged: _noopBool,
          semanticLabel: 'Unchecked',
        ),
        'checked': () => const NbCheckbox(
          value: true,
          onChanged: _noopBool,
          semanticLabel: 'Checked',
        ),
        'disabled': () => const NbCheckbox(
          value: true,
          onChanged: null,
          semanticLabel: 'Disabled',
        ),
      },
    );

    nbGoldenTest(
      'ConsentCheckRow',
      fileName: 'auth_consent_check_row',
      scenarios: {
        'unchecked': () => const ConsentCheckRow(
          value: false,
          onChanged: _noopBool,
          segments: [
            NbTextSegment('I agree to the '),
            NbTextSegment('Terms', onTap: _noop),
            NbTextSegment(' and '),
            NbTextSegment('Privacy Policy', onTap: _noop),
            NbTextSegment('.'),
          ],
        ),
        'checked': () => const ConsentCheckRow(
          value: true,
          onChanged: _noopBool,
          segments: [
            NbTextSegment('I agree to the '),
            NbTextSegment('Terms', onTap: _noop),
            NbTextSegment(' and '),
            NbTextSegment('Privacy Policy', onTap: _noop),
            NbTextSegment('.'),
          ],
        ),
      },
    );

    unawaited(
      goldenTest(
        'NbGoogleButton',
        fileName: 'auth_google_button',
        pumpBeforeTest: (tester) =>
            precacheImagesBeforeTest(tester, settle: false),
        builder: () => GoldenTestGroup(
          columns: 4,
          children: [
            for (final (key, value) in [
              (
                'default',
                () => const NbGoogleButton(
                  label: 'Continue with Google',
                  onPressed: _noop,
                ),
              ),
              (
                'loading',
                () => const NbGoogleButton(
                  label: 'Continue with Google',
                  onPressed: _noop,
                  isLoading: true,
                ),
              ),
              (
                'disabled',
                () => const NbGoogleButton(
                  label: 'Continue with Google',
                  onPressed: null,
                ),
              ),
            ])
              for (final (themeName, theme) in [
                ('light', NbTheme.light()),
                ('dark', NbTheme.dark()),
              ])
                for (final scale in const [1.0, 1.3])
                  GoldenTestScenario(
                    name: '$key · $themeName · ${scale}x',
                    child: NbGoldenFrame(
                      theme: theme,
                      textScale: scale,
                      child: value(),
                    ),
                  ),
          ],
        ),
      ),
    );

    nbGoldenTest(
      'NbPageDots',
      fileName: 'auth_page_dots',
      scenarios: {
        'first of 3': () => const NbPageDots(
          count: 3,
          index: 0,
          semanticLabel: 'Page 1 of 3',
        ),
        'middle of 3': () => const NbPageDots(
          count: 3,
          index: 1,
          semanticLabel: 'Page 2 of 3',
        ),
      },
    );

    nbGoldenTest(
      'NbOnboardingSlide',
      fileName: 'auth_onboarding_slide',
      scenarios: {
        'with hint': () => const NbOnboardingSlide(
          illustration: NbLogo(semanticLabel: 'Nearbae'),
          title: 'Skip the delivery fee.',
          body:
              'Add your small order to a neighbour’s and reach the '
              'free-delivery minimum together.',
          hint: '₹50 snack · ₹30 fee saved',
        ),
      },
    );

    nbGoldenTest(
      'NbAvatarColorPicker',
      fileName: 'auth_avatar_color_picker',
      scenarios: {
        'blue selected': () => const NbAvatarColorPicker(
          initial: 'Aman',
          selected: NbAvatarColor.blue,
          onSelected: _noopColor,
          semanticLabelFor: _colorLabel,
        ),
        'coral selected': () => const NbAvatarColorPicker(
          initial: 'Riya',
          selected: NbAvatarColor.coral,
          onSelected: _noopColor,
          semanticLabelFor: _colorLabel,
        ),
      },
    );

    nbGoldenTest(
      'NbChoiceChipGroup',
      fileName: 'auth_choice_chip_group',
      scenarios: {
        '4 options': () => const NbChoiceChipGroup<String>(
          options: [
            ('woman', 'Woman'),
            ('man', 'Man'),
            ('non_binary', 'Non-binary'),
            ('prefer_not', 'Prefer not to say'),
          ],
          selected: 'man',
          onSelected: _noopString,
        ),
      },
    );
  });
}
