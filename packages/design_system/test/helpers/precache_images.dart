import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Precaches every [Image] widget currently mounted in the tree so asset images
/// are fully decoded before a golden snapshot is captured.
///
/// Pass `settle: false` when the golden includes an infinite animation (such as
/// a [CircularProgressIndicator]) so the test pumps a single frame instead of
/// waiting for animations to settle.
Future<void> precacheImagesBeforeTest(
  WidgetTester tester, {
  bool settle = true,
}) async {
  // Ensure the initial frame mounts Image widgets before reading providers.
  await tester.pump();
  final elements = find.byType(Image).evaluate().toList();
  await tester.runAsync(() async {
    for (final element in elements) {
      final image = element.widget as Image;
      await precacheImage(image.image, element);
    }
  });
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}
