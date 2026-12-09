import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

void main() {
  Future<void> pumpAt(WidgetTester tester, Size size, Widget child) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(theme: NbTheme.light(), home: child));
  }

  testWidgets('ResponsiveBody caps content at 480 on tablets', (tester) async {
    const key = Key('content');
    await pumpAt(
      tester,
      const Size(900, 1200),
      const Scaffold(
        body: ResponsiveBody(
          child: SizedBox(key: key, height: 10, width: 2000),
        ),
      ),
    );
    expect(tester.getSize(find.byKey(key)).width, 480 - 2 * 24);
    expect(
      NbWindowClass.of(tester.element(find.byKey(key))),
      NbWindowClass.expanded,
    );
  });

  testWidgets('ResponsiveBody uses full width minus 24 px on phones', (
    tester,
  ) async {
    const key = Key('content');
    await pumpAt(
      tester,
      const Size(390, 844),
      const Scaffold(
        body: ResponsiveBody(
          child: SizedBox(key: key, height: 10, width: 2000),
        ),
      ),
    );
    expect(tester.getSize(find.byKey(key)).width, 390 - 48);
  });

  testWidgets('ResponsiveBody fills 480 at 800 wide and 360 at 360 wide', (
    tester,
  ) async {
    const key = Key('fill');
    await pumpAt(
      tester,
      const Size(800, 600),
      const Scaffold(
        body: ResponsiveBody(
          hasHorizontalPadding: false,
          child: SizedBox(key: key, height: 10),
        ),
      ),
    );
    expect(tester.getSize(find.byKey(key)).width, 480);

    await pumpAt(
      tester,
      const Size(360, 600),
      const Scaffold(
        body: ResponsiveBody(
          hasHorizontalPadding: false,
          child: SizedBox(key: key, height: 10),
        ),
      ),
    );
    expect(tester.getSize(find.byKey(key)).width, 360);
  });

  for (final (input, expected) in [(2.0, 1.3), (0.5, 0.9), (1.1, 1.1)]) {
    testWidgets('NbTextScaleClamp maps ${input}x to ${expected}x', (
      tester,
    ) async {
      late double scale;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(input)),
          child: NbTextScaleClamp(
            child: Builder(
              builder: (context) {
                scale = MediaQuery.textScalerOf(context).scale(10) / 10;
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      expect(scale, closeTo(expected, 1e-9));
    });
  }

  testWidgets('ScreenScaffold sets light status-bar icons in dark mode', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: NbTheme.dark(),
        home: const ScreenScaffold(body: Text('x')),
      ),
    );
    final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
      find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
    );
    expect(region.value.statusBarIconBrightness, Brightness.light);
    expect(region.value.statusBarColor, const Color(0x00000000));
  });

  for (final size in const [Size(360, 800), Size(390, 844), Size(412, 915)]) {
    testWidgets('StateScreen fits ${size.width.toInt()} wide at 1.3x', (
      tester,
    ) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: NbTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: ScreenScaffold(
            isScrollable: false,
            body: StateScreen(
              icon: NbIcons.wifiOff,
              title: 'You’re offline',
              body: 'Check your connection. We’ll retry automatically.',
              primaryLabel: 'Try again',
              onPrimary: () {},
              secondaryLabel: 'Go back',
              onSecondary: () {},
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('StateScreen fits 360x640 at 1.3x without overflow', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: NbTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!,
        ),
        home: ScreenScaffold(
          isScrollable: false,
          body: StateScreen(
            icon: NbIcons.wifiOff,
            title: 'You’re offline',
            body: 'Check your connection. We’ll retry automatically.',
            primaryLabel: 'Try again',
            onPrimary: () {},
            secondaryLabel: 'Go back',
            onSecondary: () {},
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('StateScreen renders inside an unbounded-height parent', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: NbTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: StateScreen(
              title: 'Nothing here yet',
              body: 'Pull down to refresh.',
              primaryLabel: 'Retry',
              onPrimary: () {},
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('SheetScaffold close button calls back', (tester) async {
    var closed = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: NbTheme.light(),
        home: Scaffold(
          body: SheetScaffold(
            title: 'What do you need?',
            closeLabel: 'Close',
            onClose: () => closed++,
            child: const Text('content'),
          ),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Close'));
    expect(closed, 1);
  });
}
