import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/config/app_contact.dart';
import 'package:nearbae/core/errors/failure_message.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/match/domain/match_group.dart';
import 'package:nearbae/features/match/presentation/cubit/match_cubit.dart';
import 'package:nearbae/features/nearby/presentation/nearby_formatters.dart';
import 'package:nearbae/features/session/presentation/bloc/session_bloc.dart';
import 'package:nearbae/features/session/presentation/bloc/session_state.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Screen celebrating a matched order group and linking to the group chat.
class MatchPage extends StatelessWidget {
  /// Creates a [MatchPage] for [groupId].
  const new({required this.groupId, super.key, this.cubit, this.currentUserId});

  /// Identifier of the matched group.
  final String groupId;

  /// Optional pre-built cubit (primarily for widget and golden tests).
  final MatchCubit? cubit;

  /// Optional override for the current user's id (defaults to [SessionBloc]).
  final String? currentUserId;

  @override
  Widget build(BuildContext context) {
    final provided = cubit;
    if (provided != null) {
      return BlocProvider<MatchCubit>.value(
        value: provided,
        child: _MatchView(groupId: groupId, currentUserId: currentUserId),
      );
    }
    // The router provides the cubit (app_router.dart).
    return _MatchView(groupId: groupId, currentUserId: currentUserId);
  }
}

class _MatchView extends StatelessWidget {
  const new({required this.groupId, this.currentUserId});

  final String groupId;
  final String? currentUserId;

  String? _resolveCurrentUserId(BuildContext context) {
    if (currentUserId != null) return currentUserId;
    try {
      final state = context.read<SessionBloc>().state;
      return state is SessionReady ? state.user.id : null;
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final meId = _resolveCurrentUserId(context);

    return BlocBuilder<MatchCubit, MatchState>(
      builder: (context, state) {
        return ScreenScaffold(
          isScrollable: state is! MatchFailure,
          header: const SizedBox.shrink(),
          body: switch (state) {
            MatchInitial() || MatchLoading() => const _MatchSkeleton(),
            MatchLoaded(:final group) => _MatchLoadedBody(
              group: group,
              currentUserId: meId,
            ),
            MatchFailure(:final failure) => StateScreen(
              icon: NbIcons.triangleAlert,
              title: l10n.error_unknown,
              body: failureMessage(
                l10n,
                failure,
                supportEmail: AppContact.supportEmail,
              ),
              primaryLabel: l10n.common_retry,
              onPrimary: () => context.read<MatchCubit>().load(groupId),
            ),
          },
        );
      },
    );
  }
}

class _MatchSkeleton extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.common_loading_label,
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NbSkeleton(height: NbSizes.avatarLg * 3, radius: NbRadius.lg),
        SizedBox(height: NbSpacing.xl),
        FractionallySizedBox(
          widthFactor: NbSizes.skeletonTitleWidthFactor,
          child: NbSkeleton(height: NbSizes.skeletonTitleHeight),
        ),
        SizedBox(height: NbSpacing.md),
        FractionallySizedBox(
          widthFactor: NbSizes.skeletonSubtitleWidthFactor,
          child: NbSkeleton(),
        ),
        SizedBox(height: NbSpacing.xl),
        NbSkeleton(height: NbSizes.buttonHeight),
      ],
    ),
  );
}

class _MatchLoadedBody extends StatefulWidget {
  const new({required this.group, this.currentUserId});

  final MatchGroup group;
  final String? currentUserId;

  @override
  State<_MatchLoadedBody> createState() => _MatchLoadedBodyState();
}

class _MatchLoadedBodyState extends State<_MatchLoadedBody>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: NbMotion.slow,
  );

  /// The two member pills slide in from their own side of the map…
  late final CurvedAnimation _slide = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, _pillsEnd, curve: NbMotion.slowCurve),
  );

  /// …then the check badge pops between them.
  late final CurvedAnimation _pop = CurvedAnimation(
    parent: _controller,
    curve: const Interval(_popStart, 1, curve: NbMotion.slowCurve),
  );
  late final CurvedAnimation _fade = CurvedAnimation(
    parent: _controller,
    curve: NbMotion.mediumCurve,
  );
  late final Animation<Offset> _fromLeft = Tween<Offset>(
    begin: const Offset(-1, 0),
    end: Offset.zero,
  ).animate(_slide);
  late final Animation<Offset> _fromRight = Tween<Offset>(
    begin: const Offset(1, 0),
    end: Offset.zero,
  ).animate(_slide);
  bool _initialized = false;

  /// Share of the entrance after which the pills have arrived.
  static const double _pillsEnd = 0.7;

  /// Share of the entrance at which the badge starts to pop.
  static const double _popStart = 0.5;

  /// Width-to-height ratio of the map card behind the two member pills.
  static const double _mapAspectRatio = 1.35;

  /// Largest share of the map width one member pill may take.
  static const double _pillMaxWidthFactor = 0.45;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    unawaited(HapticFeedback.lightImpact());
    if (NbMotion.reduceMotion(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _slide.dispose();
    _pop.dispose();
    _fade.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.nbColors;
    final t = context.nbText;
    final group = widget.group;
    final activeMembers = group.members.where((m) => m.isActive).toList();
    final members = activeMembers.isNotEmpty ? activeMembers : group.members;

    final meId = widget.currentUserId;
    final mine = members.firstWhere(
      (m) => meId != null && m.userId == meId,
      orElse: () => members.first,
    );
    final others = members.where((m) => m.userId != mine.userId).toList();
    final primaryOther = others.isNotEmpty ? others.first : members.last;
    final platformName = formatPlatformName(l10n, group.platform);
    final totalCartInr = members.fold<int>(0, (sum, m) => sum + m.shareInr);

    return Semantics(
      label: l10n.match_semantic(primaryOther.firstName),
      child: FadeTransition(
        opacity: _fade,
        alwaysIncludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            NbMapBackdrop(
              aspectRatio: _mapAspectRatio,
              child: Padding(
                padding: const EdgeInsets.all(NbSpacing.xl),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final pillMaxWidth =
                        constraints.maxWidth * _pillMaxWidthFactor;
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        Align(
                          alignment: Alignment.topCenter,
                          child: ScaleTransition(
                            scale: _pop,
                            child: Container(
                              width: NbSizes.minTapTarget,
                              height: NbSizes.minTapTarget,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: c.bgSurface,
                                borderRadius: NbRadius.all(NbRadius.md),
                                border: Border.all(color: c.borderWarning),
                              ),
                              child: NbIcon(
                                NbIcons.check,
                                color: c.textPrimary,
                              ),
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.bottomLeft,
                          child: SlideTransition(
                            position: _fromLeft,
                            child: _MemberPill(
                              label: l10n.nearby_radar_you,
                              isPrimary: true,
                              maxWidth: pillMaxWidth,
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: SlideTransition(
                            position: _fromRight,
                            child: _MemberPill(
                              label: primaryOther.firstName,
                              isPrimary: false,
                              maxWidth: pillMaxWidth,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: NbSpacing.xl),
            Text(
              platformName.toUpperCase(),
              style: t.monoOverline.copyWith(color: c.textMuted),
            ),
            const SizedBox(height: NbSpacing.xs),
            Text(
              l10n.match_title,
              style: t.displayHero.copyWith(color: c.textPrimary),
            ),
            const SizedBox(height: NbSpacing.sm),
            Text(
              l10n.match_body(primaryOther.firstName),
              style: t.bodyDefault.copyWith(color: c.textMuted),
            ),
            const SizedBox(height: NbSpacing.lg),
            for (final other in (others.isNotEmpty ? others : [primaryOther]))
              Padding(
                padding: const EdgeInsets.only(bottom: NbSpacing.sm),
                child: _MatchedMemberCard(member: other),
              ),
            const SizedBox(height: NbSpacing.sm),
            DecoratedBox(
              decoration: BoxDecoration(
                color: c.bgSurface,
                borderRadius: NbRadius.all(NbRadius.md),
                border: Border.all(color: c.borderDefault),
              ),
              child: Padding(
                padding: const EdgeInsets.all(NbSpacing.md),
                child: Text(
                  l10n.match_together_total(
                    formatAmountInr(l10n, totalCartInr),
                    platformName,
                  ),
                  style: t.bodyStrong.copyWith(color: c.textPrimary),
                ),
              ),
            ),
            const SizedBox(height: NbSpacing.xl),
            NbButton(
              label: l10n.match_open_group,
              onPressed: () =>
                  context.go('/groups/${Uri.encodeComponent(group.id)}'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MemberPill extends StatelessWidget {
  const new({
    required this.label,
    required this.isPrimary,
    required this.maxWidth,
  });

  final String label;
  final bool isPrimary;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: isPrimary ? c.bgAccent : c.bgSurface,
          borderRadius: NbRadius.all(NbRadius.full),
          border: isPrimary ? null : Border.all(color: c.borderDefault),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: NbSpacing.lg,
            vertical: NbSpacing.sm,
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.bodyStrong.copyWith(
              color: isPrimary ? c.textOnInverse : c.textAccent,
            ),
          ),
        ),
      ),
    );
  }
}

class _MatchedMemberCard extends StatelessWidget {
  const new({required this.member});

  final MatchMember member;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.nbColors;
    final t = context.nbText;
    final circle = member.verifiedCircleName;
    final cartLine = [
      ?circle,
      l10n.match_member_cart(formatAmountInr(l10n, member.shareInr)),
    ].join(' · ');

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgSurface,
        borderRadius: NbRadius.all(NbRadius.md),
        border: Border.all(color: c.borderDefault),
      ),
      child: Padding(
        padding: const EdgeInsets.all(NbSpacing.md),
        child: Row(
          children: [
            NbAvatar(name: member.firstName),
            const SizedBox(width: NbSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    member.firstName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.bodyStrong.copyWith(color: c.textPrimary),
                  ),
                  const SizedBox(height: NbSpacing.xxs),
                  Text(
                    cartLine,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.captionDefault.copyWith(color: c.textMuted),
                  ),
                ],
              ),
            ),
            if (circle != null) ...[
              const SizedBox(width: NbSpacing.sm),
              NbVerifiedBadge(semanticLabel: circle),
            ],
            if (member.ratingUp > 0) ...[
              const SizedBox(width: NbSpacing.sm),
              Semantics(
                label: context.l10n.match_member_rating_up_semantic(
                  member.ratingUp,
                ),
                excludeSemantics: true,
                child: Text(
                  context.l10n.match_member_rating_up(member.ratingUp),
                  style: t.captionDefault.copyWith(color: c.textMuted),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
