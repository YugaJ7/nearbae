import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_widgetbook/main.dart';
import 'package:nearbae_widgetbook/use_cases/atoms.dart';
import 'package:nearbae_widgetbook/use_cases/circles_use_cases.dart';
import 'package:nearbae_widgetbook/use_cases/molecules.dart';
import 'package:nearbae_widgetbook/use_cases/templates.dart';
import 'package:nearbae_widgetbook/use_cases/tokens.dart';

void main() {
  testWidgets('catalog builds and lists the categories', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const NearbaeWidgetbook());
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Atoms'), findsWidgets);
  });

  test('every design-system layer is catalogued', () {
    expect(tokenComponents(), hasLength(5));
    expect(atomComponents(), hasLength(13));
    expect(moleculeComponents(), hasLength(20));
    expect(circlesComponents(), hasLength(5));
    expect(templateComponents(), hasLength(5));
  });
}
