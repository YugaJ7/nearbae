import 'package:dio/dio.dart';
import 'package:nearbae/core/network/auth_interceptor.dart';
import 'package:nearbae/core/network/interceptors.dart';
import 'package:nearbae/core/network/server_status_listener.dart';
import 'package:nearbae/core/network/update_required_interceptor.dart';

/// Builds the app's [Dio] client.
///
/// [credentials] adds the Firebase ID token and App Check token (ADR 0025).
/// [onUpdateRequired] runs when the server refuses this app version.
Dio createDio({
  required String baseUrl,
  required String appVersion,
  required ServerStatusListener statusListener,
  RequestCredentials credentials = const NoRequestCredentials(),
  void Function()? onUpdateRequired,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 20),
      contentType: Headers.jsonContentType,
      // The API never redirects; following one could leak auth headers.
      followRedirects: false,
    ),
  );
  dio.interceptors.addAll([
    RequestHeadersInterceptor(appVersion: appVersion),
    AuthInterceptor(dio: dio, credentials: credentials),
    ServerStatusInterceptor(listener: statusListener),
    RetryInterceptor(dio: dio, listener: statusListener),
    if (onUpdateRequired != null)
      UpdateRequiredInterceptor(onUpdateRequired: onUpdateRequired),
  ]);
  return dio;
}
