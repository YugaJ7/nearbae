import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/nearby/domain/nearby_person.dart';
import 'package:nearbae/features/nearby/presentation/nearby_formatters.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

String _entryDisplayName(AppLocalizations l10n, NearbyPerson entry) {
  if (entry.kind != NearbyEntryKind.group) return entry.firstName;
  final first = entry.memberFirstNames.firstOrNull?.trim() ?? '';
  final count = entry.memberCount ?? entry.memberFirstNames.length;
  final others = count - 1;
  if (first.isNotEmpty && others > 0) {
    return l10n.nearby_group_name(first, others);
  }
  if (first.isNotEmpty) return first;
  return l10n.nearby_group_members(count);
}

String _cartLabel(AppLocalizations l10n, int cartValueInr) =>
    l10n.nearby_person_cart(formatAmountInr(l10n, cartValueInr));

String _gapLabel(AppLocalizations l10n, int freeDeliveryGapInr) =>
    freeDeliveryGapInr <= 0
    ? l10n.nearby_person_gap_done
    : l10n.nearby_person_gap(formatAmountInr(l10n, freeDeliveryGapInr));

/// Opens the neighbour or group details bottom sheet with an **Ask** / **Join** action.
Future<void> showNearbyPersonAskSheet(
  BuildContext context,
  NearbyPerson person, {
  required VoidCallback onAsk,
}) {
  final l10n = context.l10n;
  final isGroup = person.kind == NearbyEntryKind.group;
  final displayName = _entryDisplayName(l10n, person);
  final platformName = formatPlatformName(l10n, person.platform);
  final memberCount = person.memberCount ?? person.memberFirstNames.length;
  final cartText = _cartLabel(l10n, person.cartValueInr);
  final gapText = _gapLabel(l10n, person.freeDeliveryGapInr);
  final actionLabel = isGroup
      ? l10n.nearby_group_join
      : l10n.requests_ask_button;
  final actionSemantic = isGroup
      ? l10n.nearby_group_semantic(
          memberCount,
          platformName,
          formatAmountInr(l10n, person.cartValueInr),
          person.distanceM,
        )
      : l10n.requests_ask_semantic(person.firstName);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => SheetScaffold(
      title: displayName,
      closeLabel: l10n.common_back,
      onClose: () => Navigator.of(sheetContext).pop(),
      actions: Semantics(
        button: true,
        label: actionSemantic,
        excludeSemantics: true,
        child: NbButton(
          label: actionLabel,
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
          if (isGroup)
            DetailRow(
              label: l10n.nearby_group_members(memberCount),
              value: person.memberFirstNames.join(', '),
            ),
          DetailRow(label: cartText, value: gapText, isEmphasised: true),
          DetailRow(
            label: l10n.intent_sheet_platform_label,
            value: platformName,
          ),
          DetailRow(
            label: formatApproxDistance(l10n, person.distanceM),
            value: person.landmark ?? '',
          ),
        ],
      ),
    ),
  );
}

/// Shared radar card used across loaded, scanning, and nobody-nearby states.
class NearbyRadarCard extends StatelessWidget {
  /// Creates a [NearbyRadarCard].
  const new({
    required this.radiusM,
    this.blips = const [],
    this.entryCount = 0,
    this.onBlipTap,
    this.showHint = false,
    super.key,
  });

  /// Active scan radius in metres.
  final RadiusM radiusM;

  /// Blips to plot on the radar.
  final List<NbRadarBlip> blips;

  /// Number of nearby entries (used in the radar's semantic label).
  final int entryCount;

  /// Called when a blip is tapped.
  final ValueChanged<String>? onBlipTap;

  /// Whether to show the "Tap a name to send a request" hint.
  final bool showHint;

  static void _noopTap(String _) {}

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final l10n = context.l10n;

    return DecoratedBox(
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
                    onBlipTap: onBlipTap ?? _noopTap,
                    youLabel: l10n.nearby_radar_you,
                    formatDistance: (d) => formatRadarDistance(l10n, d),
                    semanticLabel: l10n.nearby_radar_semantic(
                      entryCount,
                      radiusM.metres,
                    ),
                  ),
                );
              },
            ),
            if (showHint)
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
    );
  }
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

    final blips = people.map((entry) {
      if (entry.kind == NearbyEntryKind.group) {
        return NbRadarBlip(
          id: entry.intentId,
          label: _entryDisplayName(l10n, entry),
          distanceM: entry.distanceM,
          maxRangeM: radiusM.metres,
          seed: entry.intentId.hashCode,
          isGroup: true,
          subtitle: _cartLabel(l10n, entry.cartValueInr),
        );
      }
      return NbRadarBlip(
        id: entry.intentId,
        label: entry.firstName,
        distanceM: entry.distanceM,
        maxRangeM: radiusM.metres,
        seed: entry.intentId.hashCode,
      );
    }).toList();

    void handleBlipTap(String intentId) {
      final person = people.where((p) => p.intentId == intentId).firstOrNull;
      if (person != null) onPersonTap(person);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        NearbyRadarCard(
          radiusM: radiusM,
          blips: blips,
          entryCount: people.length,
          onBlipTap: handleBlipTap,
          showHint: true,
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
              l10n.nearby_results_best_fit,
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
    NearbyPerson entry,
  ) {
    final isGroup = entry.kind == NearbyEntryKind.group;
    final displayName = _entryDisplayName(l10n, entry);
    final initial = formatAvatarInitial(displayName);
    final cart = _cartLabel(l10n, entry.cartValueInr);
    final gap = _gapLabel(l10n, entry.freeDeliveryGapInr);
    final badge = entry.closesMyGap ? l10n.nearby_person_closes_gap : null;
    final memberCount = entry.memberCount ?? entry.memberFirstNames.length;
    final platformName = formatPlatformName(l10n, entry.platform);
    final subtitle = isGroup
        ? '${l10n.nearby_group_members(memberCount)} · $cart'
        : cart;
    final buttonLabel = isGroup
        ? l10n.nearby_group_join
        : l10n.requests_ask_button;
    final semanticLabel = isGroup
        ? l10n.nearby_group_semantic(
            memberCount,
            platformName,
            formatAmountInr(l10n, entry.cartValueInr),
            entry.distanceM,
          )
        : l10n.requests_ask_semantic(entry.firstName);

    return Row(
      children: [
        Expanded(
          child: NbNearbyPersonTile(
            name: displayName,
            initial: initial,
            distanceLabel: formatApproxDistance(l10n, entry.distanceM),
            platformLabel: subtitle,
            freeDeliveryLabel: gap,
            badgeLabel: badge,
            semanticLabel: isGroup ? semanticLabel : null,
            isGroup: isGroup,
            onTap: () => onPersonTap(entry),
          ),
        ),
        const SizedBox(width: NbSpacing.md),
        Semantics(
          button: true,
          label: semanticLabel,
          excludeSemantics: true,
          child: NbButton(
            label: buttonLabel,
            variant: NbButtonVariant.tonal,
            compact: true,
            isExpanded: false,
            onPressed: () => (onAskPerson ?? onPersonTap)(entry),
          ),
        ),
      ],
    );
  }
}
