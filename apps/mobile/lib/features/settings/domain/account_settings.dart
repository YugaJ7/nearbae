// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:freezed_annotation/freezed_annotation.dart';

part 'account_settings.freezed.dart';

/// Push categories the user can switch off in v1 (ADR 0035).
enum NotificationPreference { nearbyOrders, requests, orderUpdates, messages }

/// Settings stored on the server. The API replaces them as a whole, so
/// [orderRuns] and [theme] are carried along unchanged.
@freezed
abstract class AccountSettings with _$AccountSettings {
  /// Creates an [AccountSettings].
  const factory AccountSettings({
    required bool nearbyOrders,
    required bool requests,
    required bool orderUpdates,
    required bool messages,

    /// Order runs are v2: kept, but not shown.
    required bool orderRuns,

    /// Server-side theme value; the app keeps its theme on the device.
    required String theme,
  }) = _AccountSettings;

  const AccountSettings._();

  /// Whether pushes of [preference] are on.
  bool isOn(NotificationPreference preference) => switch (preference) {
    NotificationPreference.nearbyOrders => nearbyOrders,
    NotificationPreference.requests => requests,
    NotificationPreference.orderUpdates => orderUpdates,
    NotificationPreference.messages => messages,
  };

  /// A copy with [preference] switched to [isOn].
  AccountSettings withPreference(
    NotificationPreference preference, {
    required bool isOn,
  }) => switch (preference) {
    NotificationPreference.nearbyOrders => copyWith(nearbyOrders: isOn),
    NotificationPreference.requests => copyWith(requests: isOn),
    NotificationPreference.orderUpdates => copyWith(orderUpdates: isOn),
    NotificationPreference.messages => copyWith(messages: isOn),
  };
}
