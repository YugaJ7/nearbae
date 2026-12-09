import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

void main() {
  const t = NbTypography.standard;

  test('converts Figma letter-spacing percent to logical px', () {
    expect(t.displayHero.letterSpacing, closeTo(54 * -7 / 100, 1e-9));
    expect(t.monoOverline.letterSpacing, closeTo(11 * 5 / 100, 1e-9));
    expect(t.monoNumber.letterSpacing, closeTo(70 * -8 / 100, 1e-9));
    expect(t.bodyDefault.letterSpacing, 0);
  });

  test('line heights match SPEC §9.2', () {
    expect(t.bodyDefault.fontSize! * t.bodyDefault.height!, closeTo(22, 1e-9));
    expect(
      t.headingSection.fontSize! * t.headingSection.height!,
      closeTo(25, 1e-9),
    );
  });

  test('uses the bundled font families', () {
    expect(t.bodyDefault.fontFamily, 'packages/$nbFontPackage/$nbFontInter');
    expect(t.monoNumber.fontFamily, 'packages/$nbFontPackage/$nbFontMono');
    expect(t.displayHero.fontWeight, FontWeight.w800);
  });

  test('lerp with null returns this', () {
    expect(t.lerp(null, 0.3), same(t));
  });
}
