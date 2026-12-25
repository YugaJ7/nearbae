import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/config/app_contact.dart';
import 'package:nearbae/core/errors/failure_message.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/intent/presentation/cubit/live_intent_cubit.dart';
import 'package:nearbae/features/intent/presentation/widgets/live_intent_strip_view.dart';
import 'package:nearbae/features/nearby/domain/nearby_person.dart';
import 'package:nearbae/features/nearby/presentation/bloc/nearby_bloc.dart';
import 'package:nearbae/features/nearby/presentation/nearby_formatters.dart';
import 'package:nearbae/features/nearby/presentation/widgets/nearby_results_view.dart';
import 'package:nearbae/features/nearby/presentation/widgets/nearby_state_views.dart';
import 'package:nearbae/features/requests/presentation/cubit/outgoing_requests_cubit.dart';
import 'package:nearbae/features/requests/presentation/request_failure_message.dart';
import 'package:nearbae/features/requests/presentation/widgets/request_sent_sheet.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Nearby radar and neighbour list page.
///
/// Expects [NearbyBloc] and [LiveIntentCubit] to be provided by the caller via
/// [BlocProvider].
class NearbyPage extends StatelessWidget {
  /// Creates a [NearbyPage].
  const new({
    required this.onPersonTap,
    required this.onCreateIntent,
    required this.onEditIntent,
    required this.onPostAgain,
    required this.onWaitInBackground,
    this.onOpenGroup,
    this.outgoingRequestsCubit,
    this.hasOutgoingRequests = false,
    this.supportEmail = AppContact.supportEmail,
    super.key,
  });

  /// Called when the user taps a neighbour on the radar or in the list.
  final ValueChanged<NearbyPerson> onPersonTap;

  /// Called when the user needs to post a new intent.
  final VoidCallback onCreateIntent;

  /// Called when the user taps Edit on the live intent strip.
  final ValueChanged<LiveIntent> onEditIntent;

  /// Called when the user taps "Post again" after an intent expires.
  final ValueChanged<LiveIntent> onPostAgain;

  /// Called when the user taps "Wait in background" while searching.
  final VoidCallback onWaitInBackground;

  /// Opens the user's current group when Nearby is blocked by it.
  final VoidCallback? onOpenGroup;

  /// Optional [OutgoingRequestsCubit] (when not provided by an ancestor).
  final OutgoingRequestsCubit? outgoingRequestsCubit;

  /// True when an ancestor provides [OutgoingRequestsCubit] (the router does).
  final bool hasOutgoingRequests;

  /// Support contact email used when formatting account-level failures.
  final String supportEmail;

  @override
  Widget build(BuildContext context) {
    final provided = outgoingRequestsCubit;
    if (provided != null) {
      return BlocProvider<OutgoingRequestsCubit>.value(
        value: provided,
        child: _NearbyOutgoingScope(
          supportEmail: supportEmail,
          child: _buildScaffold(context, hasOutgoing: true),
        ),
      );
    }
    if (hasOutgoingRequests) {
      return _NearbyOutgoingScope(
        supportEmail: supportEmail,
        child: _buildScaffold(context, hasOutgoing: true),
      );
    }
    return _buildScaffold(context, hasOutgoing: false);
  }

  Widget _buildScaffold(BuildContext context, {required bool hasOutgoing}) {
    final c = context.nbColors;
    final t = context.nbText;
    final l10n = context.l10n;

    return BlocConsumer<LiveIntentCubit, LiveIntentState>(
      listenWhen: (previous, current) {
        if (current is! LiveIntentActive) return false;
        final nextFailure = current.actionFailure;
        if (nextFailure == null) return false;
        final prevFailure = previous is LiveIntentActive
            ? previous.actionFailure
            : null;
        return nextFailure != prevFailure;
      },
      listener: (context, state) {
        if (state is LiveIntentActive && state.actionFailure != null) {
          NbSnackBar.show(
            context,
            failureMessage(
              l10n,
              state.actionFailure!,
              supportEmail: supportEmail,
            ),
          );
        }
      },
      builder: (context, liveState) {
        return BlocBuilder<NearbyBloc, NearbyState>(
          builder: (context, nearbyState) {
            final radiusForBadge = switch (nearbyState) {
              NearbyLoaded(:final radiusM) => radiusM,
              NearbyScanning(:final radiusM) => radiusM,
              NearbyLoading(:final radiusM) => radiusM,
              _ => null,
            };

            final showRequestEnded =
                hasOutgoing &&
                context.select<OutgoingRequestsCubit, bool>(
                  (cubit) => cubit.state.showRequestEnded,
                );

            final isScrollable =
                liveState is! LiveIntentEnded &&
                (nearbyState is NearbyLoaded || showRequestEnded);

            return ScreenScaffold(
              isScrollable: isScrollable,
              header: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l10n.nearby_page_title,
                        style: t.displayScreen.copyWith(color: c.textPrimary),
                      ),
                    ),
                  ),
                  if (radiusForBadge != null &&
                      liveState is! LiveIntentEnded) ...[
                    const SizedBox(width: NbSpacing.sm),
                    _RangePill(label: formatRangeWithin(l10n, radiusForBadge)),
                  ],
                ],
              ),
              body: _buildBody(
                context,
                liveState,
                nearbyState,
                hasOutgoing: hasOutgoing,
                showRequestEnded: showRequestEnded,
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    LiveIntentState liveState,
    NearbyState nearbyState, {
    required bool hasOutgoing,
    required bool showRequestEnded,
  }) {
    if (liveState is LiveIntentEnded) {
      final previous = liveState.intent;
      return NearbyIntentEndedView(
        reason: liveState.reason,
        onPostAgain: previous != null ? () => onPostAgain(previous) : null,
        onCreateIntent: onCreateIntent,
      );
    }

    if (showRequestEnded) {
      final radiusM = switch (nearbyState) {
        NearbyLoaded(:final radiusM) => radiusM,
        NearbyScanning(:final radiusM) => radiusM,
        NearbyLoading(:final radiusM) => radiusM,
        _ => RadiusM.m50,
      };
      return NearbyRequestEndedView(
        radiusM: radiusM,
        onBack: () =>
            context.read<OutgoingRequestsCubit>().acknowledgeRequestEnded(),
      );
    }

    final hasStrip = liveState is LiveIntentActive;
    void refresh() =>
        context.read<NearbyBloc>().add(const NearbyEvent.refreshed());

    return switch (nearbyState) {
      NearbyInitial() || NearbyLoading() => const NearbyLoadingView(),
      NearbyScanning(:final radiusM) => _withStrip(
        hasStrip: hasStrip,
        child: NearbyScanningView(
          radiusM: radiusM,
          onWaitInBackground: onWaitInBackground,
        ),
      ),
      NearbyNobodyNearby() => _withStrip(
        hasStrip: hasStrip,
        child: NearbyNobodyNearbyView(
          onWaitInBackground: onWaitInBackground,
          onRetry: refresh,
        ),
      ),
      NearbyLoaded(:final people, :final radiusM) => _withStrip(
        hasStrip: hasStrip,
        expand: false,
        child: NearbyResultsView(
          people: people,
          radiusM: radiusM,
          onPersonTap: onPersonTap,
          onAskPerson: hasOutgoing
              ? (person) => unawaited(
                  context.read<OutgoingRequestsCubit>().ask(person.intentId),
                )
              : null,
        ),
      ),
      NearbyIntentRequired() => NearbyIntentRequiredView(
        onCreateIntent: onCreateIntent,
      ),
      NearbyOffline() => _withStrip(
        hasStrip: hasStrip,
        child: NearbyOfflineView(onRetry: refresh),
      ),
      NearbyServerWaking() => _withStrip(
        hasStrip: hasStrip,
        child: NearbyServerWakingView(onRetry: refresh),
      ),
      NearbyBlocked(:final reason) => NearbyBlockedView(
        reason: reason,
        onOpenGroup: onOpenGroup,
      ),
      NearbyFailure(:final failure) => _withStrip(
        hasStrip: hasStrip,
        child: NearbyFailureView(
          failure: failure,
          supportEmail: supportEmail,
          onRetry: refresh,
        ),
      ),
    };
  }

  Widget _withStrip({
    required bool hasStrip,
    required Widget child,
    bool expand = true,
  }) {
    if (!hasStrip) return child;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      children: [
        LiveIntentStripView(
          onEdit: onEditIntent,
          supportEmail: supportEmail,
          showActionFailureSnackbar: false,
        ),
        const SizedBox(height: NbSpacing.lg),
        if (expand) Expanded(child: child) else child,
      ],
    );
  }
}

class _NearbyOutgoingScope extends StatefulWidget {
  const new({required this.supportEmail, required this.child});

  final String supportEmail;
  final Widget child;

  @override
  State<_NearbyOutgoingScope> createState() => _NearbyOutgoingScopeState();
}

class _NearbyOutgoingScopeState extends State<_NearbyOutgoingScope> {
  bool _sheetOpen = false;

  Future<void> _openRequestSentSheet(
    BuildContext context,
    OutgoingRequestsCubit cubit,
  ) async {
    _sheetOpen = true;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => BlocProvider<OutgoingRequestsCubit>.value(
        value: cubit,
        child: BlocConsumer<OutgoingRequestsCubit, OutgoingRequestsState>(
          listenWhen: (previous, current) =>
              previous.activeSheetEntry != current.activeSheetEntry &&
              current.activeSheetEntry == null,
          listener: (sheetContext, _) {
            Navigator.of(sheetContext).pop();
          },
          builder: (sheetContext, state) {
            final entry = state.activeSheetEntry;
            if (entry == null) {
              return const SizedBox.shrink();
            }
            return RequestSentSheet(
              request: entry.request,
              remaining: entry.remaining,
              isCancelling: state.cancellingIds.contains(entry.request.id),
              onCancel: () => unawaited(cubit.cancel(entry.request.id)),
              onDismiss: () => Navigator.of(sheetContext).pop(),
            );
          },
        ),
      ),
    );
    _sheetOpen = false;
    if (mounted && cubit.state.activeSheetRequestId != null) {
      cubit.dismissSheet();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocListener<OutgoingRequestsCubit, OutgoingRequestsState>(
      listenWhen: (previous, current) =>
          current.matchedGroupId != previous.matchedGroupId ||
          current.notice != previous.notice ||
          current.activeSheetRequestId != previous.activeSheetRequestId,
      listener: (context, state) {
        final matchedId = state.matchedGroupId;
        if (matchedId != null) {
          context.go('/match/${Uri.encodeComponent(matchedId)}');
          return;
        }
        if (state.activeSheetRequestId != null && !_sheetOpen) {
          unawaited(
            _openRequestSentSheet(
              context,
              context.read<OutgoingRequestsCubit>(),
            ),
          );
        }
        final notice = state.notice;
        if (notice == null) return;
        if (notice is OutgoingDeclinedNotice ||
            notice is OutgoingExpiredNotice) {
          unawaited(HapticFeedback.warningNotification());
        }
        final message = switch (notice) {
          OutgoingSlotsFullNotice() => l10n.requests_slots_full,
          OutgoingJoinedGroupNotice() => l10n.requests_joined_group_toast,
          OutgoingDeclinedNotice(:final name) => l10n.requests_declined_toast(
            name,
          ),
          OutgoingExpiredNotice(:final name) => l10n.requests_expired_toast(
            name,
          ),
          OutgoingFailureNotice(:final failure) => requestFailureMessage(
            l10n,
            failure,
            supportEmail: widget.supportEmail,
          ),
        };
        NbSnackBar.show(context, message);
        context.read<OutgoingRequestsCubit>().clearNotice();
      },
      child: widget.child,
    );
  }
}

class _RangePill extends StatelessWidget {
  const new({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: NbSizes.chipHeight),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.bgSelected,
          borderRadius: NbRadius.all(NbRadius.md),
          border: Border.all(color: c.borderStrong),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: NbSpacing.lg,
            vertical: NbSpacing.sm,
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              label,
              style: t.labelDefault.copyWith(color: c.textPrimary),
            ),
          ),
        ),
      ),
    );
  }
}
