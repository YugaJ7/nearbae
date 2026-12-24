import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/circles/presentation/widgets/join_circle_prompt.dart';
import 'package:nearbae/features/home/domain/home_greeting.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/intent/presentation/cubit/live_intent_cubit.dart';
import 'package:nearbae/features/intent/presentation/widgets/live_intent_strip_view.dart';
import 'package:nearbae/features/notifications/presentation/cubit/unread_notifications_cubit.dart';
import 'package:nearbae/features/session/presentation/bloc/session_bloc.dart';
import 'package:nearbae/features/session/presentation/bloc/session_state.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Main Home screen: greeting, delivery fees saved hero, "Start searching" CTA,
/// live-intent strip when active, and optional circle prompt.
class HomePage extends StatelessWidget {
  /// Creates a [HomePage].
  const new({
    required this.onStartSearching,
    required this.onOpenNearby,
    required this.onEditIntent,
    this.onOpenGroup,
    this.onOpenDevMenu,
    this.onJoinCircle,
    this.circlesEnabled = false,
    this.clock = DateTime.now,
    super.key,
  });

  /// Stable key for the primary "Start searching" CTA button.
  static const Key startSearchingKey = Key('home_start_searching_cta');

  /// Stable key for the "Open your group" button.
  static const Key openGroupKey = Key('home_open_group_cta');

  /// Stable key for the bell that opens the notification inbox.
  static const Key notificationsKey = Key('home_notifications_button');

  /// Stable key for the Home greeting title (long-press entry to dev menu).
  static const Key titleKey = Key('home_title');

  /// Called when the user taps "Start searching" with no active intent.
  final VoidCallback onStartSearching;

  /// Called when the user taps the live-intent strip or "Start searching"
  /// while an intent is active.
  final VoidCallback onOpenNearby;

  /// Called when the user taps Edit on the live-intent strip.
  final ValueChanged<LiveIntent> onEditIntent;

  /// Opens the group the user is currently in; replaces "Start searching",
  /// which the server refuses while in a group. Defaults to pushing
  /// [AppRoutes.group].
  final ValueChanged<String>? onOpenGroup;

  /// Called when the user long-presses the Home greeting in debug/profile
  /// builds.
  final VoidCallback? onOpenDevMenu;

  /// Optional override for tapping "Join a circle" when [circlesEnabled] is
  /// true. Defaults to navigating to [AppRoutes.circles].
  final VoidCallback? onJoinCircle;

  /// Whether circle onboarding and prompts are enabled.
  final bool circlesEnabled;

  /// Clock used to compute the time-of-day greeting.
  final DateTime Function() clock;

  static final NumberFormat _inr = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '\u20B9',
    decimalDigits: 0,
  );

  static String _formatInr(int amount) => _inr.format(amount);

  LiveIntentState? _watchLiveIntentState(BuildContext context) {
    try {
      return context.watch<LiveIntentCubit>().state;
    } on ProviderNotFoundException {
      return null;
    }
  }

  int _watchUnreadCount(BuildContext context) {
    try {
      return context.watch<UnreadNotificationsCubit>().state;
    } on ProviderNotFoundException {
      return 0;
    }
  }

  void _openGroup(BuildContext context, String groupId) {
    final open = onOpenGroup;
    if (open != null) return open(groupId);
    unawaited(context.push(AppRoutes.group.replaceFirst(':groupId', groupId)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.nbColors;
    final text = context.nbText;
    final sessionSummary = context
        .select<
          SessionBloc,
          ({
            bool isUnverified,
            String? displayName,
            int feesSavedInr,
            int ordersPooled,
            String? activeGroupId,
          })
        >((bloc) {
          final state = bloc.state;
          if (state is! SessionReady) {
            return (
              isUnverified: false,
              displayName: null,
              feesSavedInr: 0,
              ordersPooled: 0,
              activeGroupId: null,
            );
          }
          return (
            isUnverified: !state.user.verified,
            displayName: state.user.displayName,
            feesSavedInr: state.user.feesSavedInr,
            ordersPooled: state.user.ordersPooled,
            activeGroupId: state.user.activeGroupId,
          );
        });
    final activeGroupId = sessionSummary.activeGroupId;
    final liveState = _watchLiveIntentState(context);
    final hasLiveIntent = liveState is LiveIntentActive;
    final unreadCount = _watchUnreadCount(context);

    final firstName = greetingFirstName(
      sessionSummary.displayName,
      fallback: l10n.home_greeting_name_fallback,
    );
    final greeting = switch (greetingPeriodFor(clock())) {
      GreetingPeriod.morning => l10n.home_greeting_morning(firstName),
      GreetingPeriod.afternoon => l10n.home_greeting_afternoon(firstName),
      GreetingPeriod.evening => l10n.home_greeting_evening(firstName),
    };

    return ScreenScaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: NbSpacing.xl),
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: GestureDetector(
                    key: titleKey,
                    onLongPress: onOpenDevMenu,
                    child: Text(
                      greeting,
                      style: text.headingList.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: NbSpacing.md),
              NbIconButton(
                key: notificationsKey,
                icon: NbIcons.bell,
                semanticLabel: l10n.home_notifications_semantic(unreadCount),
                hasDot: unreadCount > 0,
                onPressed: () =>
                    unawaited(context.push(AppRoutes.notifications)),
              ),
            ],
          ),
          const SizedBox(height: NbSpacing.md),
          Semantics(
            label: l10n.home_savings_semantic(
              _formatInr(sessionSummary.feesSavedInr),
            ),
            excludeSemantics: true,
            child: SavingsCounter(
              overline: l10n.home_savings_overline,
              amount: sessionSummary.feesSavedInr,
              format: _formatInr,
              caption: l10n.home_savings_caption(sessionSummary.ordersPooled),
            ),
          ),
          const SizedBox(height: NbSpacing.sectionGap),
          if (activeGroupId != null)
            NbButton(
              key: openGroupKey,
              label: l10n.group_open_active,
              onPressed: () => _openGroup(context, activeGroupId),
            )
          else
            NbButton(
              key: startSearchingKey,
              label: l10n.home_start_searching_cta,
              onPressed: hasLiveIntent ? onOpenNearby : onStartSearching,
            ),
          if (hasLiveIntent) ...[
            const SizedBox(height: NbSpacing.sectionGap),
            Semantics(
              button: true,
              label: l10n.home_live_strip_open_nearby,
              child: NbPressable(
                onTap: onOpenNearby,
                child: LiveIntentStripView(onEdit: onEditIntent),
              ),
            ),
          ],
          if (circlesEnabled && sessionSummary.isUnverified) ...[
            const SizedBox(height: NbSpacing.sectionGap),
            JoinCirclePrompt(
              onJoin: onJoinCircle ?? () => context.go(AppRoutes.circles),
            ),
          ],
        ],
      ),
    );
  }
}
