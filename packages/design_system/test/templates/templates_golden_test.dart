@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden.dart';

void _noop() {}

void main() {
  group('templates goldens', () {
    nbGoldenTest(
      'StateScreen',
      fileName: 'templates_state_screen',
      width: 342,
      scenarios: {
        'offline': () => const SizedBox(
          height: 560,
          child: StateScreen(
            icon: NbIcons.wifiOff,
            title: 'You’re offline',
            body: 'Check your connection. We’ll retry automatically.',
            primaryLabel: 'Try again',
            onPrimary: _noop,
          ),
        ),
        'server waking': () => const SizedBox(
          height: 560,
          child: StateScreen(
            icon: NbIcons.cloudOff,
            title: 'Waking up Nearbae',
            body: 'The server was asleep. This can take up to a minute.',
            primaryLabel: 'Retrying…',
            onPrimary: _noop,
            isPrimaryLoading: true,
          ),
        ),
      },
      hasInfiniteAnimation: true,
    );

    nbGoldenTest(
      'SheetScaffold',
      fileName: 'templates_sheet',
      width: 390,
      scenarios: {
        'intent sheet shell': () => const SheetScaffold(
          title: 'What do you need?',
          closeLabel: 'Close',
          onClose: _noop,
          actions: NbButton(label: 'Find neighbours', onPressed: _noop),
          child: Wrap(
            spacing: NbSpacing.md,
            children: [
              NbChip(label: 'Blinkit', isSelected: true, onSelected: _noop),
              NbChip(label: 'Zepto', isSelected: false, onSelected: _noop),
            ],
          ),
        ),
      },
    );
  });
}
