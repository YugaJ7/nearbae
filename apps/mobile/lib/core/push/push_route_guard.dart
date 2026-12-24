import 'package:nearbae/app/router/app_routes.dart';

/// Destination resolved from a notification tap payload.
final class PushTapDestination {
  /// Creates a [PushTapDestination].
  const new({
    required this.route,
    this.expiredIncomingRequest = false,
    this.notificationId,
  });

  /// Safe in-app GoRouter location.
  final String route;

  /// Whether the tap was for a `request_incoming` notification whose
  /// `expiresAt` has already passed.
  final bool expiredIncomingRequest;

  /// Inbox row of the tapped notification, to mark it read.
  final String? notificationId;
}

/// Filters [rawRoute] against the push tap allow-list.
///
/// Only routes starting with `/nearby`, `/requests/incoming/`, `/match/`,
/// `/groups/`, `/ratings/`, or exact `/` are permitted; anything else falls back to
/// [AppRoutes.home].
String guardPushRoute(String? rawRoute) {
  if (rawRoute == null || rawRoute.isEmpty) return AppRoutes.home;
  if (!rawRoute.startsWith('/') || rawRoute.startsWith('//')) {
    return AppRoutes.home;
  }

  final uri = Uri.tryParse(rawRoute);
  if (uri == null || uri.hasScheme || uri.hasAuthority) {
    return AppRoutes.home;
  }

  final path = uri.path;
  if (path == AppRoutes.home) return rawRoute;
  if (path == AppRoutes.nearby || path.startsWith('${AppRoutes.nearby}/')) {
    return rawRoute;
  }
  if (_hasNonEmptySuffix(path, '/requests/incoming/')) return rawRoute;
  if (_hasNonEmptySuffix(path, '/match/')) return rawRoute;
  if (_hasNonEmptySuffix(path, '/groups/')) return rawRoute;
  if (_hasNonEmptySuffix(path, '/ratings/')) return rawRoute;

  return AppRoutes.home;
}

bool _hasNonEmptySuffix(String path, String prefix) =>
    path.startsWith(prefix) && path.length > prefix.length;

/// Resolves the destination for a tapped FCM message [data] map.
///
/// If `type == 'request_incoming'` and `expiresAt` has passed relative to
/// [now], routes to [AppRoutes.nearby] with
/// [PushTapDestination.expiredIncomingRequest] set to `true`.
PushTapDestination resolvePushTapDestination(
  Map<String, Object?> data, {
  DateTime? now,
}) {
  final rawNotificationId = data['notificationId'];
  final notificationId = rawNotificationId is String ? rawNotificationId : null;
  final type = data['type'];
  if (type == 'request_incoming') {
    final expiresAtRaw = data['expiresAt'];
    if (expiresAtRaw is String) {
      final expiresAt = DateTime.tryParse(expiresAtRaw);
      if (expiresAt != null) {
        final current = (now ?? DateTime.now()).toUtc();
        if (!current.isBefore(expiresAt.toUtc())) {
          return PushTapDestination(
            route: AppRoutes.nearby,
            expiredIncomingRequest: true,
            notificationId: notificationId,
          );
        }
      }
    }
  }

  final rawRoute = data['route'];
  return PushTapDestination(
    route: guardPushRoute(rawRoute is String ? rawRoute : null),
    notificationId: notificationId,
  );
}
