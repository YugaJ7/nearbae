import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// WCAG 2.x contrast ratio between two opaque colours.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  group('NbColors', () {
    test('matches SPEC §9.1 spot values', () {
      expect(NbColors.light.bgCanvas, const Color(0xFFFFFFFF));
      expect(NbColors.dark.bgCanvas, const Color(0xFF0B1426));
      expect(NbColors.light.bgAccent, const Color(0xFF2455C5));
      expect(NbColors.dark.bgAccent, const Color(0xFF8FB0FF));
      expect(NbColors.light.textDanger, const Color(0xFFA02035));
      expect(NbColors.dark.illustrationPaper, const Color(0xFF1B2B46));
      expect(NbColors.light.brandBlue, NbColors.dark.brandBlue);
    });

    test('lerp at the ends returns the end values', () {
      expect(
        NbColors.light.lerp(NbColors.dark, 0).bgCanvas,
        NbColors.light.bgCanvas,
      );
      expect(
        NbColors.light.lerp(NbColors.dark, 1).bgCanvas,
        NbColors.dark.bgCanvas,
      );
      expect(NbColors.light.lerp(null, 0.5), same(NbColors.light));
    });

    test('copyWith replaces only the given token', () {
      final c = NbColors.light.copyWith(bgCanvas: const Color(0xFF000000));
      expect(c.bgCanvas, const Color(0xFF000000));
      expect(c.textPrimary, NbColors.light.textPrimary);
    });
  });

  group('contrast ≥ 4.5:1 (SPEC §0.3)', () {
    for (final (name, colors) in [
      ('light', NbColors.light),
      ('dark', NbColors.dark),
    ]) {
      final pairs = <String, (Color, Color)>{
        'text/primary on bg/canvas': (colors.textPrimary, colors.bgCanvas),
        'text/primary on bg/surface': (colors.textPrimary, colors.bgSurface),
        'text/secondary on bg/raised': (colors.textSecondary, colors.bgRaised),
        'text/secondary on bg/selected': (
          colors.textSecondary,
          colors.bgSelected,
        ),
        'text/muted on bg/canvas': (colors.textMuted, colors.bgCanvas),
        'text/muted on bg/surface': (colors.textMuted, colors.bgSurface),
        'text/on-inverse on bg/inverse': (
          colors.textOnInverse,
          colors.bgInverse,
        ),
        'text/on-inverse on bg/accent': (colors.textOnInverse, colors.bgAccent),
        'text/accent on bg/canvas': (colors.textAccent, colors.bgCanvas),
        'text/warning on bg/warning': (colors.textWarning, colors.bgWarning),
        'text/success on bg/canvas': (colors.textSuccess, colors.bgCanvas),
        'text/danger on bg/canvas': (colors.textDanger, colors.bgCanvas),
      };
      for (final MapEntry(:key, :value) in pairs.entries) {
        test('$name: $key', () {
          expect(contrast(value.$1, value.$2), greaterThanOrEqualTo(4.5));
        });
      }
    }
  });
}
