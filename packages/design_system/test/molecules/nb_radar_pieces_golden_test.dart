@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden.dart';

void _noop() {}

void _noopStr(String _) {}

void main() {
  group('radar pieces goldens', () {
    for (final width in const [360.0, 390.0, 412.0]) {
      nbGoldenTest(
        'NbLiveIntentStrip & NbPlatformChipGroup ${width.toInt()}',
        fileName: 'molecules_radar_strip_chips_${width.toInt()}',
        width: width,
        scenarios: {
          'live intent strip': () => const NbLiveIntentStrip(
            itemLabel: 'Cold coffee · ₹58',
            platformLabel: 'Blinkit',
            minutesLeftLabel: '12 min left',
            editLabel: 'Edit',
            stopLabel: 'Stop',
            onEdit: _noop,
            onStop: _noop,
          ),
          'platform chips': () => const NbPlatformChipGroup(
            platforms: [
              'Blinkit',
              'Zepto',
              'Swiggy Instamart',
              'Flipkart Minutes',
              'BigBasket',
              'Amazon Now',
            ],
            selected: 'Blinkit',
            onSelected: _noopStr,
          ),
        },
      );

      nbGoldenTest(
        'NbRangeIndicator & NbNearbyPersonTile ${width.toInt()}',
        fileName: 'molecules_radar_range_tile_${width.toInt()}',
        width: width,
        hasInfiniteAnimation: true,
        scenarios: {
          'range 50 widening off': () => NbRangeIndicator(
            rangeM: 50,
            isWidening: false,
            rangeLabel: 'Within 50 m',
            wideningLabel: 'Widening…',
          ),
          'range 500 widening on': () => NbRangeIndicator(
            rangeM: 500,
            isWidening: true,
            rangeLabel: 'Within 500 m',
            wideningLabel: 'Widening…',
          ),
          'person tile with free delivery': () => const NbNearbyPersonTile(
            name: 'Riya M.',
            initial: 'R',
            distanceLabel: '~28 m',
            itemLabel: 'Cold coffee',
            amountLabel: '₹58',
            platformLabel: 'Ordering on Blinkit',
            freeDeliveryLabel: '₹39 to go',
            isVerified: true,
            onTap: _noop,
          ),
          'person tile without free delivery': () => const NbNearbyPersonTile(
            name: 'Kunal S.',
            initial: 'K',
            distanceLabel: '~42 m away',
            itemLabel: 'Ice cream tub',
            amountLabel: '₹120',
            platformLabel: 'Zepto',
            onTap: _noop,
          ),
          'group tile with closes gap badge': () => const NbNearbyPersonTile(
            name: 'Riya + 2',
            initial: 'R',
            distanceLabel: '~28 m',
            platformLabel: '3 people in group · Cart ₹110',
            freeDeliveryLabel: '₹40 to free delivery',
            badgeLabel: 'Closes your gap',
            isGroup: true,
            onTap: _noop,
          ),
        },
      );
    }
  });
}
