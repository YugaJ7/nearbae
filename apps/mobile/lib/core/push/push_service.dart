import 'dart:async';
import 'dart:convert';
import 'dart:ui' show Color;

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/core/push/device_token_repository.dart';
import 'package:nearbae/core/push/push_channels.dart';
import 'package:nearbae/core/push/push_route_guard.dart';
import 'package:nearbae/core/realtime/event_dedupe.dart';
import 'package:nearbae/l10n/gen/app_localizations.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart'
    hide NotificationSettings;

/// Abstraction over [FirebaseMessaging] for unit testing.
abstract interface class PushMessagingClient {
  /// Returns the current FCM registration token, or `null` if unavailable.
  Future<String?> getToken();

  /// Emits whenever the FCM registration token rotates.
  Stream<String> get onTokenRefresh;

  /// Returns the [RemoteMessage] that launched the app from terminated state.
  Future<RemoteMessage?> getInitialMessage();

  /// Emits FCM messages received while the app is in the foreground.
  Stream<RemoteMessage> get onMessage;

  /// Emits FCM messages whose notification was tapped from the background.
  Stream<RemoteMessage> get onMessageOpenedApp;

  /// Prompts the user for notification permission on Android 13+ / iOS.
  Future<NotificationSettings> requestPermission();
}

/// Default [PushMessagingClient] backed by [FirebaseMessaging.instance].
@LazySingleton(as: PushMessagingClient)
final class FirebasePushMessagingClient implements PushMessagingClient {
  const new();

  FirebaseMessaging get _instance => FirebaseMessaging.instance;

  @override
  // Backend device-registration contract still uses FCM tokens.
  // ignore: deprecated_member_use
  Future<String?> getToken() => _instance.getToken();

  @override
  // Backend device-registration contract still uses FCM token refresh.
  // ignore: deprecated_member_use
  Stream<String> get onTokenRefresh => _instance.onTokenRefresh;

  @override
  Future<RemoteMessage?> getInitialMessage() => _instance.getInitialMessage();

  @override
  Stream<RemoteMessage> get onMessage => FirebaseMessaging.onMessage;

  @override
  Stream<RemoteMessage> get onMessageOpenedApp =>
      FirebaseMessaging.onMessageOpenedApp;

  @override
  Future<NotificationSettings> requestPermission() =>
      _instance.requestPermission();
}

/// Abstraction over [FlutterLocalNotificationsPlugin] for unit testing.
abstract interface class LocalNotificationsClient {
  /// Initializes the local notifications plugin and registers [onTap].
  Future<void> initialize({required void Function(String? payload) onTap});

  /// Creates Android notification [channels] on Android 8+.
  Future<void> createAndroidChannels(List<AndroidNotificationChannel> channels);

  /// Displays a local notification.
  Future<void> show({
    required int id,
    required String title,
    required String body,
    required AndroidNotificationDetails androidDetails,
    String? payload,
  });
}

/// Default [LocalNotificationsClient] backed by
/// [FlutterLocalNotificationsPlugin].
@LazySingleton(as: LocalNotificationsClient)
final class FlutterLocalNotificationsClient
    implements LocalNotificationsClient {
  const new();

  FlutterLocalNotificationsPlugin get _plugin =>
      FlutterLocalNotificationsPlugin();

  @override
  Future<void> initialize({
    required void Function(String? payload) onTap,
  }) async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('ic_stat_nearbae'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );
    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) => onTap(response.payload),
    );
  }

  @override
  Future<void> createAndroidChannels(
    List<AndroidNotificationChannel> channels,
  ) async {
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidPlugin == null) return;
    for (final channel in channels) {
      await androidPlugin.createNotificationChannel(channel);
    }
  }

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
    required AndroidNotificationDetails androidDetails,
    String? payload,
  }) {
    return _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(android: androidDetails),
      payload: payload,
    );
  }
}

/// Coordinates FCM initialization, Android channels, foreground local
/// notifications (deduped via [EventDedupe]), tap routing, and device token
/// registration.
///
/// Never logs device tokens.
@lazySingleton
final class PushService {
  /// Creates a [PushService].
  new({
    required this._messaging,
    required this._localNotifications,
    required this._deviceTokenRepository,
    required this._eventDedupe,
    @ignoreParam this._platformOverride,
    @ignoreParam Clock? clock,
  }) : _clock = clock ?? _defaultClock;

  static const Color _notificationAccentColor = Color(0xFF2455C5);

  final PushMessagingClient _messaging;
  final LocalNotificationsClient _localNotifications;
  final DeviceTokenRepository _deviceTokenRepository;
  final EventDedupe _eventDedupe;
  final DevicePlatform? _platformOverride;
  final Clock _clock;

  bool _initialized = false;
  bool _isSessionReady = false;
  String? _lastToken;
  AppLocalizations? _l10n;
  void Function(PushTapDestination destination)? _onNavigate;
  PushTapDestination? _pendingTap;
  int _nextNotificationId = 1;

  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onOpenedSub;
  StreamSubscription<String>? _onTokenRefreshSub;

  static DateTime _defaultClock() => DateTime.now().toUtc();

  DevicePlatform get _platform =>
      _platformOverride ??
      (defaultTargetPlatform == TargetPlatform.iOS
          ? DevicePlatform.ios
          : DevicePlatform.android);

  /// Initializes channels, local notifications, FCM listeners, and checks for
  /// a cold-start notification tap.
  Future<void> init({
    required AppLocalizations l10n,
    required void Function(PushTapDestination destination) onNavigate,
  }) async {
    _l10n = l10n;
    _onNavigate = onNavigate;
    if (_initialized) return;
    _initialized = true;

    final channels = PushChannels.all(l10n)
        .map((spec) => spec.toAndroidChannel())
        .toList(growable: false);
    await _localNotifications.createAndroidChannels(channels);
    await _localNotifications.initialize(onTap: _onLocalNotificationTap);

    _onMessageSub = _messaging.onMessage.listen(_onForegroundMessage);
    _onOpenedSub = _messaging.onMessageOpenedApp.listen(_onMessageOpenedApp);
    _onTokenRefreshSub = _messaging.onTokenRefresh.listen(_onTokenRefresh);

    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleTapData(initialMessage.data);
    }
  }

  /// Registers the current device token and flushes any pending cold-start tap.
  Future<void> onSessionReady() async {
    final alreadyReady = _isSessionReady;
    _isSessionReady = true;
    final pending = _pendingTap;
    if (pending != null && _onNavigate != null) {
      _pendingTap = null;
      _onNavigate!(pending);
    }
    if (alreadyReady) return;

    try {
      final token = await _messaging.getToken();
      if (token != null && token.isNotEmpty) {
        _lastToken = token;
        await _deviceTokenRepository.registerDevice(
          token: token,
          platform: _platform,
        );
      }
    } on Object {
      // Best-effort token registration; never block session startup.
    }
  }

  /// Unregisters the current device token before Firebase sign-out.
  Future<void> unregisterToken() async {
    _isSessionReady = false;
    try {
      final token = await _messaging.getToken() ?? _lastToken;
      _lastToken = null;
      if (token != null && token.isNotEmpty) {
        await _deviceTokenRepository.unregisterDevice(token: token);
      }
    } on Object {
      _lastToken = null;
    }
  }

  /// Requests OS notification permission.
  Future<void> requestPermission() async {
    try {
      await _messaging.requestPermission();
    } on Object {
      // Best-effort permission prompt.
    }
  }

  Future<void> _onForegroundMessage(RemoteMessage message) async {
    final eventId = message.data['eventId'];
    if (eventId is String &&
        eventId.isNotEmpty &&
        !_eventDedupe.checkAndAdd(eventId)) {
      return;
    }

    final l10n = _l10n;
    if (l10n == null) return;

    final type = message.data['type'];
    final channelId = PushChannels.channelIdForNotificationType(
      type is String ? type : null,
    );
    final spec = PushChannels.specForChannelId(l10n, channelId);

    final rawTitle = message.notification?.title;
    final title = (rawTitle != null && rawTitle.isNotEmpty)
        ? rawTitle
        : l10n.app_title;

    final rawBody = message.notification?.body;
    final body = (rawBody != null && rawBody.isNotEmpty)
        ? rawBody
        : l10n.notif_public_generic;

    final notificationId = _nextNotificationId++;
    final details = AndroidNotificationDetails(
      spec.id,
      spec.name,
      channelDescription: spec.description,
      importance: spec.importance,
      priority: spec.priority,
      icon: 'ic_stat_nearbae',
      color: _notificationAccentColor,
      visibility: NotificationVisibility.private,
    );

    await _localNotifications.show(
      id: notificationId,
      title: title,
      body: body,
      androidDetails: details,
      payload: jsonEncode(message.data),
    );
  }

  void _onMessageOpenedApp(RemoteMessage message) {
    _handleTapData(message.data);
  }

  void _onLocalNotificationTap(String? payload) {
    if (payload == null || payload.isEmpty) return;
    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map<String, Object?>) {
        _handleTapData(decoded);
      }
    } on Object {
      _handleTapData(const <String, Object?>{});
    }
  }

  void _handleTapData(Map<String, Object?> data) {
    final destination = resolvePushTapDestination(data, now: _clock());
    final navigate = _onNavigate;
    if (_isSessionReady && navigate != null) {
      navigate(destination);
    } else {
      _pendingTap = destination;
    }
  }

  Future<void> _onTokenRefresh(String token) async {
    if (token.isEmpty) return;
    _lastToken = token;
    if (!_isSessionReady) return;
    try {
      await _deviceTokenRepository.registerDevice(
        token: token,
        platform: _platform,
      );
    } on Object {
      // Best-effort token refresh registration.
    }
  }

  /// Cancels active FCM stream subscriptions.
  @disposeMethod
  Future<void> dispose() async {
    await _onMessageSub?.cancel();
    await _onOpenedSub?.cancel();
    await _onTokenRefreshSub?.cancel();
  }
}
