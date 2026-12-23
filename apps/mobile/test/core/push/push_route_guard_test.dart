import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/core/push/push_route_guard.dart';

void main() {
  group('guardPushRoute', () {
    test('allows exact home and nearby routes', () {
      expect(guardPushRoute('/'), '/');
      expect(guardPushRoute('/nearby'), '/nearby');
      expect(guardPushRoute('/nearby?renew=1'), '/nearby?renew=1');
    });

    test('allows incoming request, match, and group routes with ids', () {
      expect(
        guardPushRoute('/requests/incoming/req_123'),
        '/requests/incoming/req_123',
      );
      expect(guardPushRoute('/match/grp_456'), '/match/grp_456');
      expect(guardPushRoute('/groups/grp_456'), '/groups/grp_456');
      expect(guardPushRoute('/groups/grp_456/rate'), '/groups/grp_456/rate');
      expect(guardPushRoute('/ratings/prm_1'), '/ratings/prm_1');
    });

    test('rejects disallowed, empty, scheme, and missing-id routes', () {
      for (final raw in <String?>[
        null,
        '',
        '/sign-in',
        '/dev',
        '/evil',
        '//evil.com/nearby',
        'https://evil.com/nearby',
        '/requests/incoming/',
        '/match/',
        '/ratings/',
        '/groups/',
      ]) {
        expect(guardPushRoute(raw), AppRoutes.home, reason: 'raw=$raw');
      }
    });
  });

  group('resolvePushTapDestination', () {
    test('routes expired request_incoming to /nearby with expired flag', () {
      final now = DateTime.utc(2026, 12, 16, 12);
      final dest = resolvePushTapDestination(<String, Object?>{
        'type': 'request_incoming',
        'route': '/requests/incoming/req_1',
        'expiresAt': '2026-12-16T11:59:59.000Z',
      }, now: now);
      expect(dest.route, AppRoutes.nearby);
      expect(dest.expiredIncomingRequest, isTrue);
    });

    test('routes request_incoming at exact expiresAt to /nearby', () {
      final now = DateTime.utc(2026, 12, 16, 12);
      final dest = resolvePushTapDestination(<String, Object?>{
        'type': 'request_incoming',
        'route': '/requests/incoming/req_1',
        'expiresAt': '2026-12-16T12:00:00.000Z',
      }, now: now);
      expect(dest.route, AppRoutes.nearby);
      expect(dest.expiredIncomingRequest, isTrue);
    });

    test('routes unexpired request_incoming to its guarded route', () {
      final now = DateTime.utc(2026, 12, 16, 12);
      final dest = resolvePushTapDestination(<String, Object?>{
        'type': 'request_incoming',
        'route': '/requests/incoming/req_1',
        'expiresAt': '2026-12-16T12:00:45.000Z',
      }, now: now);
      expect(dest.route, '/requests/incoming/req_1');
      expect(dest.expiredIncomingRequest, isFalse);
    });

    test('guards other notification routes', () {
      final dest = resolvePushTapDestination(<String, Object?>{
        'type': 'request_accepted',
        'route': '/match/grp_9',
      });
      expect(dest.route, '/match/grp_9');
      expect(dest.expiredIncomingRequest, isFalse);
    });
  });
}
