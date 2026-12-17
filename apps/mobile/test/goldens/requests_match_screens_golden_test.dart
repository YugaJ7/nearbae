import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/core/realtime/realtime_events.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/match/domain/match_group.dart';
import 'package:nearbae/features/match/domain/match_repository.dart';
import 'package:nearbae/features/match/presentation/cubit/match_cubit.dart';
import 'package:nearbae/features/match/presentation/pages/match_page.dart';
import 'package:nearbae/features/requests/domain/join_request.dart';
import 'package:nearbae/features/requests/domain/requests_repository.dart';
import 'package:nearbae/features/requests/presentation/cubit/incoming_request_cubit.dart';
import 'package:nearbae/features/requests/presentation/pages/incoming_request_page.dart';
import 'package:nearbae/features/requests/presentation/widgets/request_sent_sheet.dart';

import '../helpers/golden_app.dart';

class _GoldenRequestsRepo extends Mock implements RequestsRepository;

class _GoldenMatchRepo extends Mock implements MatchRepository;

class _GoldenRealtimeClient extends Mock implements RealtimeClient;

void _noop() {}

final _now = DateTime.utc(2026, 12, 16, 18);

JoinRequest _sampleRequest() => JoinRequest(
  id: 'req-1',
  from: const RequestUser(
    id: 'u1',
    name: 'Aman',
    ratingUp: 4,
    ratingDown: 0,
    verifiedCircleName: 'Hostel C',
  ),
  to: const RequestUser(
    id: 'u2',
    name: 'Riya M.',
    ratingUp: 12,
    ratingDown: 0,
    verifiedCircleName: 'Hostel C',
  ),
  fromMode: IntentMode.needItem,
  toMode: IntentMode.ordering,
  platform: DeliveryPlatform.blinkit,
  amountInr: 58,
  distanceM: 28,
  cartBeforeInr: 160,
  cartAfterInr: 218,
  overFreeDeliveryInr: 19,
  status: RequestStatus.pending,
  expiresAt: _now.add(const Duration(seconds: 47)),
  createdAt: _now,
);

const _sampleGroup = MatchGroup(
  id: 'grp-1',
  platform: DeliveryPlatform.blinkit,
  members: [
    MatchMember(
      userId: 'u1',
      firstName: 'Aman',
      ratingUp: 4,
      ratingDown: 0,
      shareInr: 58,
      isActive: true,
    ),
    MatchMember(
      userId: 'u2',
      firstName: 'Riya',
      ratingUp: 12,
      ratingDown: 0,
      shareInr: 160,
      isActive: true,
      verifiedCircleName: 'Hostel C',
    ),
  ],
);

void main() {
  group('Request and Match screen goldens', () {
    mobileScreenGoldenTest(
      'Request sent sheet',
      fileName: 'request_sent_sheet',
      scenarios: {
        'default': () => Align(
          alignment: Alignment.bottomCenter,
          child: RequestSentSheet(
            request: _sampleRequest(),
            remaining: const Duration(seconds: 47),
            onCancel: _noop,
            onDismiss: _noop,
          ),
        ),
      },
    );

    mobileScreenGoldenTest(
      'Incoming request page',
      fileName: 'incoming_request_page',
      scenarios: {
        'default': () {
          final repo = _GoldenRequestsRepo();
          final realtime = _GoldenRealtimeClient();
          when(() => realtime.requestUpdated)
              .thenAnswer((_) => const Stream<RequestUpdatedEvent>.empty());
          when(() => repo.getRequest('req-1'))
              .thenAnswer((_) async => Ok(_sampleRequest()));
          final cubit = IncomingRequestCubit.forTesting(
            repo,
            realtime,
            now: () => _now,
            periodicTimer: (_, _) => _FakeTimer(),
          );
          unawaited(cubit.load('req-1'));
          return IncomingRequestPage(requestId: 'req-1', cubit: cubit);
        },
      },
    );

    mobileScreenGoldenTest(
      'Match page',
      fileName: 'match_page',
      scenarios: {
        'default': () {
          final repo = _GoldenMatchRepo();
          when(() => repo.getGroup('grp-1'))
              .thenAnswer((_) async => const Ok(_sampleGroup));
          final cubit = MatchCubit(repo);
          unawaited(cubit.load('grp-1'));
          return MatchPage(groupId: 'grp-1', cubit: cubit, currentUserId: 'u1');
        },
      },
    );
  });
}

class _FakeTimer implements Timer {
  @override
  void cancel() {}

  @override
  bool get isActive => true;

  @override
  int get tick => 0;
}
