import 'package:dio/dio.dart';
import 'package:nearbae/core/network/interceptors.dart';
import 'package:nearbae/core/network/server_status_listener.dart';

/// Builds the app's [Dio] client.
///
/// Auth (Firebase ID token) and App Check interceptors are added in Phase 2.
Dio createDio({
  required String baseUrl,
  required String appVersion,
  required ServerStatusListener statusListener,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 20),
      contentType: Headers.jsonContentType,
    ),
  );
  dio.interceptors.addAll([
    RequestHeadersInterceptor(appVersion: appVersion),
    ServerStatusInterceptor(listener: statusListener),
    RetryInterceptor(dio: dio, listener: statusListener),
  ]);
  return dio;
}
