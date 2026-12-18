@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden.dart';

void main() {
  group('NbCountdownRing goldens', () {
    for (final width in const [360.0, 390.0, 412.0]) {
      nbGoldenTest(
        'NbCountdownRing ${width.toInt()}',
        fileName: 'organisms_nb_countdown_ring_${width.toInt()}',
        width: width,
        scenarios: {
          '47s': () => const NbCountdownRing(
            remaining: Duration(seconds: 47),
            caption: '47s left',
            semanticLabel: '47 seconds left',
          ),
          '12s urgent': () => const NbCountdownRing(
            remaining: Duration(seconds: 12),
            caption: '12s left',
            semanticLabel: '12 seconds left',
          ),
          '0s expired': () => const NbCountdownRing(
            remaining: Duration.zero,
            caption: '0s left',
            semanticLabel: '0 seconds left',
          ),
        },
      );
    }
  });
}
