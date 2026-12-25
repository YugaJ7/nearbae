import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/core/config/app_contact.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/failure_message.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/nearby/presentation/nearby_formatters.dart';
import 'package:nearbae/features/ratings/domain/rating_prompt.dart';
import 'package:nearbae/features/ratings/presentation/cubit/rating_cubit.dart';
import 'package:nearbae/features/safety/presentation/widgets/report_sheet.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Post-order rating screen for [promptId].
class RatingPage extends StatelessWidget {
  /// Creates a [RatingPage] for [promptId].
  const new({required this.promptId, super.key, this.cubit});

  /// Identifier of the open rating prompt.
  final String promptId;

  /// Optional pre-built cubit (primarily for widget and golden tests).
  final RatingCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final provided = cubit;
    if (provided != null) {
      return BlocProvider<RatingCubit>.value(
        value: provided,
        child: _RatingView(promptId: promptId),
      );
    }
    return _RatingView(promptId: promptId);
  }
}

class _RatingView extends StatelessWidget {
  const new({required this.promptId});

  final String promptId;

  void _goHome(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.nbColors;
    final t = context.nbText;

    return BlocConsumer<RatingCubit, RatingState>(
      listener: (context, state) {
        switch (state) {
          case RatingSubmitted():
            NbSnackBar.show(context, l10n.rating_thanks);
            _goHome(context);
          case RatingSkipped():
            _goHome(context);
          case RatingLoaded(:final actionFailure) when actionFailure != null:
            NbSnackBar.show(
              context,
              failureMessage(
                l10n,
                actionFailure,
                supportEmail: AppContact.supportEmail,
              ),
            );
          default:
            break;
        }
      },
      builder: (context, state) {
        final loaded = state is RatingLoaded ? state : null;
        return ScreenScaffold(
          isScrollable: loaded != null,
          header: Row(
            children: [
              NbIconButton(
                icon: NbIcons.arrowLeft,
                semanticLabel: l10n.common_back,
                onPressed: () => _goHome(context),
              ),
              const SizedBox(width: NbSpacing.sm),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.rating_title,
                    style: t.titleLarge.copyWith(color: c.textPrimary),
                  ),
                ),
              ),
            ],
          ),
          bottomActions: loaded == null
              ? null
              : _RatingBottomActions(state: loaded),
          body: switch (state) {
            RatingInitial() ||
            RatingLoading() ||
            RatingSubmitted() ||
            RatingSkipped() => const _RatingSkeleton(),
            RatingExpired() => StateScreen(
              icon: NbIcons.clock,
              title: l10n.rating_expired,
              primaryLabel: l10n.common_back,
              onPrimary: () => _goHome(context),
            ),
            RatingFailure(:final failure) => StateScreen(
              icon: switch (failure) {
                NetworkFailure() => NbIcons.wifiOff,
                ServerUnavailableFailure() => NbIcons.clock,
                _ => NbIcons.triangleAlert,
              },
              title: failure is ServerUnavailableFailure
                  ? l10n.common_server_waking_title
                  : l10n.error_unknown,
              body: failureMessage(
                l10n,
                failure,
                supportEmail: AppContact.supportEmail,
              ),
              primaryLabel: l10n.common_retry,
              onPrimary: () => context.read<RatingCubit>().load(promptId),
            ),
            RatingLoaded() => _RatingLoadedBody(state: state),
          },
        );
      },
    );
  }
}

class _RatingLoadedBody extends StatelessWidget {
  const new({required this.state});

  final RatingLoaded state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.nbColors;
    final t = context.nbText;
    final cubit = context.read<RatingCubit>();

    final tagByLabel = <String, RatingTag>{
      l10n.rating_tag_paid_on_time: RatingTag.paidOnTime,
      l10n.rating_tag_easy_handover: RatingTag.easyHandover,
      l10n.rating_tag_friendly: RatingTag.friendly,
    };
    final labelByTag = <RatingTag, String>{
      RatingTag.paidOnTime: l10n.rating_tag_paid_on_time,
      RatingTag.easyHandover: l10n.rating_tag_easy_handover,
      RatingTag.friendly: l10n.rating_tag_friendly,
    };
    final allTagLabels = tagByLabel.keys.toList(growable: false);
    final platformText = formatPlatformName(l10n, state.prompt.platform);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.rating_subtitle,
          style: t.displayScreen.copyWith(color: c.textPrimary),
        ),
        const SizedBox(height: NbSpacing.xs),
        Text(
          platformText,
          style: t.captionDefault.copyWith(color: c.textMuted),
        ),
        const SizedBox(height: NbSpacing.lg),
        for (var i = 0; i < state.prompt.targets.length; i++) ...[
          if (i > 0) const SizedBox(height: NbSpacing.md),
          _TargetCard(
            target: state.prompt.targets[i],
            subtitle: platformText,
            vote: state.votes[state.prompt.targets[i].userId],
            allTagLabels: allTagLabels,
            selectedTags: {
              for (final tag
                  in state.tags[state.prompt.targets[i].userId] ??
                      const <RatingTag>{})
                ?labelByTag[tag],
            },
            isSubmitting: state.isSubmitting,
            onVoteChanged: (vote) =>
                cubit.setVote(state.prompt.targets[i].userId, vote),
            onTagToggled: (label) {
              final tag = tagByLabel[label];
              if (tag != null) {
                cubit.toggleTag(state.prompt.targets[i].userId, tag);
              }
            },
          ),
        ],
      ],
    );
  }
}

class _TargetCard extends StatelessWidget {
  const new({
    required this.target,
    required this.subtitle,
    required this.vote,
    required this.allTagLabels,
    required this.selectedTags,
    required this.isSubmitting,
    required this.onVoteChanged,
    required this.onTagToggled,
  });

  final RatingTarget target;
  final String subtitle;
  final NbRatingVote? vote;
  final List<String> allTagLabels;
  final Set<String> selectedTags;
  final bool isSubmitting;
  final ValueChanged<NbRatingVote> onVoteChanged;
  final ValueChanged<String> onTagToggled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.nbColors;

    return Semantics(
      label: l10n.rating_semantic_member(target.firstName),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.bgSurface,
          borderRadius: NbRadius.all(NbRadius.md),
          border: Border.all(color: c.borderDefault),
        ),
        child: Padding(
          padding: const EdgeInsets.all(NbSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              NbRatingMemberRow(
                name: target.firstName,
                subtitle: subtitle,
                thumbsUpLabel: l10n.rating_thumbs_up,
                thumbsDownLabel: l10n.rating_thumbs_down,
                vote: vote,
                onVoteChanged: isSubmitting ? null : onVoteChanged,
                tags: allTagLabels,
                selectedTags: selectedTags,
                onTagToggled: isSubmitting ? null : onTagToggled,
              ),
              const SizedBox(height: NbSpacing.sm),
              NbButton(
                label: l10n.report_title,
                semanticLabel: l10n.report_person_semantic(target.firstName),
                variant: NbButtonVariant.text,
                compact: true,
                onPressed: isSubmitting
                    ? null
                    : () => unawaited(
                        showReportSheet(
                          context,
                          target: (
                            userId: target.userId,
                            name: target.firstName,
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RatingBottomActions extends StatelessWidget {
  const new({required this.state});

  final RatingLoaded state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<RatingCubit>();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NbButton(
          label: l10n.rating_submit,
          isLoading: state.isSubmitting,
          onPressed: state.isSubmitting || state.votes.isEmpty
              ? null
              : () => unawaited(cubit.submit()),
        ),
        const SizedBox(height: NbSpacing.sm),
        NbButton(
          label: l10n.rating_skip,
          variant: NbButtonVariant.text,
          onPressed: state.isSubmitting ? null : () => unawaited(cubit.skip()),
        ),
      ],
    );
  }
}

/// Placeholder while the rating prompt loads (no raw spinner, §9 skeletons).
class _RatingSkeleton extends StatelessWidget {
  const new();

  /// Member rows shown while loading (a group has up to three other members).
  static const int _rows = 3;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.common_loading_label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const NbSkeleton(width: 200, height: 28),
          const SizedBox(height: NbSpacing.sm),
          const NbSkeleton(width: 160, height: 16),
          const SizedBox(height: NbSpacing.xl),
          for (var i = 0; i < _rows; i++) ...const [
            NbSkeleton(height: 72, radius: NbRadius.md),
            SizedBox(height: NbSpacing.md),
          ],
        ],
      ),
    );
  }
}
