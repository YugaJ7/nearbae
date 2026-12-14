import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/config/app_contact.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/widgets/app_state_views.dart';
import 'package:nearbae/features/circles/domain/circle.dart';
import 'package:nearbae/features/circles/presentation/bloc/circle_search_bloc.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Screen for searching and selecting a circle, jumping to women-only circles,
/// requesting a new circle, or skipping circle selection.
class ChooseCirclePage extends StatefulWidget {
  /// Creates a [ChooseCirclePage].
  const new({
    required this.onSkip,
    required this.onCircleSelected,
    required this.onRequestCircle,
    required this.onWomenOnly,
    required this.onBack,
    super.key,
  });

  /// Called when the user skips joining a circle.
  final VoidCallback onSkip;

  /// Called when the user taps a circle from the search results.
  final ValueChanged<Circle> onCircleSelected;

  /// Called when the user chooses to request a new circle.
  final VoidCallback onRequestCircle;

  /// Called when the user taps the women-only circle card.
  final VoidCallback onWomenOnly;

  /// Called when the user taps the back button.
  final VoidCallback onBack;

  @override
  State<ChooseCirclePage> createState() => _ChooseCirclePageState();
}

class _ChooseCirclePageState extends State<ChooseCirclePage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final l10n = context.l10n;

    return ScreenScaffold(
      header: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              NbIconButton(
                icon: NbIcons.arrowLeft,
                semanticLabel: l10n.common_back,
                onPressed: widget.onBack,
              ),
              const SizedBox(width: NbSpacing.md),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.circles_choose_header,
                    style: t.headingList.copyWith(color: c.textPrimary),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: NbSpacing.md),
          const NbDivider(),
        ],
      ),
      body: BlocBuilder<CircleSearchBloc, CircleSearchState>(
        builder: (context, state) {
          final isEmpty = state is CircleSearchEmpty;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.circles_choose_title,
                  style: t.titleLarge.copyWith(color: c.textPrimary),
                ),
              ),
              const SizedBox(height: NbSpacing.sm),
              Text(
                l10n.circles_choose_body,
                style: t.bodyDefault.copyWith(color: c.textMuted),
              ),
              const SizedBox(height: NbSpacing.sectionGap),
              Text(
                l10n.circles_choose_search_label,
                style: t.labelDefault.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: NbSpacing.sm),
              NbInput(
                hint: l10n.circles_choose_search_hint,
                controller: _searchController,
                leadingIcon: NbIcons.pin,
                textInputAction: TextInputAction.search,
                onChanged: (query) => context.read<CircleSearchBloc>().add(
                  CircleSearchEvent.queryChanged(query),
                ),
              ),
              const SizedBox(height: NbSpacing.lg),
              switch (state) {
                CircleSearchIdle() ||
                CircleSearchLoading() => const _CircleListSkeleton(),
                CircleSearchResults(:final items, :final myCircleIds) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < items.length; i++) ...[
                      if (i > 0) const SizedBox(height: NbSpacing.md),
                      _CircleResultTile(
                        circle: items[i],
                        isMember:
                            items[i].isMember ||
                            myCircleIds.contains(items[i].id),
                        onTap: () => widget.onCircleSelected(items[i]),
                      ),
                    ],
                  ],
                ),
                CircleSearchEmpty() => Center(
                  child: EmptyHint(
                    icon: NbIcons.search,
                    title: l10n.circles_choose_empty_title,
                    body: l10n.circles_choose_empty_body,
                    actionLabel: l10n.circles_choose_request_cta,
                    onAction: widget.onRequestCircle,
                  ),
                ),
                CircleSearchFailure(:final failure) => FailureStateView(
                  failure: failure,
                  supportEmail: AppContact.supportEmail,
                  onRetry: () => context.read<CircleSearchBloc>().add(
                    const CircleSearchEvent.started(),
                  ),
                ),
              },
              const SizedBox(height: NbSpacing.md),
              NbCircleTile(
                icon: NbIcons.shieldCheck,
                title: l10n.circles_choose_women_title,
                subtitle: l10n.circles_choose_women_subtitle,
                onTap: widget.onWomenOnly,
              ),
              if (!isEmpty) ...[
                const SizedBox(height: NbSpacing.sm),
                NbButton(
                  label: l10n.circles_choose_request_cta,
                  variant: NbButtonVariant.text,
                  isExpanded: false,
                  onPressed: widget.onRequestCircle,
                ),
              ],
              const SizedBox(height: NbSpacing.md),
              NbPrivacyNote(text: l10n.circles_choose_privacy_note),
            ],
          );
        },
      ),
      bottomActions: NbButton(
        label: l10n.circles_choose_skip,
        variant: NbButtonVariant.secondary,
        onPressed: widget.onSkip,
      ),
    );
  }
}

class _CircleResultTile extends StatelessWidget {
  const new({
    required this.circle,
    required this.isMember,
    required this.onTap,
  });

  final Circle circle;
  final bool isMember;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final baseSubtitle = l10n.circles_choose_tile_subtitle(
      circle.city,
      circle.memberCount,
    );
    final distance = circle.approxDistanceM;
    final subtitle = distance != null
        ? '$baseSubtitle · ${l10n.circles_choose_distance(distance)}'
        : baseSubtitle;

    return NbCircleTile(
      icon: circle.womenOnly ? NbIcons.shieldCheck : NbIcons.users,
      title: circle.name,
      subtitle: subtitle,
      badge: isMember ? l10n.circles_choose_member_badge : null,
      badgeTone: NbBadgeTone.success,
      onTap: onTap,
    );
  }
}

class _CircleListSkeleton extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    return Semantics(
      label: context.l10n.common_loading_label,
      liveRegion: true,
      child: ExcludeSemantics(
        child: Column(
          children: [
            for (var i = 0; i < 2; i++) ...[
              if (i > 0) const SizedBox(height: NbSpacing.md),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: c.bgCanvas,
                  borderRadius: NbRadius.all(NbRadius.xl),
                  border: Border.all(color: c.borderDefault),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(NbSpacing.lg),
                  child: Row(
                    children: [
                      NbSkeleton(
                        width: NbSizes.avatarLg,
                        height: NbSizes.avatarLg,
                        radius: NbRadius.lg,
                      ),
                      SizedBox(width: NbSpacing.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: NbSizes.skeletonTitleWidthFactor,
                              child: NbSkeleton(
                                height: NbSizes.skeletonTitleHeight,
                              ),
                            ),
                            SizedBox(height: NbSpacing.sm),
                            FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: NbSizes.skeletonSubtitleWidthFactor,
                              child: NbSkeleton(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
