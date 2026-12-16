import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/nearby/domain/nearby_person.dart';
import 'package:nearbae/features/nearby/presentation/nearby_formatters.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Radar + sorted neighbour list for the nearby loaded state.
class NearbyResultsView extends StatelessWidget {
  /// Creates a [NearbyResultsView].
  const new({
    required this.people,
    required this.radiusM,
    required this.onPersonTap,
    super.key,
  });

  /// Visible nearby people sorted closest first.
  final List<NearbyPerson> people;

  /// Active scan radius in metres.
  final RadiusM radiusM;

  /// Called when a neighbour is tapped on the radar or in the list.
  final ValueChanged<NearbyPerson> onPersonTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final l10n = context.l10n;

    final blips = [
      for (final person in people)
        NbRadarBlip(
          id: person.intentId,
          label: person.firstName,
          distanceM: person.distanceM,
          maxRangeM: radiusM.metres,
          seed: person.intentId.hashCode,
        ),
    ];

    void handleBlipTap(String intentId) {
      for (final person in people) {
        if (person.intentId == intentId) {
          onPersonTap(person);
          return;
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.nearby_radar_hint,
          style: t.captionDefault.copyWith(color: c.textMuted),
        ),
        const SizedBox(height: NbSpacing.sm),
        LayoutBuilder(
          builder: (context, constraints) {
            final radarSize = math.min(
              NbRadar.defaultSize,
              constraints.maxWidth,
            );
            return Center(
              child: NbRadar(
                size: radarSize,
                blips: blips,
                scanRangeM: radiusM.metres,
                onBlipTap: handleBlipTap,
                youLabel: l10n.nearby_radar_you,
                formatDistance: (d) => formatRadarDistance(l10n, d),
                semanticLabel: l10n.nearby_radar_semantic(
                  people.length,
                  radiusM.metres,
                ),
              ),
            );
          },
        ),
        const SizedBox(height: NbSpacing.sm),
        Align(
          alignment: Alignment.centerLeft,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: c.bgSurface,
              borderRadius: NbRadius.all(NbRadius.full),
              border: Border.all(color: c.borderDefault),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: NbSpacing.md,
                vertical: NbSpacing.xs,
              ),
              child: Text(
                l10n.nearby_radar_approx_badge,
                style: t.captionSmall.copyWith(color: c.textMuted),
              ),
            ),
          ),
        ),
        const SizedBox(height: NbSpacing.xl),
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  l10n.nearby_results_count(people.length),
                  style: t.headingSection.copyWith(color: c.textPrimary),
                ),
              ),
            ),
            const SizedBox(width: NbSpacing.sm),
            Text(
              l10n.nearby_results_sort,
              style: t.captionDefault.copyWith(color: c.textMuted),
            ),
          ],
        ),
        const SizedBox(height: NbSpacing.md),
        for (var i = 0; i < people.length; i++) ...[
          if (i > 0) const SizedBox(height: NbSpacing.sm),
          _buildPersonTile(l10n, people[i]),
        ],
      ],
    );
  }

  Widget _buildPersonTile(AppLocalizations l10n, NearbyPerson person) {
    final initial = formatAvatarInitial(person.firstName);
    final platformName = formatPlatformName(l10n, person.platform);
    final platformLine = switch (person.mode) {
      IntentMode.ordering => l10n.nearby_person_ordering_on(platformName),
      IntentMode.needItem => l10n.nearby_person_needs_on(platformName),
    };

    return NbNearbyPersonTile(
      name: person.firstName,
      initial: initial,
      distanceLabel: formatApproxDistance(l10n, person.distanceM),
      itemLabel: person.itemName,
      amountLabel: formatAmountInr(l10n, person.amountInr),
      platformLabel: platformLine,
      freeDeliveryLabel: formatFreeDeliveryGap(l10n, person.freeDeliveryGapInr),
      onTap: () => onPersonTap(person),
    );
  }
}
