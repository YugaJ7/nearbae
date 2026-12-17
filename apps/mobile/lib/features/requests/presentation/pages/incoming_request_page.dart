import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/nearby/presentation/nearby_formatters.dart';
import 'package:nearbae/features/requests/domain/join_request.dart';
import 'package:nearbae/features/requests/presentation/cubit/incoming_request_cubit.dart';
import 'package:nearbae/features/requests/presentation/request_failure_message.dart';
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

class _IncomingRequestView extends StatelessWidget {
  const new({required this.requestId});

  final String requestId;

  void _goNearby(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.nearby);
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
          case IncomingRequestAccepted(:final groupId):
            context.go('/match/${Uri.encodeComponent(groupId)}');
          case IncomingRequestDeclined():
            _goNearby(context);
          case IncomingRequestExpired():
            NbSnackBar.show(context, l10n.requests_incoming_expired_toast);
            _goNearby(context);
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
        return ScreenScaffold(
          isScrollable: isLoaded,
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
            ],
          ),
          body: switch (state) {
            IncomingRequestInitial() || IncomingRequestLoading() =>
              const Center(child: CircularProgressIndicator()),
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
                  context.read<IncomingRequestCubit>().load(requestId),
            ),
            IncomingRequestAccepted() || IncomingRequestDeclined() =>
              const Center(child: CircularProgressIndicator()),
          },
        );
      },
    );
  }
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
    final amountText = formatAmountInr(l10n, request.amountInr);
    final platformText = formatPlatformName(l10n, request.platform);

    final bodyText = switch (request.toMode) {
      IntentMode.ordering => l10n.requests_incoming_add_body(
        sender.name,
        amountText,
      ),
      IntentMode.needItem => l10n.requests_incoming_together_body(
        sender.name,
        platformText,
      ),
    };

    final cartBefore = request.cartBeforeInr;
    final cartAfter = request.cartAfterInr;
    final overFree = request.overFreeDeliveryInr;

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
                      amountText,
                      style: t.titleLarge.copyWith(color: c.textPrimary),
                    ),
                  ],
                ),
                if (cartBefore != null && cartAfter != null) ...[
                  const SizedBox(height: NbSpacing.md),
                  const NbDivider(),
                  const SizedBox(height: NbSpacing.md),
                  Text(
                    l10n.requests_incoming_cart(
                      formatAmountInr(l10n, cartBefore),
                      formatAmountInr(l10n, cartAfter),
                    ),
                    style: t.bodyStrong.copyWith(color: c.textPrimary),
                  ),
                ],
                if (overFree != null && overFree > 0) ...[
                  const SizedBox(height: NbSpacing.xs),
                  Row(
                    children: [
                      NbIcon(
                        NbIcons.circleCheck,
                        size: NbSizes.iconSm,
                        color: c.textSuccess,
                      ),
                      const SizedBox(width: NbSpacing.xs),
                      Expanded(
                        child: Text(
                          l10n.requests_incoming_over_free_delivery(
                            formatAmountInr(l10n, overFree),
                          ),
                          style: t.captionDefault.copyWith(
                            color: c.textSuccess,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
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
