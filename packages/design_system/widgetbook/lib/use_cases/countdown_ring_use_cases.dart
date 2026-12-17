import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';
import 'package:nearbae_widgetbook/use_cases/common.dart';
import 'package:widgetbook/widgetbook.dart';

List<WidgetbookComponent> countdownRingOrganismComponents() => [
  component('NbCountdownRing', [
    useCase(
      'Interactive',
      (context) => Center(
        child: NbCountdownRing(
          remaining: Duration(
            seconds: context.knobs.int.slider(
              label: 'seconds left',
              initialValue: 47,
              max: 60,
            ),
          ),
          caption: context.knobs.string(
            label: 'caption',
            initialValue: 'Seconds left',
          ),
          semanticLabel: '47 seconds left',
        ),
      ),
    ),
    useCase(
      'Urgent (12s)',
      (_) => const Center(
        child: NbCountdownRing(
          remaining: Duration(seconds: 12),
          caption: 'Seconds left',
          semanticLabel: '12 seconds left',
        ),
      ),
    ),
    useCase(
      'Expired (0s)',
      (_) => const Center(
        child: NbCountdownRing(
          remaining: Duration.zero,
          caption: 'Seconds left',
          semanticLabel: '0 seconds left',
        ),
      ),
    ),
  ]),
];
