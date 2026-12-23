// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_client.dart';

// dart format off

// **************************************************************************
// RetrofitGenerator
// **************************************************************************

// ignore_for_file: type=lint
// ignore_for_file: unnecessary_brace_in_string_interps,no_leading_underscores_for_local_identifiers,unused_element,unnecessary_string_interpolations,unused_element_parameter,avoid_unused_constructor_parameters,unreachable_from_main,avoid_redundant_argument_values

class _MeClient extends MeClient {
  _MeClient._(this._dio, Dio _transport, {this.baseUrl, this.errorLogger})
    : super._(_transport);

  final Dio _dio;

  String? baseUrl;

  final ParseErrorLogger? errorLogger;

  @override
  Future<Me> getMe({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "https://{service}.onrender.com",
          "description":
              "Render free web service (single environment — ADR 0014)",
          "variables": {
            "service": {
              "default": "nearbae-api",
              "description":
                  "Render service name (final name chosen in Phase 1).",
            },
          },
        },
        {
          "url": "http://localhost:3000",
          "description": "Local development server",
        },
      ],
      "openapi.security": [
        {"firebaseIdToken": [], "appCheck": []},
        {"firebaseIdToken": []},
      ],
      "openapi.securitySchemes": {
        "firebaseIdToken": {
          "type": "http",
          "scheme": "bearer",
          "bearerFormat": "Firebase ID token (JWT)",
          "description": "Firebase Auth ID token from the app (Google or email-link sign-in), verified with firebase-admin.",
        },
        "appCheck": {
          "type": "apiKey",
          "name": "X-Firebase-AppCheck",
          "in": "header",
          "description": "Firebase App Check token (Play Integrity; debug provider only on named developer devices). Enforced in production (the server will not boot with `APP_CHECK_ENFORCE=false` outside development/test or on Render).",
        },
      },
    },
    CancelToken? cancelToken,
    Options? options,
    String? xRequestId,
    String? xAppVersion,
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{};
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{
      r'Accept': 'application/json',
      r'X-Request-Id': xRequestId,
      r'X-App-Version': xAppVersion,
    };
    _headers.removeWhere((k, v) => v == null);
    const Map<String, dynamic>? _data = null;
    final _options = _setStreamType<Me>(
      Options(method: 'GET', headers: _headers, extra: _extra)
          .compose(
            _dio.options,
            '/v1/me',
            queryParameters: queryParameters,
            data: _data,
            cancelToken: cancelToken,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late Me _value;
    try {
      _value = Me.fromJson(_result.data!);
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<void> deleteMe({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "https://{service}.onrender.com",
          "description":
              "Render free web service (single environment — ADR 0014)",
          "variables": {
            "service": {
              "default": "nearbae-api",
              "description":
                  "Render service name (final name chosen in Phase 1).",
            },
          },
        },
        {
          "url": "http://localhost:3000",
          "description": "Local development server",
        },
      ],
      "openapi.security": [
        {"firebaseIdToken": [], "appCheck": []},
        {"firebaseIdToken": []},
      ],
      "openapi.securitySchemes": {
        "firebaseIdToken": {
          "type": "http",
          "scheme": "bearer",
          "bearerFormat": "Firebase ID token (JWT)",
          "description": "Firebase Auth ID token from the app (Google or email-link sign-in), verified with firebase-admin.",
        },
        "appCheck": {
          "type": "apiKey",
          "name": "X-Firebase-AppCheck",
          "in": "header",
          "description": "Firebase App Check token (Play Integrity; debug provider only on named developer devices). Enforced in production (the server will not boot with `APP_CHECK_ENFORCE=false` outside development/test or on Render).",
        },
      },
    },
    CancelToken? cancelToken,
    Options? options,
    String? xRequestId,
    String? xAppVersion,
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{};
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{
      r'Accept': 'application/json',
      r'X-Request-Id': xRequestId,
      r'X-App-Version': xAppVersion,
    };
    _headers.removeWhere((k, v) => v == null);
    const Map<String, dynamic>? _data = null;
    final _options = _setStreamType<void>(
      Options(method: 'DELETE', headers: _headers, extra: _extra)
          .compose(
            _dio.options,
            '/v1/me',
            queryParameters: queryParameters,
            data: _data,
            cancelToken: cancelToken,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    await _dio.fetch<void>(_options);
  }

  @override
  Future<Me> updateMe({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "https://{service}.onrender.com",
          "description":
              "Render free web service (single environment — ADR 0014)",
          "variables": {
            "service": {
              "default": "nearbae-api",
              "description":
                  "Render service name (final name chosen in Phase 1).",
            },
          },
        },
        {
          "url": "http://localhost:3000",
          "description": "Local development server",
        },
      ],
      "openapi.security": [
        {"firebaseIdToken": [], "appCheck": []},
        {"firebaseIdToken": []},
      ],
      "openapi.securitySchemes": {
        "firebaseIdToken": {
          "type": "http",
          "scheme": "bearer",
          "bearerFormat": "Firebase ID token (JWT)",
          "description": "Firebase Auth ID token from the app (Google or email-link sign-in), verified with firebase-admin.",
        },
        "appCheck": {
          "type": "apiKey",
          "name": "X-Firebase-AppCheck",
          "in": "header",
          "description": "Firebase App Check token (Play Integrity; debug provider only on named developer devices). Enforced in production (the server will not boot with `APP_CHECK_ENFORCE=false` outside development/test or on Render).",
        },
      },
    },
    CancelToken? cancelToken,
    Options? options,
    String? xRequestId,
    String? xAppVersion,
    required UpdateMeRequest body,
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{};
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{
      r'Accept': 'application/json',
      r'Content-Type': 'application/json',
      r'X-Request-Id': xRequestId,
      r'X-App-Version': xAppVersion,
    };
    _headers.removeWhere((k, v) => v == null);
    final _data = <String, dynamic>{};
    _data.addAll(body.toJson());
    final _options = _setStreamType<Me>(
      Options(
            method: 'PATCH',
            headers: _headers,
            extra: _extra,
            contentType: 'application/json',
          )
          .compose(
            _dio.options,
            '/v1/me',
            queryParameters: queryParameters,
            data: _data,
            cancelToken: cancelToken,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late Me _value;
    try {
      _value = Me.fromJson(_result.data!);
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<Me> acceptLegal({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "https://{service}.onrender.com",
          "description":
              "Render free web service (single environment — ADR 0014)",
          "variables": {
            "service": {
              "default": "nearbae-api",
              "description":
                  "Render service name (final name chosen in Phase 1).",
            },
          },
        },
        {
          "url": "http://localhost:3000",
          "description": "Local development server",
        },
      ],
      "openapi.security": [
        {"firebaseIdToken": [], "appCheck": []},
        {"firebaseIdToken": []},
      ],
      "openapi.securitySchemes": {
        "firebaseIdToken": {
          "type": "http",
          "scheme": "bearer",
          "bearerFormat": "Firebase ID token (JWT)",
          "description": "Firebase Auth ID token from the app (Google or email-link sign-in), verified with firebase-admin.",
        },
        "appCheck": {
          "type": "apiKey",
          "name": "X-Firebase-AppCheck",
          "in": "header",
          "description": "Firebase App Check token (Play Integrity; debug provider only on named developer devices). Enforced in production (the server will not boot with `APP_CHECK_ENFORCE=false` outside development/test or on Render).",
        },
      },
    },
    CancelToken? cancelToken,
    Options? options,
    String? xRequestId,
    String? xAppVersion,
    required LegalAcceptanceRequest body,
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{};
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{
      r'Accept': 'application/json',
      r'Content-Type': 'application/json',
      r'X-Request-Id': xRequestId,
      r'X-App-Version': xAppVersion,
    };
    _headers.removeWhere((k, v) => v == null);
    final _data = <String, dynamic>{};
    _data.addAll(body.toJson());
    final _options = _setStreamType<Me>(
      Options(
            method: 'POST',
            headers: _headers,
            extra: _extra,
            contentType: 'application/json',
          )
          .compose(
            _dio.options,
            '/v1/me/legal-acceptance',
            queryParameters: queryParameters,
            data: _data,
            cancelToken: cancelToken,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late Me _value;
    try {
      _value = Me.fromJson(_result.data!);
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<UserSettings> replaceSettings({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "https://{service}.onrender.com",
          "description":
              "Render free web service (single environment — ADR 0014)",
          "variables": {
            "service": {
              "default": "nearbae-api",
              "description":
                  "Render service name (final name chosen in Phase 1).",
            },
          },
        },
        {
          "url": "http://localhost:3000",
          "description": "Local development server",
        },
      ],
      "openapi.security": [
        {"firebaseIdToken": [], "appCheck": []},
        {"firebaseIdToken": []},
      ],
      "openapi.securitySchemes": {
        "firebaseIdToken": {
          "type": "http",
          "scheme": "bearer",
          "bearerFormat": "Firebase ID token (JWT)",
          "description": "Firebase Auth ID token from the app (Google or email-link sign-in), verified with firebase-admin.",
        },
        "appCheck": {
          "type": "apiKey",
          "name": "X-Firebase-AppCheck",
          "in": "header",
          "description": "Firebase App Check token (Play Integrity; debug provider only on named developer devices). Enforced in production (the server will not boot with `APP_CHECK_ENFORCE=false` outside development/test or on Render).",
        },
      },
    },
    CancelToken? cancelToken,
    Options? options,
    String? xRequestId,
    String? xAppVersion,
    required UserSettings body,
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{};
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{
      r'Accept': 'application/json',
      r'Content-Type': 'application/json',
      r'X-Request-Id': xRequestId,
      r'X-App-Version': xAppVersion,
    };
    _headers.removeWhere((k, v) => v == null);
    final _data = <String, dynamic>{};
    _data.addAll(body.toJson());
    final _options = _setStreamType<UserSettings>(
      Options(
            method: 'PUT',
            headers: _headers,
            extra: _extra,
            contentType: 'application/json',
          )
          .compose(
            _dio.options,
            '/v1/me/settings',
            queryParameters: queryParameters,
            data: _data,
            cancelToken: cancelToken,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late UserSettings _value;
    try {
      _value = UserSettings.fromJson(_result.data!);
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<void> registerDevice({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "https://{service}.onrender.com",
          "description":
              "Render free web service (single environment — ADR 0014)",
          "variables": {
            "service": {
              "default": "nearbae-api",
              "description":
                  "Render service name (final name chosen in Phase 1).",
            },
          },
        },
        {
          "url": "http://localhost:3000",
          "description": "Local development server",
        },
      ],
      "openapi.security": [
        {"firebaseIdToken": [], "appCheck": []},
        {"firebaseIdToken": []},
      ],
      "openapi.securitySchemes": {
        "firebaseIdToken": {
          "type": "http",
          "scheme": "bearer",
          "bearerFormat": "Firebase ID token (JWT)",
          "description": "Firebase Auth ID token from the app (Google or email-link sign-in), verified with firebase-admin.",
        },
        "appCheck": {
          "type": "apiKey",
          "name": "X-Firebase-AppCheck",
          "in": "header",
          "description": "Firebase App Check token (Play Integrity; debug provider only on named developer devices). Enforced in production (the server will not boot with `APP_CHECK_ENFORCE=false` outside development/test or on Render).",
        },
      },
    },
    CancelToken? cancelToken,
    Options? options,
    String? xRequestId,
    String? xAppVersion,
    required DeviceRegistration body,
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{};
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{
      r'Accept': 'application/json',
      r'Content-Type': 'application/json',
      r'X-Request-Id': xRequestId,
      r'X-App-Version': xAppVersion,
    };
    _headers.removeWhere((k, v) => v == null);
    final _data = <String, dynamic>{};
    _data.addAll(body.toJson());
    final _options = _setStreamType<void>(
      Options(
            method: 'POST',
            headers: _headers,
            extra: _extra,
            contentType: 'application/json',
          )
          .compose(
            _dio.options,
            '/v1/me/devices',
            queryParameters: queryParameters,
            data: _data,
            cancelToken: cancelToken,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    await _dio.fetch<void>(_options);
  }

  @override
  Future<void> unregisterDevice({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "https://{service}.onrender.com",
          "description":
              "Render free web service (single environment — ADR 0014)",
          "variables": {
            "service": {
              "default": "nearbae-api",
              "description":
                  "Render service name (final name chosen in Phase 1).",
            },
          },
        },
        {
          "url": "http://localhost:3000",
          "description": "Local development server",
        },
      ],
      "openapi.security": [
        {"firebaseIdToken": [], "appCheck": []},
        {"firebaseIdToken": []},
      ],
      "openapi.securitySchemes": {
        "firebaseIdToken": {
          "type": "http",
          "scheme": "bearer",
          "bearerFormat": "Firebase ID token (JWT)",
          "description": "Firebase Auth ID token from the app (Google or email-link sign-in), verified with firebase-admin.",
        },
        "appCheck": {
          "type": "apiKey",
          "name": "X-Firebase-AppCheck",
          "in": "header",
          "description": "Firebase App Check token (Play Integrity; debug provider only on named developer devices). Enforced in production (the server will not boot with `APP_CHECK_ENFORCE=false` outside development/test or on Render).",
        },
      },
    },
    CancelToken? cancelToken,
    Options? options,
    String? xRequestId,
    String? xAppVersion,
    required DeviceUnregistration body,
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{};
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{
      r'Accept': 'application/json',
      r'Content-Type': 'application/json',
      r'X-Request-Id': xRequestId,
      r'X-App-Version': xAppVersion,
    };
    _headers.removeWhere((k, v) => v == null);
    final _data = <String, dynamic>{};
    _data.addAll(body.toJson());
    final _options = _setStreamType<void>(
      Options(
            method: 'POST',
            headers: _headers,
            extra: _extra,
            contentType: 'application/json',
          )
          .compose(
            _dio.options,
            '/v1/me/devices/unregister',
            queryParameters: queryParameters,
            data: _data,
            cancelToken: cancelToken,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    await _dio.fetch<void>(_options);
  }

  @override
  Future<OrderHistoryPage> listMyOrders({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "https://{service}.onrender.com",
          "description":
              "Render free web service (single environment — ADR 0014)",
          "variables": {
            "service": {
              "default": "nearbae-api",
              "description":
                  "Render service name (final name chosen in Phase 1).",
            },
          },
        },
        {
          "url": "http://localhost:3000",
          "description": "Local development server",
        },
      ],
      "openapi.security": [
        {"firebaseIdToken": [], "appCheck": []},
        {"firebaseIdToken": []},
      ],
      "openapi.securitySchemes": {
        "firebaseIdToken": {
          "type": "http",
          "scheme": "bearer",
          "bearerFormat": "Firebase ID token (JWT)",
          "description": "Firebase Auth ID token from the app (Google or email-link sign-in), verified with firebase-admin.",
        },
        "appCheck": {
          "type": "apiKey",
          "name": "X-Firebase-AppCheck",
          "in": "header",
          "description": "Firebase App Check token (Play Integrity; debug provider only on named developer devices). Enforced in production (the server will not boot with `APP_CHECK_ENFORCE=false` outside development/test or on Render).",
        },
      },
    },
    CancelToken? cancelToken,
    Options? options,
    String? xRequestId,
    String? xAppVersion,
    String? before,
    int? limit,
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{
      r'before': before,
      r'limit': limit,
    };
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{
      r'Accept': 'application/json',
      r'X-Request-Id': xRequestId,
      r'X-App-Version': xAppVersion,
    };
    _headers.removeWhere((k, v) => v == null);
    const Map<String, dynamic>? _data = null;
    final _options = _setStreamType<OrderHistoryPage>(
      Options(method: 'GET', headers: _headers, extra: _extra)
          .compose(
            _dio.options,
            '/v1/me/orders',
            queryParameters: queryParameters,
            data: _data,
            cancelToken: cancelToken,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late OrderHistoryPage _value;
    try {
      _value = OrderHistoryPage.fromJson(_result.data!);
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<ListRatingPromptsResponse200> listRatingPrompts({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "https://{service}.onrender.com",
          "description":
              "Render free web service (single environment — ADR 0014)",
          "variables": {
            "service": {
              "default": "nearbae-api",
              "description":
                  "Render service name (final name chosen in Phase 1).",
            },
          },
        },
        {
          "url": "http://localhost:3000",
          "description": "Local development server",
        },
      ],
      "openapi.security": [
        {"firebaseIdToken": [], "appCheck": []},
        {"firebaseIdToken": []},
      ],
      "openapi.securitySchemes": {
        "firebaseIdToken": {
          "type": "http",
          "scheme": "bearer",
          "bearerFormat": "Firebase ID token (JWT)",
          "description": "Firebase Auth ID token from the app (Google or email-link sign-in), verified with firebase-admin.",
        },
        "appCheck": {
          "type": "apiKey",
          "name": "X-Firebase-AppCheck",
          "in": "header",
          "description": "Firebase App Check token (Play Integrity; debug provider only on named developer devices). Enforced in production (the server will not boot with `APP_CHECK_ENFORCE=false` outside development/test or on Render).",
        },
      },
    },
    CancelToken? cancelToken,
    Options? options,
    String? xRequestId,
    String? xAppVersion,
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{};
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{
      r'Accept': 'application/json',
      r'X-Request-Id': xRequestId,
      r'X-App-Version': xAppVersion,
    };
    _headers.removeWhere((k, v) => v == null);
    const Map<String, dynamic>? _data = null;
    final _options = _setStreamType<ListRatingPromptsResponse200>(
      Options(method: 'GET', headers: _headers, extra: _extra)
          .compose(
            _dio.options,
            '/v1/me/rating-prompts',
            queryParameters: queryParameters,
            data: _data,
            cancelToken: cancelToken,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late ListRatingPromptsResponse200 _value;
    try {
      _value = ListRatingPromptsResponse200.fromJson(_result.data!);
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  RequestOptions _setStreamType<T>(RequestOptions requestOptions) {
    if (T != dynamic &&
        !(requestOptions.responseType == ResponseType.bytes ||
            requestOptions.responseType == ResponseType.stream)) {
      if (T == String) {
        requestOptions.responseType = ResponseType.plain;
      } else {
        requestOptions.responseType = ResponseType.json;
      }
    }
    return requestOptions;
  }

  String _combineBaseUrls(String dioBaseUrl, String? baseUrl) {
    if (baseUrl == null || baseUrl.trim().isEmpty) {
      return dioBaseUrl;
    }

    final url = Uri.parse(baseUrl);

    if (url.isAbsolute) {
      return url.toString();
    }

    return Uri.parse(dioBaseUrl).resolveUri(url).toString();
  }
}

// dart format on
