import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/nearby/domain/nearby_person.dart';
import 'package:nearbae/features/nearby/presentation/nearby_formatters.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Opens the neighbour details bottom sheet with an **Ask** action.
Future<void> showNearbyPersonAskSheet(
  BuildContext context,
  NearbyPerson person, {
  required VoidCallback onAsk,
}) {
  final l10n = context.l10n;
  final platformName = formatPlatformName(l10n, person.platform);
  final platformLine = switch (person.mode) {
    IntentMode.ordering => l10n.nearby_person_ordering_on(platformName),
    IntentMode.needItem => l10n.nearby_person_needs_on(platformName),
  };

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => SheetScaffold(
      title: person.firstName,
      closeLabel: l10n.common_back,
      onClose: () => Navigator.of(sheetContext).pop(),
      actions: Semantics(
        button: true,
        label: l10n.requests_ask_semantic(person.firstName),
        excludeSemantics: true,
        child: NbButton(
          label: l10n.requests_ask_button,
          onPressed: () {
            Navigator.of(sheetContext).pop();
            onAsk();
          },
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          DetailRow(
            label: l10n.intent_sheet_item_label,
            value: person.itemName,
          ),
          DetailRow(
            label: l10n.intent_sheet_amount_label,
            value: formatAmountInr(l10n, person.amountInr),
            isEmphasised: true,
          ),
          DetailRow(
            label: l10n.intent_sheet_platform_label,
            value: platformLine,
          ),
          DetailRow(
            label: formatApproxDistance(l10n, person.distanceM),
            value: formatFreeDeliveryGap(l10n, person.freeDeliveryGapInr) ?? '',
          ),
        ],
      ),
    ),
  );
}

/// Radar + sorted neighbour list for the nearby loaded state.
class NearbyResultsView extends StatelessWidget {
  /// Creates a [NearbyResultsView].
  const new({
    required this.people,
    required this.radiusM,
    required this.onPersonTap,
    this.onAskPerson,
    super.key,
  });

  /// Approximate width of the compact "Ask" button plus its leading
  /// [NbSpacing.md] gap, so row dividers stop before the action column.
  static const double _dividerEndIndent = 52 + NbSpacing.md;

  /// Visible nearby people sorted closest first.
  final List<NearbyPerson> people;

  /// Active scan radius in metres.
  final RadiusM radiusM;

  /// Called when a neighbour is tapped on the radar or in the list.
  final ValueChanged<NearbyPerson> onPersonTap;

  /// Called when the **Ask** button on a neighbour row is tapped.
  ///
  /// Falls back to [onPersonTap] when null.
  final ValueChanged<NearbyPerson>? onAskPerson;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final l10n = context.l10n;

    final blips = people
        .map(
          (person) => NbRadarBlip(
            id: person.intentId,
            label: person.firstName,
            distanceM: person.distanceM,
            maxRangeM: radiusM.metres,
            seed: person.intentId.hashCode,
          ),
        )
        .toList();

    void handleBlipTap(String intentId) {
      final person = people.where((p) => p.intentId == intentId).firstOrNull;
      if (person != null) onPersonTap(person);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: c.bgSurface,
            borderRadius: NbRadius.all(NbRadius.lg),
            border: Border.all(color: c.borderDefault),
          ),
          child: ClipRRect(
            borderRadius: NbRadius.all(NbRadius.lg),
            child: Stack(
              children: [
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
                Positioned(
                  top: NbSpacing.md,
                  left: NbSpacing.md,
                  right: NbSpacing.md,
                  child: IgnorePointer(
                    child: Text(
                      l10n.nearby_radar_hint,
                      style: t.captionDefault.copyWith(color: c.textPrimary),
                    ),
                  ),
                ),
                Positioned(
                  bottom: NbSpacing.md,
                  left: NbSpacing.md,
                  child: IgnorePointer(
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
                ),
              ],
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
                  style: t.headingList.copyWith(color: c.textPrimary),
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
        const SizedBox(height: NbSpacing.sm),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: people.length,
          separatorBuilder: (_, _) => Divider(
            height: 1,
            thickness: 1,
            color: c.borderDefault,
            endIndent: _dividerEndIndent,
          ),
          itemBuilder: (context, index) =>
              _buildPersonTile(context, l10n, people[index]),
        ),
      ],
    );
  }

  Widget _buildPersonTile(
    BuildContext context,
    AppLocalizations l10n,
    NearbyPerson person,
  ) {
    final initial = formatAvatarInitial(person.firstName);
    final platformName = formatPlatformName(l10n, person.platform);
    final platformLine = switch (person.mode) {
      IntentMode.ordering => l10n.nearby_person_ordering_on(platformName),
      IntentMode.needItem => l10n.nearby_person_needs_on(platformName),
    };

    return Row(
      children: [
        Expanded(
          child: NbNearbyPersonTile(
            name: person.firstName,
            initial: initial,
            distanceLabel: formatApproxDistance(l10n, person.distanceM),
            itemLabel: person.itemName,
            amountLabel: formatAmountInr(l10n, person.amountInr),
            platformLabel: platformLine,
            freeDeliveryLabel: formatFreeDeliveryGap(
              l10n,
              person.freeDeliveryGapInr,
            ),
            onTap: () => onPersonTap(person),
          ),
        ),
        const SizedBox(width: NbSpacing.md),
        Semantics(
          button: true,
          label: l10n.requests_ask_semantic(person.firstName),
          excludeSemantics: true,
          child: NbButton(
            label: l10n.requests_ask_button,
            variant: NbButtonVariant.tonal,
            compact: true,
            isExpanded: false,
            onPressed: () => (onAskPerson ?? onPersonTap)(person),
          ),
        ),
      ],
    );
  }
}
