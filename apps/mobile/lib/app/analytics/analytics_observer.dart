import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/observability/analytics.dart';
import 'package:nearbae/core/observability/analytics_events.dart';
import 'package:nearbae/features/account/presentation/cubit/delete_account_cubit.dart';
import 'package:nearbae/features/auth/presentation/cubit/email_link_state.dart';
import 'package:nearbae/features/group/domain/group.dart';
import 'package:nearbae/features/group/presentation/bloc/group_bloc.dart';
import 'package:nearbae/features/intent/presentation/cubit/intent_sheet_cubit.dart';
import 'package:nearbae/features/intent/presentation/cubit/live_intent_cubit.dart';
import 'package:nearbae/features/match/presentation/cubit/match_cubit.dart';
import 'package:nearbae/features/nearby/presentation/bloc/nearby_bloc.dart';
import 'package:nearbae/features/ratings/presentation/cubit/rating_cubit.dart';
import 'package:nearbae/features/requests/presentation/cubit/incoming_request_cubit.dart';
import 'package:nearbae/features/requests/presentation/cubit/outgoing_requests_cubit.dart';
import 'package:nearbae/features/safety/presentation/cubit/report_cubit.dart';
import 'package:nearbae/features/session/presentation/bloc/session_state.dart';

/// An event name with its parameters.
typedef AnalyticsEvent = ({String name, Map<String, Object> params});

/// Logs the SPEC §19 events by watching state changes, so that no screen or
/// Bloc needs tracking code (ADR 0037).
///
/// Parameters are fixed choices and small counts only: never names, ids,
/// free text, places or distances to a person.
class AnalyticsObserver extends BlocObserver {
  const new(this._analytics);

  final AnalyticsService _analytics;

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    for (final event in analyticsEventsFor(
      change.currentState,
      change.nextState,
    )) {
      unawaited(_analytics.logEvent(event.name, event.params));
    }
  }
}

AnalyticsEvent _event(String name, [Map<String, Object> params = const {}]) =>
    (name: name, params: params);

/// The events that a change from [previous] to [next] stands for.
@visibleForTesting
List<AnalyticsEvent> analyticsEventsFor(Object? previous, Object? next) =>
    switch ((previous, next)) {
      // The Google method is logged by the router: its cubit goes back to idle
      // after a cancelled sign-in too.
      (_, EmailLinkSucceeded()) => [
        _event(AnalyticsEvents.signIn, {'method': 'email_link'}),
      ],
      (
        SessionReady(:final onboarding),
        SessionReady(onboarding: final nextOnboarding),
      )
          when onboarding.needsProfile && !nextOnboarding.needsProfile =>
        [_event(AnalyticsEvents.onboardingCompleted)],
      (final IntentSheetState before, final IntentSheetState after) =>
        _intentSheetEvents(before, after),
      (
        LiveIntentActive(isActing: true, :final intent),
        LiveIntentActive(intent: final renewed),
      )
          when intent.id == renewed.id &&
              renewed.expiresAt.isAfter(intent.expiresAt) =>
        [_event(AnalyticsEvents.intentRenewed)],
      // Not when the empty screen returns after a lost connection.
      (
        NearbyLoading() || NearbyScanning() || NearbyLoaded(),
        NearbyNobodyNearby(),
      ) =>
        [_event(AnalyticsEvents.nearbyEmptyShown)],
      (final OutgoingRequestsState before, final OutgoingRequestsState after) =>
        _outgoingEvents(before, after),
      // Only from a request on screen: opening an old notification goes from
      // loading straight to its outcome, which was counted at the time.
      (final IncomingRequestLoaded before, final IncomingRequestState after) =>
        _incomingEvents(before, after),
      (MatchLoading(), MatchLoaded()) => [_event(AnalyticsEvents.matchCreated)],
      (final GroupReady before, final GroupReady after) => _groupEvents(
        before,
        after,
      ),
      (
        GroupReady(:final group, :final me),
        GroupEnded(closeReason: GroupCloseReason.completed),
      )
          // Every member sees it; only the host's app counts the order.
          when me?.role == GroupMemberRole.host =>
        [
          _event(AnalyticsEvents.orderCompleted, {
            'group_size': group.members.where((member) => member.active).length,
          }),
        ],
      (RatingLoaded(), RatingSubmitted()) => [
        _event(AnalyticsEvents.ratingSubmitted),
      ],
      (
        ReportState(isReported: false),
        ReportState(isReported: true, wasAlreadyReported: false),
      ) =>
        [_event(AnalyticsEvents.reportSubmitted)],
      (final ThemeMode before, final ThemeMode after) when before != after => [
        _event(AnalyticsEvents.themeChanged, {'mode': after.name}),
      ],
      (_, DeleteAccountDeleted()) => [_event(AnalyticsEvents.accountDeleted)],
      _ => const [],
    };

List<AnalyticsEvent> _intentSheetEvents(
  IntentSheetState before,
  IntentSheetState after,
) => switch (after.status) {
  IntentSheetSubmitted(:final intent)
      when before.status is! IntentSheetSubmitted && !after.isEditing =>
    [
      _event(AnalyticsEvents.intentPosted, {
        'platform': intent.platform.name,
        'radius_m': intent.radiusM.metres,
      }),
    ],
  _ => const [],
};

List<AnalyticsEvent> _outgoingEvents(
  OutgoingRequestsState before,
  OutgoingRequestsState after,
) => [
  if (before.isSending &&
      !after.isSending &&
      after.notice is! OutgoingFailureNotice)
    _event(AnalyticsEvents.requestSent),
  if (after.matchedGroupId != null &&
      before.matchedGroupId != after.matchedGroupId)
    _event(AnalyticsEvents.requestAccepted, _sender),
  if (before.notice != after.notice)
    ...switch (after.notice) {
      OutgoingDeclinedNotice() => [
        _event(AnalyticsEvents.requestDeclined, _sender),
      ],
      OutgoingExpiredNotice() => [
        _event(AnalyticsEvents.requestExpired, _sender),
      ],
      _ => const <AnalyticsEvent>[],
    },
];

/// With this little left, a request ended because its time was up: the
/// countdown ticks once a second and the server's message can be a bit early.
const _countdownEnd = Duration(seconds: 2);

const Map<String, Object> _sender = {'side': 'sender'};
const Map<String, Object> _receiver = {'side': 'receiver'};

List<AnalyticsEvent> _incomingEvents(
  IncomingRequestLoaded before,
  IncomingRequestState after,
) => switch (after) {
  IncomingRequestAccepted(isNew: true) => [
    _event(AnalyticsEvents.requestAccepted, _receiver),
  ],
  IncomingRequestDeclined() => [
    _event(AnalyticsEvents.requestDeclined, _receiver),
  ],
  // The same state also stands for a request that the sender cancelled.
  IncomingRequestExpired() when before.remaining <= _countdownEnd => [
    _event(AnalyticsEvents.requestExpired, _receiver),
  ],
  _ => const [],
};

List<AnalyticsEvent> _groupEvents(GroupReady before, GroupReady after) {
  final paymentBefore = before.me?.payment.status;
  final paymentAfter = after.me?.payment.status;
  final isHost = after.me?.role == GroupMemberRole.host;
  return [
    if (paymentBefore != paymentAfter)
      ...switch (paymentAfter) {
        MemberPaymentStatus.sent => [
          _event(AnalyticsEvents.paymentMarked, {'method': 'upi'}),
        ],
        MemberPaymentStatus.cashProposed => [
          _event(AnalyticsEvents.paymentMarked, {'method': 'cash'}),
        ],
        _ => const <AnalyticsEvent>[],
      },
    // Every member sees the change; only the host's app counts the order.
    if (isHost &&
        before.group.status == GroupStatus.open &&
        after.group.status == GroupStatus.ordered)
      _event(AnalyticsEvents.orderPlaced),
  ];
}
