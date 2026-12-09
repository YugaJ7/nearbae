// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'circles_client.dart';

// dart format off

// **************************************************************************
// RetrofitGenerator
// **************************************************************************

// ignore_for_file: type=lint
// ignore_for_file: unnecessary_brace_in_string_interps,no_leading_underscores_for_local_identifiers,unused_element,unnecessary_string_interpolations,unused_element_parameter,avoid_unused_constructor_parameters,unreachable_from_main,avoid_redundant_argument_values

class _CirclesClient extends CirclesClient {
  _CirclesClient._(this._dio, Dio _transport, {this.baseUrl, this.errorLogger})
    : super._(_transport);

  final Dio _dio;

  String? baseUrl;

  final ParseErrorLogger? errorLogger;

  @override
  Future<SearchCirclesResponse200> searchCircles({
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
    String? query2,
    String? near,
    int? limit,
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{
      r'query': query2,
      r'near': near,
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
    final _options = _setStreamType<SearchCirclesResponse200>(
      Options(method: 'GET', headers: _headers, extra: _extra)
          .compose(
            _dio.options,
            '/v1/circles',
            queryParameters: queryParameters,
            data: _data,
            cancelToken: cancelToken,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late SearchCirclesResponse200 _value;
    try {
      _value = SearchCirclesResponse200.fromJson(_result.data!);
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<CircleDetail> createCircle({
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
    required CircleCreateRequest body,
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
    final _options = _setStreamType<CircleDetail>(
      Options(
            method: 'POST',
            headers: _headers,
            extra: _extra,
            contentType: 'application/json',
          )
          .compose(
            _dio.options,
            '/v1/circles',
            queryParameters: queryParameters,
            data: _data,
            cancelToken: cancelToken,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late CircleDetail _value;
    try {
      _value = CircleDetail.fromJson(_result.data!);
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<ListMyCirclesResponse200> listMyCircles({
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
    final _options = _setStreamType<ListMyCirclesResponse200>(
      Options(method: 'GET', headers: _headers, extra: _extra)
          .compose(
            _dio.options,
            '/v1/circles/mine',
            queryParameters: queryParameters,
            data: _data,
            cancelToken: cancelToken,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late ListMyCirclesResponse200 _value;
    try {
      _value = ListMyCirclesResponse200.fromJson(_result.data!);
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<JoinCirclesByEmailResponse200> joinCirclesByEmail({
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
    final _options = _setStreamType<JoinCirclesByEmailResponse200>(
      Options(method: 'POST', headers: _headers, extra: _extra)
          .compose(
            _dio.options,
            '/v1/circles/join-by-email',
            queryParameters: queryParameters,
            data: _data,
            cancelToken: cancelToken,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late JoinCirclesByEmailResponse200 _value;
    try {
      _value = JoinCirclesByEmailResponse200.fromJson(_result.data!);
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
