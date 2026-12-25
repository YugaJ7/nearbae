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
import 'package:nearbae/features/orders/domain/order_history_entry.dart';
import 'package:nearbae/features/orders/presentation/cubit/order_history_cubit.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Displays the user's past pooled orders and total delivery fees saved.
class OrderHistoryPage extends StatelessWidget {
  /// Creates an [OrderHistoryPage].
  const new({super.key, this.cubit});

  /// Optional pre-built cubit (primarily for widget and golden tests).
  final OrderHistoryCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final provided = cubit;
    if (provided != null) {
      return BlocProvider<OrderHistoryCubit>.value(
        value: provided,
        child: const _OrderHistoryView(),
      );
    }
    return const _OrderHistoryView();
  }
}

class _OrderHistoryView extends StatelessWidget {
  const new();

  void _goBack(BuildContext context) {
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

    return BlocConsumer<OrderHistoryCubit, OrderHistoryState>(
      listener: (context, state) {
        if (state case OrderHistoryLoaded(:final loadMoreFailure)
            when loadMoreFailure != null) {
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
                    l10n.orders_title,
                    style: t.titleLarge.copyWith(color: c.textPrimary),
                  ),
                ),
              ),
            ],
          ),
          body: switch (state) {
            OrderHistoryInitial() ||
            OrderHistoryLoading() => const _OrderHistorySkeleton(),
            OrderHistoryEmpty() => StateScreen(
              icon: NbIcons.history,
              title: l10n.orders_title,
              body: l10n.orders_empty,
              primaryLabel: l10n.common_back,
              onPrimary: () => _goBack(context),
            ),
            OrderHistoryOffline() => StateScreen(
              icon: NbIcons.wifiOff,
              title: l10n.error_network,
              primaryLabel: l10n.common_retry,
              onPrimary: () =>
                  unawaited(context.read<OrderHistoryCubit>().load()),
            ),
            OrderHistoryError(:final failure) => StateScreen(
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
              onPrimary: () =>
                  unawaited(context.read<OrderHistoryCubit>().load()),
            ),
            OrderHistoryLoaded() => _OrderHistoryLoadedBody(state: state),
          },
        );
      },
    );
  }
}

class _OrderHistorySkeleton extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: NbSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const NbSkeleton(width: 180, height: 28),
          const SizedBox(height: NbSpacing.sm),
          const NbSkeleton(width: 120, height: 16),
          const SizedBox(height: NbSpacing.lg),
          DecoratedBox(
            decoration: BoxDecoration(
              color: c.bgSurface,
              borderRadius: NbRadius.all(NbRadius.md),
              border: Border.all(color: c.borderDefault),
            ),
            child: Padding(
              padding: const EdgeInsets.all(NbSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < 4; i++) ...[
                    if (i > 0) ...[
                      const SizedBox(height: NbSpacing.md),
                      const NbDivider(),
                      const SizedBox(height: NbSpacing.md),
                    ],
                    const Row(
                      children: [
                        NbSkeleton(width: 24, height: 24),
                        SizedBox(width: NbSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              NbSkeleton(width: 180, height: 16),
                              SizedBox(height: NbSpacing.xs),
                              NbSkeleton(width: 130, height: 14),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderHistoryLoadedBody extends StatelessWidget {
  const new({required this.state});

  final OrderHistoryLoaded state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.nbColors;
    final t = context.nbText;
    final cubit = context.read<OrderHistoryCubit>();

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (state.nextBefore != null &&
            !state.isLoadingMore &&
            state.loadMoreFailure == null &&
            notification.metrics.pixels >=
                notification.metrics.maxScrollExtent - 160) {
          unawaited(cubit.loadMore());
        }
        return false;
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: NbSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.orders_title,
              style: t.displayScreen.copyWith(color: c.textPrimary),
            ),
            const SizedBox(height: NbSpacing.xs),
            Text(
              l10n.orders_saved(state.totals.feesSavedInr),
              style: t.bodyDefault.copyWith(color: c.textMuted),
            ),
            const SizedBox(height: NbSpacing.lg),
            DecoratedBox(
              decoration: BoxDecoration(
                color: c.bgSurface,
                borderRadius: NbRadius.all(NbRadius.md),
                border: Border.all(color: c.borderDefault),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: NbSpacing.lg,
                  vertical: NbSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < state.items.length; i++) ...[
                      if (i > 0)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: NbSpacing.md),
                          child: NbDivider(),
                        ),
                      NbEntrance(
                        key: ValueKey(state.items[i].id),
                        id: state.items[i].id,
                        index: i,
                        child: _OrderRow(entry: state.items[i]),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (state.isLoadingMore) ...[
              const SizedBox(height: NbSpacing.lg),
              const Center(child: CircularProgressIndicator()),
            ] else if (state.loadMoreFailure != null) ...[
              const SizedBox(height: NbSpacing.lg),
              NbButton(
                label: l10n.common_retry,
                variant: NbButtonVariant.secondary,
                onPressed: () => unawaited(cubit.loadMore()),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _OrderRow extends StatelessWidget {
  const new({required this.entry});

  final OrderHistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.nbColors;
    final t = context.nbText;
    final platform = formatPlatformName(l10n, entry.platform);
    final coMembers = entry.coMembers.join(', ');
    final title = coMembers.isEmpty
        ? platform
        : '$platform · ${l10n.orders_with(coMembers)}';
    final roleLabel = entry.role == OrderRole.host
        ? l10n.orders_role_host
        : l10n.orders_role_joiner;
    final dateLabel = MaterialLocalizations.of(context)
        .formatShortDate(entry.closedAt.toLocal());

    final subtitleParts = <String>[
      dateLabel,
      roleLabel,
      l10n.orders_group_size(entry.groupSize),
      l10n.orders_share(entry.shareInr),
      l10n.orders_saved(entry.feeSavedInr),
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: NbSpacing.xxs),
          child: NbIcon(
            NbIcons.fileText,
            size: NbSizes.iconSm,
            color: c.iconPrimary,
          ),
        ),
        const SizedBox(width: NbSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: t.bodyStrong.copyWith(color: c.textPrimary)),
              const SizedBox(height: NbSpacing.xxs),
              Text(
                subtitleParts.join(' · '),
                style: t.captionDefault.copyWith(color: c.textMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
