import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/nearby/presentation/nearby_formatters.dart';
import 'package:nearbae/features/requests/domain/join_request.dart';
import 'package:nearbae/features/requests/presentation/cubit/incoming_request_cubit.dart';
import 'package:nearbae/features/requests/presentation/request_failure_message.dart';
import 'package:nearbae/features/safety/presentation/widgets/report_sheet.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Screen displaying an incoming 60-second join request with Accept/Decline.
class IncomingRequestPage extends StatelessWidget {
  /// Creates an [IncomingRequestPage] for [requestId].
  const new({required this.requestId, super.key, this.cubit});

  /// Identifier of the incoming request.
  final String requestId;

  /// Optional pre-built cubit (primarily for widget and golden tests).
  final IncomingRequestCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final provided = cubit;
    if (provided != null) {
      return BlocProvider<IncomingRequestCubit>.value(
        value: provided,
        child: _IncomingRequestView(requestId: requestId),
      );
    }
    // The router provides the cubit (app_router.dart).
    return _IncomingRequestView(requestId: requestId);
  }
}

class _IncomingRequestView extends StatefulWidget {
  const new({required this.requestId});

  final String requestId;

  @override
  State<_IncomingRequestView> createState() => _IncomingRequestViewState();
}

class _IncomingRequestViewState extends State<_IncomingRequestView> {
  /// Nothing lies on top of this page: no report sheet and no newer request. A
  /// request that ends while covered must not close what covers it, so the page
  /// leaves once it is on top again.
  bool _isOnTop = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final wasOnTop = _isOnTop;
    _isOnTop = ModalRoute.isCurrentOf(context) ?? true;
    if (wasOnTop || !_isOnTop) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _leaveIfEnded(context, context.read<IncomingRequestCubit>().state);
      }
    });
  }

  void _goNearby(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.nearby);
    }
  }

  Future<void> _reportSender(BuildContext context, RequestUser sender) async {
    final blocked = await showReportSheet(
      context,
      target: (userId: sender.id, name: sender.name),
    );
    if (blocked && context.mounted) _goNearby(context);
  }

  void _leaveIfEnded(BuildContext context, IncomingRequestState state) {
    if (!_isOnTop) return;
    switch (state) {
      case IncomingRequestDeclined():
        _goNearby(context);
      case IncomingRequestExpired():
        unawaited(HapticFeedback.warningNotification());
        NbSnackBar.show(context, context.l10n.requests_incoming_expired_toast);
        _goNearby(context);
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.nbColors;
    final t = context.nbText;

    return BlocConsumer<IncomingRequestCubit, IncomingRequestState>(
      listener: (context, state) {
        switch (state) {
          case IncomingRequestAccepted(:final groupId, isNew: true):
            context.go('/match/${Uri.encodeComponent(groupId)}');
          case IncomingRequestAccepted(:final groupId):
            context.go('/groups/${Uri.encodeComponent(groupId)}');
          case IncomingRequestDeclined() || IncomingRequestExpired():
            _leaveIfEnded(context, state);
          case IncomingRequestLoaded(:final actionFailure)
              when actionFailure != null:
            NbSnackBar.show(
              context,
              requestFailureMessage(l10n, actionFailure),
            );
          default:
            break;
        }
      },
      builder: (context, state) {
        final isLoaded = state is IncomingRequestLoaded;
        final isLoading =
            state is IncomingRequestInitial || state is IncomingRequestLoading;
        return ScreenScaffold(
          isScrollable: isLoaded || isLoading,
          header: Row(
            children: [
              NbIconButton(
                icon: NbIcons.arrowLeft,
                semanticLabel: l10n.common_back,
                onPressed: () => _goNearby(context),
              ),
              const SizedBox(width: NbSpacing.sm),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.requests_incoming_title,
                    style: t.titleLarge.copyWith(color: c.textPrimary),
                  ),
                ),
              ),
              if (state case IncomingRequestLoaded(:final request)) ...[
                const SizedBox(width: NbSpacing.sm),
                NbIconButton(
                  icon: NbIcons.more,
                  semanticLabel: l10n.report_person_semantic(request.from.name),
                  onPressed: () =>
                      unawaited(_reportSender(context, request.from)),
                ),
              ],
            ],
          ),
          body: switch (state) {
            IncomingRequestInitial() ||
            IncomingRequestLoading() => const _IncomingSkeleton(),
            IncomingRequestLoaded(
              :final request,
              :final remaining,
              :final isActing,
            ) =>
              _IncomingLoadedBody(
                request: request,
                remaining: remaining,
                isActing: isActing,
              ),
            IncomingRequestExpired() => StateScreen(
              icon: NbIcons.clock,
              title: l10n.requests_incoming_expired_toast,
              body: l10n.requests_error_expired,
              primaryLabel: l10n.common_back,
              onPrimary: () => _goNearby(context),
            ),
            IncomingRequestFailure(:final failure) => StateScreen(
              icon: NbIcons.triangleAlert,
              title: l10n.error_unknown,
              body: requestFailureMessage(l10n, failure),
              primaryLabel: l10n.common_retry,
              onPrimary: () =>
                  context.read<IncomingRequestCubit>().load(widget.requestId),
            ),
            // The page is already on its way out.
            IncomingRequestAccepted() ||
            IncomingRequestDeclined() => const SizedBox.shrink(),
          },
        );
      },
    );
  }
}

class _IncomingSkeleton extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.common_loading_label,
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: NbSkeleton(height: NbSizes.skeletonTitleHeight)),
            SizedBox(width: NbSpacing.xl),
            NbSkeleton(height: NbSizes.countdownRing, isCircle: true),
          ],
        ),
        SizedBox(height: NbSpacing.lg),
        NbSkeleton(height: NbSizes.skeletonTitleHeight),
        SizedBox(height: NbSpacing.md),
        FractionallySizedBox(
          widthFactor: NbSizes.skeletonSubtitleWidthFactor,
          child: NbSkeleton(),
        ),
        SizedBox(height: NbSpacing.xl),
        NbSkeleton(height: NbSizes.avatarLg),
      ],
    ),
  );
}

class _IncomingLoadedBody extends StatelessWidget {
  const new({
    required this.request,
    required this.remaining,
    required this.isActing,
  });

  final JoinRequest request;
  final Duration remaining;
  final bool isActing;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.nbColors;
    final t = context.nbText;
    final cubit = context.read<IncomingRequestCubit>();
    final seconds = remaining.inSeconds;
    final sender = request.from;
    final circle = sender.verifiedCircleName;
    final cartText = formatAmountInr(l10n, request.fromCartValueInr);
    final gapText = formatAmountInr(l10n, request.fromGapInr);
    final platformText = formatPlatformName(l10n, request.platform);

    final bodyText = l10n.requests_incoming_cart_body(
      sender.name,
      platformText,
      cartText,
      gapText,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        NbCountdownRing(
          remaining: remaining,
          caption: l10n.requests_sent_seconds_left(seconds),
          semanticLabel: l10n.requests_sent_seconds_left(seconds),
        ),
        const SizedBox(height: NbSpacing.lg),
        Text(bodyText, style: t.displayScreen.copyWith(color: c.textPrimary)),
        const SizedBox(height: NbSpacing.md),
        Row(
          children: [
            if (circle != null) ...[
              NbVerifiedBadge(semanticLabel: circle),
              const SizedBox(width: NbSpacing.sm),
            ],
            Expanded(
              child: Text(
                [
                  ?circle,
                  formatApproxDistance(l10n, request.distanceM),
                ].join(' · '),
                style: t.captionDefault.copyWith(color: c.textMuted),
              ),
            ),
          ],
        ),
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
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    NbAvatar(name: sender.name),
                    const SizedBox(width: NbSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            sender.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.bodyStrong.copyWith(color: c.textPrimary),
                          ),
                          const SizedBox(height: NbSpacing.xxs),
                          Text(
                            platformText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.captionDefault.copyWith(
                              color: c.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: NbSpacing.sm),
                    Text(
                      cartText,
                      style: t.titleLarge.copyWith(color: c.textPrimary),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: NbSpacing.xl),
        NbButton(
          label: l10n.requests_incoming_accept,
          isLoading: isActing,
          onPressed: isActing ? null : () => unawaited(cubit.accept()),
        ),
        const SizedBox(height: NbSpacing.md),
        NbButton(
          label: l10n.requests_incoming_decline,
          variant: NbButtonVariant.secondary,
          onPressed: isActing ? null : () => unawaited(cubit.decline()),
        ),
      ],
    );
  }
}
