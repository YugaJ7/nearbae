import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';
import 'package:nearbae_widgetbook/use_cases/common.dart';
import 'package:widgetbook/widgetbook.dart';

String _formatDist(int m) => '$m m away';

void _noopId(String _) {}

List<WidgetbookComponent> radarOrganismComponents() => [
  component('NbRadar', [
    useCase(
      '3 neighbours',
      (_) => const Center(
        child: NbRadar(
          blips: [
            NbRadarBlip(
              id: '1',
              label: 'Riya',
              distanceM: 28,
              maxRangeM: 200,
              seed: 101,
            ),
            NbRadarBlip(
              id: '2',
              label: 'Kunal',
              distanceM: 95,
              maxRangeM: 200,
              seed: 202,
            ),
            NbRadarBlip(
              id: '3',
              label: 'Neha',
              distanceM: 170,
              maxRangeM: 200,
              seed: 303,
            ),
          ],
          scanRangeM: 200,
          onBlipTap: _noopId,
          youLabel: 'You',
          formatDistance: _formatDist,
          semanticLabel: 'Nearby radar',
        ),
      ),
    ),
    useCase(
      'With group blip',
      (_) => const Center(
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
              id: '2',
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
    ),
    useCase(
      'Empty',
      (_) => const Center(
        child: NbRadar(
          blips: [],
          scanRangeM: 50,
          onBlipTap: _noopId,
          youLabel: 'You',
          formatDistance: _formatDist,
          semanticLabel: 'Nearby radar',
        ),
      ),
    ),
  ]),
];

List<WidgetbookComponent> radarMoleculeComponents() => [
  component('NbLiveIntentStrip', [
    useCase(
      'Active intent',
      (context) => NbLiveIntentStrip(
        itemLabel: context.knobs.string(
          label: 'item',
          initialValue: 'Cold coffee · ₹58',
        ),
        platformLabel: context.knobs.string(
          label: 'platform',
          initialValue: 'Blinkit',
        ),
        minutesLeftLabel: context.knobs.string(
          label: 'minutes left',
          initialValue: '12 min left',
        ),
        editLabel: 'Edit',
        stopLabel: 'Stop',
        onEdit: noop,
        onStop: noop,
      ),
    ),
  ]),
  component('NbPlatformChipGroup', [
    useCase('Platforms', (context) {
      const platforms = [
        'Blinkit',
        'Zepto',
        'Swiggy Instamart',
        'Flipkart Minutes',
        'BigBasket',
        'Amazon Now',
      ];
      return NbPlatformChipGroup(
        platforms: platforms,
        selected: context.knobs.object.dropdown<String>(
          label: 'selected',
          options: platforms,
          initialOption: 'Blinkit',
        ),
        onSelected: _noopId,
      );
    }),
  ]),
  component('NbRangeIndicator', [
    useCase('Playground', (context) {
      final rangeM = context.knobs.object.dropdown<int>(
        label: 'rangeM',
        options: NbRangeIndicator.steps,
        initialOption: 200,
      );
      final widening = context.knobs.boolean(
        label: 'isWidening',
        initialValue: true,
      );
      return NbRangeIndicator(
        rangeM: rangeM,
        isWidening: widening,
        rangeLabel: 'Within $rangeM m',
        wideningLabel: 'Widening…',
      );
    }),
  ]),
  component('NbNearbyPersonTile', [
    useCase(
      'With and without free delivery',
      (_) => const Column(
        children: [
          NbNearbyPersonTile(
            name: 'Riya M.',
            initial: 'R',
            distanceLabel: '~28 m',
            itemLabel: 'Cold coffee',
            amountLabel: '₹58',
            platformLabel: 'Ordering on Blinkit',
            freeDeliveryLabel: '₹39 to go',
            isVerified: true,
            onTap: noop,
          ),
          SizedBox(height: NbSpacing.md),
          NbNearbyPersonTile(
            name: 'Kunal S.',
            initial: 'K',
            distanceLabel: '~42 m away',
            itemLabel: 'Ice cream tub',
            amountLabel: '₹120',
            platformLabel: 'Zepto',
            onTap: noop,
          ),
          SizedBox(height: NbSpacing.md),
          NbNearbyPersonTile(
            name: 'Riya + 2',
            initial: 'R',
            distanceLabel: '~28 m',
            platformLabel: '3 people in group · Cart ₹110',
            freeDeliveryLabel: '₹40 to free delivery',
            badgeLabel: 'Closes your gap',
            isGroup: true,
            onTap: noop,
          ),
        ],
      ),
    ),
  ]),
];
