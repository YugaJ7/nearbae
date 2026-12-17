import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:nearbae/l10n/gen/app_localizations.dart';

/// Metadata for an Android notification channel defined in
/// `docs/realtime-events.md` §6.
final class PushChannelSpec {
  const new({
    required this.id,
    required this.name,
    required this.description,
    required this.importance,
    required this.priority,
  });

  /// Stable Android channel identifier.
  final String id;

  /// Localized channel name shown in system settings.
  final String name;

  /// Localized channel description shown in system settings.
  final String description;

  /// Android channel importance.
  final Importance importance;

  /// Android notification priority matching [importance].
  final Priority priority;

  /// Converts this specification into a plugin [AndroidNotificationChannel].
  AndroidNotificationChannel toAndroidChannel() => AndroidNotificationChannel(
    id,
    name,
    description: description,
    importance: importance,
  );
}

/// Android notification channels for Nearbae (`docs/realtime-events.md` §6).
abstract final class PushChannels {
  static const String nearbyOrders = 'nearby_orders';
  static const String requests = 'requests';
  static const String orderUpdates = 'order_updates';
  static const String orderRuns = 'order_runs';
  static const String messages = 'messages';
  static const String system = 'system';

  /// Returns all six Android notification channels localized with [l10n].
  static List<PushChannelSpec> all(AppLocalizations l10n) => [
    PushChannelSpec(
      id: nearbyOrders,
      name: l10n.notif_channel_nearby_orders_name,
      description: l10n.notif_channel_nearby_orders_description,
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    ),
    PushChannelSpec(
      id: requests,
      name: l10n.notif_channel_requests_name,
      description: l10n.notif_channel_requests_description,
      importance: Importance.high,
      priority: Priority.high,
    ),
    PushChannelSpec(
      id: orderUpdates,
      name: l10n.notif_channel_order_updates_name,
      description: l10n.notif_channel_order_updates_description,
      importance: Importance.high,
      priority: Priority.high,
    ),
    PushChannelSpec(
      id: orderRuns,
      name: l10n.notif_channel_order_runs_name,
      description: l10n.notif_channel_order_runs_description,
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    ),
    PushChannelSpec(
      id: messages,
      name: l10n.notif_channel_messages_name,
      description: l10n.notif_channel_messages_description,
      importance: Importance.high,
      priority: Priority.high,
    ),
    PushChannelSpec(
      id: system,
      name: l10n.notif_channel_system_name,
      description: l10n.notif_channel_system_description,
      importance: Importance.low,
      priority: Priority.low,
    ),
  ];

  /// Maps an FCM `data.type` value to its Android channel id.
  static String channelIdForNotificationType(String? type) => switch (type) {
    'nearby_order' || 'intent_expiring' || 'intent_expired' => nearbyOrders,
    'request_incoming' ||
    'request_accepted' ||
    'request_declined' ||
    'request_expired' => requests,
    'run_reminder' || 'run_cancelled' || 'run_started' => orderRuns,
    'message' => messages,
    'system' => system,
    _ => orderUpdates,
  };

  /// Returns the [PushChannelSpec] for [channelId], falling back to
  /// [orderUpdates].
  static PushChannelSpec specForChannelId(
    AppLocalizations l10n,
    String channelId,
  ) {
    final channels = all(l10n);
    for (final channel in channels) {
      if (channel.id == channelId) return channel;
    }
    return channels.firstWhere((c) => c.id == orderUpdates);
  }
}
