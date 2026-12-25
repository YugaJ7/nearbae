import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/core/config/app_contact.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/failure_message.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/notifications/domain/inbox_item.dart';
import 'package:nearbae/features/notifications/presentation/cubit/inbox_cubit.dart';
import 'package:nearbae/features/notifications/presentation/inbox_formatters.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Notification inbox: rows of the last 30 days, grouped by day.
class InboxPage extends StatefulWidget {
  /// Creates an [InboxPage].
  const new({super.key, this.onOpenRoute, this.clock = DateTime.now});

  /// Overrides opening a row's target (tests).
  final ValueChanged<String>? onOpenRoute;

  /// Clock used for "2 min ago" and the day headings.
  final DateTime Function() clock;

  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<InboxPage> {
  late final AppLifecycleListener _lifecycle;
  bool _isAppShown = true;
  bool _isRouteCurrent = true;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onShow: () => _setAppShown(isShown: true),
      onHide: () => _setAppShown(isShown: false),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isRouteCurrent = ModalRoute.isCurrentOf(context) ?? true;
    _reportVisibility();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _setAppShown({required bool isShown}) {
    _isAppShown = isShown;
    _reportVisibility();
  }

  void _reportVisibility() => context.read<InboxCubit>().setVisible(
    isVisible: _isAppShown && _isRouteCurrent,
  );

  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  void _open(BuildContext context, InboxItem item) {
    final route = inboxRoute(item);
    final override = widget.onOpenRoute;
    if (override != null) return override(route);
    final path = Uri.parse(route).path;
    if (path == AppRoutes.home || path == AppRoutes.nearby) {
      context.go(route);
    } else {
      unawaited(context.push(route));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.nbColors;
    final t = context.nbText;

    return BlocConsumer<InboxCubit, InboxState>(
      listenWhen: (previous, current) =>
          _loadMoreFailureOf(previous) != _loadMoreFailureOf(current),
      listener: (context, state) {
        if (_loadMoreFailureOf(state) case final loadMoreFailure?) {
          NbSnackBar.show(
            context,
            failureMessage(
              l10n,
              loadMoreFailure,
              supportEmail: AppContact.supportEmail,
            ),
          );
        }
      },
      builder: (context, state) {
        return ScreenScaffold(
          isScrollable: false,
          header: Row(
            children: [
              NbIconButton(
                icon: NbIcons.arrowLeft,
                semanticLabel: l10n.common_back,
                onPressed: () => _goBack(context),
              ),
              const SizedBox(width: NbSpacing.sm),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.inbox_title,
                    style: t.titleLarge.copyWith(color: c.textPrimary),
                  ),
                ),
              ),
            ],
          ),
          body: switch (state) {
            InboxInitial() || InboxLoading() => const _InboxSkeleton(),
            InboxEmpty() => StateScreen(
              icon: NbIcons.bell,
              title: l10n.inbox_empty_title,
              body: l10n.inbox_empty_body,
              primaryLabel: l10n.common_back,
              onPrimary: () => _goBack(context),
            ),
            InboxOffline() => StateScreen(
              icon: NbIcons.wifiOff,
              title: l10n.error_network,
              primaryLabel: l10n.common_retry,
              onPrimary: () => unawaited(context.read<InboxCubit>().load()),
            ),
            InboxError(:final failure) => StateScreen(
              icon: failure is ServerUnavailableFailure
                  ? NbIcons.clock
                  : NbIcons.triangleAlert,
              title: failure is ServerUnavailableFailure
                  ? l10n.common_server_waking_title
                  : l10n.error_unknown,
              body: failureMessage(
                l10n,
                failure,
                supportEmail: AppContact.supportEmail,
              ),
              primaryLabel: l10n.common_retry,
              onPrimary: () => unawaited(context.read<InboxCubit>().load()),
            ),
            InboxLoaded() => _InboxList(
              state: state,
              now: widget.clock(),
              onOpen: (item) => _open(context, item),
            ),
          },
        );
      },
    );
  }
}

AppFailure? _loadMoreFailureOf(InboxState state) => switch (state) {
  InboxLoaded(:final loadMoreFailure) => loadMoreFailure,
  _ => null,
};

class _InboxList extends StatelessWidget {
  const new({required this.state, required this.now, required this.onOpen});

  static const double _loadMoreExtent = 160;

  final InboxLoaded state;
  final DateTime now;
  final ValueChanged<InboxItem> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.nbColors;
    final t = context.nbText;
    final cubit = context.read<InboxCubit>();
    final days = groupInboxByDay(state.items);

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (state.nextBefore != null &&
            !state.isLoadingMore &&
            state.loadMoreFailure == null &&
            notification.metrics.pixels >=
                notification.metrics.maxScrollExtent - _loadMoreExtent) {
          unawaited(cubit.loadMore());
        }
        return false;
      },
      child: ListView(
        padding: const EdgeInsets.only(bottom: NbSpacing.xl),
        children: [
          Text(
            l10n.inbox_title,
            style: t.displayScreen.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: NbSpacing.xs),
          Text(
            l10n.inbox_subtitle,
            style: t.bodyDefault.copyWith(color: c.textMuted),
          ),
          for (final (index, (:day, :items)) in days.indexed)
            NbEntrance(
              key: ValueKey(day),
              id: '$day',
              index: index,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: NbSpacing.lg),
                  Semantics(
                    header: true,
                    child: Text(
                      inboxDayLabel(context, day, now),
                      style: t.labelDefault.copyWith(color: c.textSecondary),
                    ),
                  ),
                  const SizedBox(height: NbSpacing.sm),
                  _InboxCard(
                    children: [
                      for (final item in items)
                        _InboxRow(
                          key: ValueKey(item.id),
                          item: item,
                          now: now,
                          onTap: () => onOpen(item),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          if (state.isLoadingMore) ...[
            const SizedBox(height: NbSpacing.lg),
            const Center(child: CircularProgressIndicator()),
          ] else if (state.nextBefore != null) ...[
            // Also reachable when the first page does not fill the screen.
            const SizedBox(height: NbSpacing.lg),
            NbButton(
              label: state.loadMoreFailure != null
                  ? l10n.common_retry
                  : l10n.inbox_load_more,
              variant: NbButtonVariant.secondary,
              onPressed: () => unawaited(cubit.loadMore()),
            ),
          ],
        ],
      ),
    );
  }
}

class _InboxCard extends StatelessWidget {
  const new({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgSurface,
        borderRadius: NbRadius.all(NbRadius.md),
        border: Border.all(color: c.borderDefault),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: NbSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}

class _InboxRow extends StatelessWidget {
  const new({
    required this.item,
    required this.now,
    required this.onTap,
    super.key,
  });

  final InboxItem item;
  final DateTime now;
  final VoidCallback onTap;

  static NbIcons _iconOf(InboxItemKind kind) => switch (kind) {
    InboxItemKind.nearby => NbIcons.mapPin,
    InboxItemKind.request => NbIcons.bell,
    InboxItemKind.payment => NbIcons.creditCard,
    InboxItemKind.order => NbIcons.fileText,
    InboxItemKind.message => NbIcons.messageCircle,
    InboxItemKind.other => NbIcons.info,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.nbColors;
    final t = context.nbText;
    final time = inboxTimeLabel(context, item.createdAt, now);

    return Semantics(
      button: true,
      label: [
        if (!item.isRead) l10n.inbox_item_unread,
        item.body,
        time,
      ].join(', '),
      excludeSemantics: true,
      onTap: onTap,
      child: NbPressable(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: NbSpacing.lg,
            vertical: NbSpacing.md,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NbIcon(
                _iconOf(item.kind),
                size: NbSizes.iconSm,
                color: c.iconPrimary,
              ),
              const SizedBox(width: NbSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.body,
                      style: (item.isRead ? t.bodyDefault : t.bodyStrong)
                          .copyWith(
                            color: item.isRead
                                ? c.textSecondary
                                : c.textPrimary,
                          ),
                    ),
                    const SizedBox(height: NbSpacing.xxs),
                    Text(
                      time,
                      style: t.captionDefault.copyWith(color: c.textMuted),
                    ),
                  ],
                ),
              ),
              if (!item.isRead) ...[
                const SizedBox(width: NbSpacing.md),
                const Padding(
                  padding: EdgeInsets.only(top: NbSpacing.sm),
                  child: NbUnreadDot(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _InboxSkeleton extends StatelessWidget {
  const new();

  static const int _rows = 5;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: NbSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const NbSkeleton(width: 180, height: 28),
          const SizedBox(height: NbSpacing.sm),
          const NbSkeleton(width: 240),
          const SizedBox(height: NbSpacing.lg),
          _InboxCard(
            children: [
              for (var i = 0; i < _rows; i++)
                const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: NbSpacing.lg,
                    vertical: NbSpacing.md,
                  ),
                  child: Row(
                    children: [
                      NbSkeleton(width: 20, height: 20),
                      SizedBox(width: NbSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            NbSkeleton(width: 200),
                            SizedBox(height: NbSpacing.xs),
                            NbSkeleton(width: 80, height: 14),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
