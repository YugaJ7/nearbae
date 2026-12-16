import 'package:flutter_bloc/flutter_bloc.dart';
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

  /// Support contact email used when formatting account-level failures.
  final String supportEmail;

  @override
  Widget build(BuildContext context) {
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

            final isLoaded =
                liveState is! LiveIntentEnded && nearbyState is NearbyLoaded;

            return ScreenScaffold(
              isScrollable: isLoaded,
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
              body: _buildBody(context, liveState, nearbyState),
            );
          },
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    LiveIntentState liveState,
    NearbyState nearbyState,
  ) {
    if (liveState is LiveIntentEnded) {
      final previous = liveState.intent;
      return NearbyIntentEndedView(
        reason: liveState.reason,
        onPostAgain: previous != null ? () => onPostAgain(previous) : null,
        onCreateIntent: onCreateIntent,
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
      NearbyBlocked(:final reason) => NearbyBlockedView(reason: reason),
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

class _RangePill extends StatelessWidget {
  const new({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgSelected,
        borderRadius: NbRadius.all(NbRadius.md),
        border: Border.all(color: c.borderDefault),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: NbSpacing.md,
          vertical: NbSpacing.sm,
        ),
        child: Text(
          label,
          style: t.labelDefault.copyWith(color: c.textPrimary),
        ),
      ),
    );
  }
}
