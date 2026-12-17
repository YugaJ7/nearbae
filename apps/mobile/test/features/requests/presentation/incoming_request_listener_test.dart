import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/core/realtime/realtime_events.dart';
import 'package:nearbae/features/requests/presentation/widgets/incoming_request_listener.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;
import 'package:nearbae_design_system/nearbae_design_system.dart';

class _MockRealtimeClient extends Mock implements RealtimeClient;

void main() {
  testWidgets('pushes /requests/incoming/{id} when requestIncoming arrives', (
    tester,
  ) async {
    final realtime = _MockRealtimeClient();
    final incomingController =
        StreamController<RequestIncomingEvent>.broadcast();
    when(() => realtime.requestIncoming)
        .thenAnswer((_) => incomingController.stream);

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => IncomingRequestListener(
            realtimeClient: realtime,
            child: const Scaffold(body: Text('home')),
          ),
        ),
        GoRoute(
          path: '/requests/incoming/:requestId',
          builder: (context, state) => Scaffold(
            body: Text('incoming:${state.pathParameters['requestId']}'),
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(
        theme: NbTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('home'), findsOneWidget);

    final now = DateTime.utc(2026, 12, 16, 18);
    incomingController.add(
      RequestIncomingEvent(
        eventId: 'evt-1',
        v: api.RtEnvelopeV.field1,
        sentAt: now,
        data: api.RtRequestIncoming(
          requestId: const api.ObjectId('req-99'),
          expiresAt: now.add(const Duration(seconds: 60)),
          from: const api.PublicUser(
            id: api.ObjectId('u1'),
            name: 'Aman',
            avatar: api.Avatar(type: api.AvatarType.initial, value: 'teal'),
            ratingUp: 4,
            ratingDown: 0,
            verifiedCircleName: null,
          ),
          distanceM: 30,
          fromMode: api.IntentMode.needItem,
          toMode: api.IntentMode.ordering,
          platform: api.Platform.blinkit,
          amountInr: 58,
          cartBeforeInr: 160,
          cartAfterInr: 218,
          overFreeDeliveryInr: 19,
          groupId: null,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('incoming:req-99'), findsOneWidget);
    await incomingController.close();
  });
}
