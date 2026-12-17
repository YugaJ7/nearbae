import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden.dart';

void main() {
  testWidgets('NbUnderlineField renders prefix, aside, error and semantics', (
    tester,
  ) async {
    final controller = TextEditingController(text: '58');
    addTearDown(controller.dispose);
    String? latest;

    await tester.pumpWidget(
      nbTestApp(
        NbUnderlineField(
          hint: 'e.g. 58',
          controller: controller,
          prefixText: '₹',
          aside: 'Estimated amount',
          semanticsLabel: 'Your share',
          errorText: 'Enter a valid amount.',
          keyboardType: TextInputType.number,
          onChanged: (v) => latest = v,
        ),
      ),
    );

    expect(find.text('₹'), findsOneWidget);
    expect(find.text('58'), findsOneWidget);
    expect(find.text('Estimated amount'), findsOneWidget);
    expect(find.text('Enter a valid amount.'), findsOneWidget);
    expect(find.bySemanticsLabel('Your share'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '95');
    expect(latest, '95');
  });

  testWidgets('NbUnderlineField fits 360 px at 1.3x text scale', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final controller = TextEditingController(text: 'Cold coffee');
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 640),
          textScaler: TextScaler.linear(1.3),
        ),
        child: nbTestApp(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: NbSpacing.xl),
            child: NbUnderlineField(
              hint: 'e.g. Cold coffee',
              controller: controller,
              aside: '1 item',
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('NbUnderlineField supports large and medium sizes', (
    tester,
  ) async {
    final controller = TextEditingController(text: '59');
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      nbTestApp(
        NbUnderlineField(
          hint: 'e.g. 59',
          controller: controller,
          prefixText: '₹',
          aside: 'More to add',
          size: NbUnderlineFieldSize.medium,
        ),
      ),
    );

    final textField = tester.widget<TextField>(find.byType(TextField));
    expect(
      textField.style?.fontSize,
      NbTypography.standard.headingList.fontSize,
    );
  });
}
