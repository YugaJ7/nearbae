import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Renders every scenario in light and dark, at 1.0× and 1.3× text scale
/// (SPEC §9.7).
void nbGoldenTest(
  String description, {
  required String fileName,
  required Map<String, Widget Function()> scenarios,
  double width = 342,
  bool hasInfiniteAnimation = false,
}) {
  unawaited(
    goldenTest(
      description,
      fileName: fileName,
      // Spinners and pulses never settle; capture the first frame instead.
      pumpBeforeTest: hasInfiniteAnimation ? pumpOnce : onlyPumpAndSettle,
      builder: () => GoldenTestGroup(
        columns: 4,
        children: [
          for (final MapEntry(:key, :value) in scenarios.entries)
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
                    width: width,
                    child: value(),
                  ),
                ),
        ],
      ),
    ),
  );
}

/// Theme, text scale and canvas background around a component.
class NbGoldenFrame extends StatelessWidget {
  const new({
    required this.theme,
    required this.child,
    super.key,
    this.textScale = 1,
    this.width = 342,
  });

  final ThemeData theme;
  final Widget child;
  final double textScale;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: theme,
      child: MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: Builder(
          builder: (context) => ColoredBox(
            color: context.nbColors.bgCanvas,
            child: Padding(
              padding: const EdgeInsets.all(NbSpacing.lg),
              child: SizedBox(width: width, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// Wraps [child] in a themed app for behaviour tests.
Widget nbTestApp(Widget child, {ThemeData? theme}) => MaterialApp(
  theme: theme ?? NbTheme.light(),
  home: Scaffold(body: Center(child: child)),
);
