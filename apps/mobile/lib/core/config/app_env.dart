import 'package:flutter/foundation.dart';

/// Build-time configuration from `--dart-define-from-file=config/<name>.json`
/// (ADR 0014). There are no flavors: one app, debug/profile/release.
class AppEnv {
  const new({
    required this.apiBaseUrl,
    required this.socketUrl,
    required this.webBaseUrl,
    required this.firebaseAuthDomain,
    required this.googleServerClientId,
    required this.enableDevTools,
  });

  /// Reads the compile-time defines. Throws [StateError] if a required key
  /// is missing, so a misconfigured build fails at startup, not mid-flow.
  factory fromEnvironment() {
    const api = String.fromEnvironment('API_BASE_URL');
    const socket = String.fromEnvironment('SOCKET_URL');
    const web = String.fromEnvironment('WEB_BASE_URL');
    const authDomain = String.fromEnvironment('FIREBASE_AUTH_DOMAIN');
    const serverClientId = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');
    const devTools = bool.fromEnvironment('ENABLE_DEV_TOOLS');
    return AppEnv.validated(
      apiBaseUrl: api,
      socketUrl: socket.isEmpty ? api : socket,
      webBaseUrl: web,
      firebaseAuthDomain: authDomain,
      googleServerClientId: serverClientId,
      // Dev tools never ship in release builds, whatever the file says.
      enableDevTools: kDebugMode && devTools,
    );
  }

  /// Builds an [AppEnv], rejecting empty or non-http(s) URLs.
  factory validated({
    required String apiBaseUrl,
    required String socketUrl,
    required String webBaseUrl,
    required String firebaseAuthDomain,
    required String googleServerClientId,
    required bool enableDevTools,
  }) {
    for (final MapEntry(:key, :value) in {
      'API_BASE_URL': apiBaseUrl,
      'SOCKET_URL': socketUrl,
      'WEB_BASE_URL': webBaseUrl,
    }.entries) {
      final uri = Uri.tryParse(value);
      if (value.isEmpty ||
          uri == null ||
          !(uri.isScheme('https') || (!kReleaseMode && uri.isScheme('http')))) {
        throw StateError(
          '$key is missing or not an http(s) URL (https in release). Run with '
          '--dart-define-from-file=config/local.json (see config/*.example.json).',
        );
      }
    }
    return AppEnv(
      apiBaseUrl: apiBaseUrl,
      socketUrl: socketUrl,
      webBaseUrl: webBaseUrl,
      firebaseAuthDomain: firebaseAuthDomain,
      googleServerClientId: googleServerClientId,
      enableDevTools: enableDevTools,
    );
  }

  final String apiBaseUrl;
  final String socketUrl;
  final String webBaseUrl;
  final String firebaseAuthDomain;
  final String googleServerClientId;
  final bool enableDevTools;
}
