import 'package:dio/dio.dart';

/// Supplies the per-request credentials the API expects (ADR 0007/0025).
///
/// Implementations must never log the tokens they return.
abstract interface class RequestCredentials {
  /// The signed-in user's Firebase ID token, or `null` when signed out.
  Future<String?> idToken({bool forceRefresh = false});

  /// A Firebase App Check token, or `null` if none could be obtained.
  Future<String?> appCheckToken();
}

/// Used when Firebase is unavailable (tests, non-Android): no credentials.
class NoRequestCredentials implements RequestCredentials {
  const new();

  @override
  Future<String?> idToken({bool forceRefresh = false}) async => null;

  @override
  Future<String?> appCheckToken() async => null;
}

/// Adds `Authorization: Bearer <ID token>` and `X-Firebase-AppCheck` to
/// every request to the API origin. On a 401 `UNAUTHENTICATED` it
/// force-refreshes the ID token and replays the request once.
///
/// Missing tokens are not an error here: public routes need none, and the
/// server answers protected ones with 401/`APP_CHECK_FAILED`.
class AuthInterceptor extends Interceptor {
  new({required this.dio, required this.credentials});

  final Dio dio;
  final RequestCredentials credentials;

  static const String authorizationHeader = 'Authorization';
  static const String appCheckHeader = 'X-Firebase-AppCheck';
  static const String _refreshedKey = 'nb.auth.refresh';
  static const String _replayedKey = 'nb.auth.replayed';

  Future<String?>? _refreshing;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    options.headers.remove(authorizationHeader);
    options.headers.remove(appCheckHeader);
    // Tokens go only to our API, never to an absolute URL on another host.
    if (!_isApiOrigin(options)) return handler.next(options);

    final forceRefresh = options.extra.remove(_refreshedKey) == true;
    if (forceRefresh) options.extra[_replayedKey] = true;
    final (idToken, appCheck) = await (
      _safe(() => forceRefresh ? _refreshedIdToken() : credentials.idToken()),
      _safe(credentials.appCheckToken),
    ).wait;
    if (idToken != null) {
      options.headers[authorizationHeader] = 'Bearer $idToken';
    }
    if (appCheck != null) options.headers[appCheckHeader] = appCheck;
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final canReplay =
        err.response?.statusCode == 401 &&
        _errorCode(err.response?.data) == 'UNAUTHENTICATED' &&
        options.headers.containsKey(authorizationHeader) &&
        options.extra[_replayedKey] != true &&
        options.data is! FormData &&
        options.data is! Stream<Object?>;
    if (!canReplay) return handler.next(err);

    options.extra[_refreshedKey] = true;
    try {
      handler.resolve(await dio.fetch<Object?>(options));
    } on DioException catch (replayError) {
      handler.next(replayError);
    } on Object {
      handler.next(err);
    }
  }

  /// Concurrent 401s share one forced refresh.
  Future<String?> _refreshedIdToken() => _refreshing ??= credentials
      .idToken(forceRefresh: true)
      .whenComplete(() => _refreshing = null);

  static bool _isApiOrigin(RequestOptions options) {
    final base = Uri.tryParse(options.baseUrl);
    if (base == null || !base.hasAuthority) return false;
    return options.uri.origin == base.origin;
  }

  /// Token providers can throw (no network, Play Integrity unavailable).
  /// The request still goes out; the server decides.
  static Future<String?> _safe(Future<String?> Function() read) async {
    try {
      return await read();
    } on Object {
      return null;
    }
  }

  static String? _errorCode(Object? data) => switch (data) {
    {'error': {'code': final String code}} => code,
    _ => null,
  };
}
