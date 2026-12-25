import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/app/analytics/analytics_observer.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/observability/analytics.dart';
import 'package:nearbae/core/observability/analytics_events.dart';
import 'package:nearbae/features/account/presentation/cubit/delete_account_cubit.dart';
import 'package:nearbae/features/auth/presentation/cubit/email_link_state.dart';
import 'package:nearbae/features/group/domain/group.dart';
import 'package:nearbae/features/group/presentation/bloc/group_bloc.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/intent/presentation/cubit/intent_sheet_cubit.dart';
import 'package:nearbae/features/intent/presentation/cubit/live_intent_cubit.dart';
import 'package:nearbae/features/match/domain/match_group.dart';
import 'package:nearbae/features/match/presentation/cubit/match_cubit.dart';
import 'package:nearbae/features/nearby/presentation/bloc/nearby_bloc.dart';
import 'package:nearbae/features/ratings/domain/rating_prompt.dart';
import 'package:nearbae/features/ratings/presentation/cubit/rating_cubit.dart';
import 'package:nearbae/features/requests/domain/join_request.dart';
import 'package:nearbae/features/requests/presentation/cubit/incoming_request_cubit.dart';
import 'package:nearbae/features/requests/presentation/cubit/outgoing_requests_cubit.dart';
import 'package:nearbae/features/safety/presentation/cubit/report_cubit.dart';
import 'package:nearbae/features/session/domain/session_user.dart';
import 'package:nearbae/features/session/presentation/bloc/session_state.dart';

const _secretName = 'Zebulon';
const _secretId = 'id-9f8e7d';

final _t0 = DateTime.utc(2026, 12, 25, 10);

LiveIntent _intent({DateTime? expiresAt}) => LiveIntent(
  id: _secretId,
  platform: DeliveryPlatform.blinkit,
  cartValueInr: 120,
  freeDeliveryGapInr: 79,
  radiusM: RadiusM.m100,
  status: IntentStatus.active,
  renewCount: 0,
  expiresAt: expiresAt ?? _t0,
  createdAt: _t0,
);

GroupMember _member({
  GroupMemberRole role = GroupMemberRole.joiner,
  MemberPaymentStatus payment = MemberPaymentStatus.pending,
  bool active = true,
}) => GroupMember(
  userId: _secretId,
  firstName: _secretName,
  ratingUp: 1,
  ratingDown: 0,
  role: role,
  active: active,
  items: const [],
  shareInr: 100,
  cartValueInr: 100,
  gapInr: 0,
  payment: MemberPayment(status: payment),
  itemUnavailable: false,
);

GroupReady _group({GroupStatus status = GroupStatus.open, GroupMember? me}) {
  final mine = me ?? _member();
  return GroupReady(
    group: Group(
      id: _secretId,
      version: 1,
      platform: DeliveryPlatform.blinkit,
      status: status,
      members: [mine, _member(), _member(active: false)],
      cartValueInr: 200,
      remainingGapInr: 0,
    ),
    me: mine,
  );
}

const _user = RequestUser(
  id: _secretId,
  name: _secretName,
  ratingUp: 1,
  ratingDown: 0,
);

IncomingRequestLoaded _incoming(Duration remaining) => IncomingRequestLoaded(
  request: JoinRequest(
    id: _secretId,
    from: _user,
    to: _user,
    platform: DeliveryPlatform.blinkit,
    fromCartValueInr: 140,
    fromGapInr: 59,
    distanceM: 28,
    status: RequestStatus.pending,
    expiresAt: _t0,
    createdAt: _t0,
  ),
  remaining: remaining,
);

SessionReady _session({required bool needsProfile}) => SessionReady(
  user: const SessionUser(
    id: _secretId,
    email: 'zebulon@example.com',
    verified: true,
    displayName: _secretName,
  ),
  onboarding: OnboardingStatus(
    needsLegal: false,
    needsProfile: needsProfile,
    needsCircle: false,
  ),
);

typedef _Case = (
  Object? previous,
  Object? next,
  List<(String, Map<String, Object>)> expected,
);

final _cases = <String, _Case>{
  'email link sign-in': (
    const EmailLinkSubmitting(),
    const EmailLinkSucceeded(),
    [
      (AnalyticsEvents.signIn, {'method': 'email_link'}),
    ],
  ),
  'finished onboarding': (
    _session(needsProfile: true),
    _session(needsProfile: false),
    [(AnalyticsEvents.onboardingCompleted, {})],
  ),
  'posted intent': (
    const IntentSheetState(status: IntentSheetSubmitting()),
    IntentSheetState(status: IntentSheetSubmitted(_intent())),
    [
      (AnalyticsEvents.intentPosted, {'platform': 'blinkit', 'radius_m': 100}),
    ],
  ),
  'edited intent': (
    const IntentSheetState(
      status: IntentSheetSubmitting(),
      editingIntentId: _secretId,
    ),
    IntentSheetState(
      status: IntentSheetSubmitted(_intent()),
      editingIntentId: _secretId,
    ),
    [],
  ),
  'renewed intent': (
    LiveIntentActive(
      intent: _intent(),
      timeLeft: Duration.zero,
      isActing: true,
    ),
    LiveIntentActive(
      intent: _intent(expiresAt: _t0.add(const Duration(minutes: 30))),
      timeLeft: const Duration(minutes: 30),
    ),
    [(AnalyticsEvents.intentRenewed, {})],
  ),
  'nobody nearby': (
    const NearbyScanning(radiusM: RadiusM.m50),
    const NearbyNobodyNearby(),
    [(AnalyticsEvents.nearbyEmptyShown, {})],
  ),
  'nobody nearby again after a lost connection': (
    const NearbyOffline(),
    const NearbyNobodyNearby(),
    [],
  ),
  'sent request': (
    const OutgoingRequestsState(isSending: true),
    const OutgoingRequestsState(),
    [(AnalyticsEvents.requestSent, {})],
  ),
  'request that failed to send': (
    const OutgoingRequestsState(isSending: true),
    const OutgoingRequestsState(
      notice: OutgoingFailureNotice(NetworkFailure()),
    ),
    [],
  ),
  'request accepted, sender side': (
    const OutgoingRequestsState(),
    const OutgoingRequestsState(matchedGroupId: _secretId),
    [
      (AnalyticsEvents.requestAccepted, {'side': 'sender'}),
    ],
  ),
  'request declined, sender side': (
    const OutgoingRequestsState(),
    const OutgoingRequestsState(
      notice: OutgoingDeclinedNotice(name: _secretName),
    ),
    [
      (AnalyticsEvents.requestDeclined, {'side': 'sender'}),
    ],
  ),
  'request expired, sender side': (
    const OutgoingRequestsState(),
    const OutgoingRequestsState(
      notice: OutgoingExpiredNotice(name: _secretName),
    ),
    [
      (AnalyticsEvents.requestExpired, {'side': 'sender'}),
    ],
  ),
  'request accepted, receiver side': (
    _incoming(const Duration(seconds: 40)),
    const IncomingRequestAccepted(groupId: _secretId),
    [
      (AnalyticsEvents.requestAccepted, {'side': 'receiver'}),
    ],
  ),
  'request accepted earlier': (
    const IncomingRequestLoading(),
    const IncomingRequestAccepted(groupId: _secretId, isNew: false),
    [],
  ),
  'request declined, receiver side': (
    _incoming(const Duration(seconds: 40)),
    const IncomingRequestDeclined(),
    [
      (AnalyticsEvents.requestDeclined, {'side': 'receiver'}),
    ],
  ),
  'request cancelled by the sender': (
    _incoming(const Duration(seconds: 40)),
    const IncomingRequestExpired(),
    [],
  ),
  'request expired, receiver side': (
    _incoming(const Duration(seconds: 1)),
    const IncomingRequestExpired(),
    [
      (AnalyticsEvents.requestExpired, {'side': 'receiver'}),
    ],
  ),
  'old notification about an expired request': (
    const IncomingRequestLoading(),
    const IncomingRequestExpired(),
    [],
  ),
  'second request accepted, sender side': (
    const OutgoingRequestsState(matchedGroupId: 'earlier'),
    const OutgoingRequestsState(matchedGroupId: _secretId),
    [
      (AnalyticsEvents.requestAccepted, {'side': 'sender'}),
    ],
  ),
  'match': (
    const MatchLoading(),
    const MatchLoaded(
      MatchGroup(
        id: _secretId,
        platform: DeliveryPlatform.blinkit,
        members: [],
      ),
    ),
    [(AnalyticsEvents.matchCreated, {})],
  ),
  'paid by UPI': (
    _group(),
    _group(me: _member(payment: MemberPaymentStatus.sent)),
    [
      (AnalyticsEvents.paymentMarked, {'method': 'upi'}),
    ],
  ),
  'pays in cash': (
    _group(),
    _group(me: _member(payment: MemberPaymentStatus.cashProposed)),
    [
      (AnalyticsEvents.paymentMarked, {'method': 'cash'}),
    ],
  ),
  'order placed, host': (
    _group(me: _member(role: GroupMemberRole.host)),
    _group(
      status: GroupStatus.ordered,
      me: _member(role: GroupMemberRole.host),
    ),
    [(AnalyticsEvents.orderPlaced, {})],
  ),
  'order placed, joiner': (_group(), _group(status: GroupStatus.ordered), []),
  'order completed, joiner': (
    _group(status: GroupStatus.ordered),
    const GroupEnded(closeReason: GroupCloseReason.completed),
    [],
  ),
  'order completed, host': (
    _group(
      status: GroupStatus.ordered,
      me: _member(role: GroupMemberRole.host),
    ),
    const GroupEnded(closeReason: GroupCloseReason.completed),
    [
      (AnalyticsEvents.orderCompleted, {'group_size': 2}),
    ],
  ),
  'group closed by the host leaving': (
    _group(),
    const GroupEnded(closeReason: GroupCloseReason.hostLeft),
    [],
  ),
  'rating': (
    RatingLoaded(
      prompt: RatingPrompt(
        id: _secretId,
        orderRef: _secretId,
        platform: DeliveryPlatform.blinkit,
        closedAt: _t0,
        expiresAt: _t0,
        targets: const [],
      ),
      votes: const {},
      tags: const {},
    ),
    const RatingSubmitted(),
    [(AnalyticsEvents.ratingSubmitted, {})],
  ),
  'report': (
    const ReportState(details: _secretName),
    const ReportState(details: _secretName, isReported: true),
    [(AnalyticsEvents.reportSubmitted, {})],
  ),
  'report that was already open': (
    const ReportState(),
    const ReportState(isReported: true, wasAlreadyReported: true),
    [],
  ),
  'theme': (
    ThemeMode.system,
    ThemeMode.dark,
    [
      (AnalyticsEvents.themeChanged, {'mode': 'dark'}),
    ],
  ),
  'deleted account': (
    const DeleteAccountDeleting(),
    const DeleteAccountDeleted(),
    [(AnalyticsEvents.accountDeleted, {})],
  ),
};

class _Recorder implements AnalyticsService {
  final events = <(String, Map<String, Object>?)>[];

  @override
  Future<void> logEvent(String name, [Map<String, Object>? params]) async =>
      events.add((name, params));

  @override
  Future<void> setCollectionEnabled(bool enabled) async {}
}

class _ThemeLike extends Cubit<ThemeMode> {
  new() : super(ThemeMode.system);

  void dark() => emit(ThemeMode.dark);
}

void main() {
  for (final MapEntry(key: name, value: (previous, next, expected))
      in _cases.entries) {
    test('$name → ${expected.map((e) => e.$1).join(', ')}', () {
      final events = analyticsEventsFor(previous, next);

      expect(
        [for (final e in events) e.name],
        [for (final (name, _) in expected) name],
      );
      expect(
        [for (final e in events) e.params],
        [for (final (_, params) in expected) params],
      );
    });
  }

  test('no event carries a name, an id or anything but words and counts', () {
    for (final (previous, next, _) in _cases.values) {
      for (final event in analyticsEventsFor(previous, next)) {
        expect(AnalyticsEvents.all, contains(event.name));
        for (final value in event.params.values) {
          expect(value, anyOf(isA<int>(), matches(r'^[a-zA-Z_]{1,20}$')));
          expect(value, isNot(anyOf(_secretName, _secretId)));
        }
      }
    }
  });

  test('a state change that means nothing logs nothing', () {
    expect(analyticsEventsFor(1, 2), isEmpty);
    expect(analyticsEventsFor(_group(), _group()), isEmpty);
  });

  test('the observer logs the changes of a real cubit', () async {
    final previous = Bloc.observer;
    addTearDown(() => Bloc.observer = previous);
    final analytics = _Recorder();
    Bloc.observer = AnalyticsObserver(analytics);

    final cubit = _ThemeLike()..dark();
    await cubit.close();

    final (name, params) = analytics.events.single;
    expect(name, AnalyticsEvents.themeChanged);
    expect(params, {'mode': 'dark'});
  });
}
