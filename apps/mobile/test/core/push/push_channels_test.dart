import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/core/push/push_channels.dart';
import 'package:nearbae/l10n/gen/app_localizations_en.dart';

void main() {
  final l10n = AppLocalizationsEn();

  test(
    'defines all 6 Android channels with expected importance and ARB copy',
    () {
      final channels = PushChannels.all(l10n);
      expect(channels, hasLength(6));

      final byId = {for (final c in channels) c.id: c};
      expect(
        byId.keys,
        containsAll(<String>[
          'nearby_orders',
          'requests',
          'order_updates',
          'order_runs',
          'messages',
          'system',
        ]),
      );

      expect(byId['nearby_orders']!.importance, Importance.defaultImportance);
      expect(
        byId['nearby_orders']!.name,
        l10n.notif_channel_nearby_orders_name,
      );
      expect(byId['requests']!.importance, Importance.high);
      expect(byId['requests']!.name, l10n.notif_channel_requests_name);
      expect(byId['order_updates']!.importance, Importance.high);
      expect(
        byId['order_updates']!.name,
        l10n.notif_channel_order_updates_name,
      );
      expect(byId['order_runs']!.importance, Importance.defaultImportance);
      expect(byId['order_runs']!.name, l10n.notif_channel_order_runs_name);
      expect(byId['messages']!.importance, Importance.high);
      expect(byId['messages']!.name, l10n.notif_channel_messages_name);
      expect(byId['system']!.importance, Importance.low);
      expect(byId['system']!.name, l10n.notif_channel_system_name);
    },
  );

  test('maps notification types to channels and defaults to order_updates', () {
    expect(
      PushChannels.channelIdForNotificationType('nearby_order'),
      PushChannels.nearbyOrders,
    );
    expect(
      PushChannels.channelIdForNotificationType('request_incoming'),
      PushChannels.requests,
    );
    expect(
      PushChannels.channelIdForNotificationType('run_reminder'),
      PushChannels.orderRuns,
    );
    expect(
      PushChannels.channelIdForNotificationType('message'),
      PushChannels.messages,
    );
    expect(
      PushChannels.channelIdForNotificationType('system'),
      PushChannels.system,
    );
    expect(
      PushChannels.channelIdForNotificationType('order_placed'),
      PushChannels.orderUpdates,
    );
    expect(
      PushChannels.channelIdForNotificationType(null),
      PushChannels.orderUpdates,
    );
    expect(
      PushChannels.specForChannelId(l10n, 'unknown_channel').id,
      PushChannels.orderUpdates,
    );
  });
}
