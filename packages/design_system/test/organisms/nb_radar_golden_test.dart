@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden.dart';

void _noopId(String _) {}

String _formatDist(int m) => '$m m away';

void main() {
  const blips = [
    NbRadarBlip(
      id: 'b1',
      label: 'Riya',
      distanceM: 28,
      maxRangeM: 200,
      seed: 101,
    ),
    NbRadarBlip(
      id: 'b2',
      label: 'Kunal',
      distanceM: 95,
      maxRangeM: 200,
      seed: 202,
    ),
    NbRadarBlip(
      id: 'b3',
      label: 'Neha',
      distanceM: 170,
      maxRangeM: 200,
      seed: 303,
    ),
  ];

  group('NbRadar goldens', () {
    for (final width in const [360.0, 390.0, 412.0]) {
      nbGoldenTest(
        'NbRadar ${width.toInt()}',
        fileName: 'organisms_nb_radar_${width.toInt()}',
        width: width,
        hasInfiniteAnimation: true,
        scenarios: {
          '3 blips': () => const Center(
            child: NbRadar(
              blips: blips,
              scanRangeM: 200,
              onBlipTap: _noopId,
              youLabel: 'You',
              formatDistance: _formatDist,
              semanticLabel: 'Nearby radar',
            ),
          ),
          'with group': () => const Center(
            child: NbRadar(
              blips: [
                NbRadarBlip(
                  id: 'g1',
                  label: 'Riya + 2',
                  distanceM: 28,
                  maxRangeM: 200,
                  seed: 101,
                  isGroup: true,
                  subtitle: '₹110 cart',
                ),
                NbRadarBlip(
                  id: 'b2',
                  label: 'Kunal',
                  distanceM: 95,
                  maxRangeM: 200,
                  seed: 202,
                ),
              ],
              scanRangeM: 200,
              onBlipTap: _noopId,
              youLabel: 'You',
              formatDistance: _formatDist,
              semanticLabel: 'Nearby radar',
            ),
          ),
          'empty': () => const Center(
            child: NbRadar(
              blips: [],
              scanRangeM: 50,
              onBlipTap: _noopId,
              youLabel: 'You',
              formatDistance: _formatDist,
              semanticLabel: 'Nearby radar',
            ),
          ),
        },
      );
    }
  });
}
