// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dev_client.dart';

// dart format off

// **************************************************************************
// RetrofitGenerator
// **************************************************************************

// ignore_for_file: type=lint
// ignore_for_file: unnecessary_brace_in_string_interps,no_leading_underscores_for_local_identifiers,unused_element,unnecessary_string_interpolations,unused_element_parameter,avoid_unused_constructor_parameters,unreachable_from_main,avoid_redundant_argument_values

class _DevClient extends DevClient {
  _DevClient._(this._dio, Dio _transport, {this.baseUrl, this.errorLogger})
    : super._(_transport);

  final Dio _dio;

  String? baseUrl;

  final ParseErrorLogger? errorLogger;

  @override
  Future<DevSeedResponse> devSeed({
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
    required DevSeedRequest body,
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{};
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{
      r'Accept': 'application/json',
      r'Content-Type': 'application/json',
      r'X-Request-Id': xRequestId,
    };
    _headers.removeWhere((k, v) => v == null);
    final _data = <String, dynamic>{};
    _data.addAll(body.toJson());
    final _options = _setStreamType<DevSeedResponse>(
      Options(
            method: 'POST',
            headers: _headers,
            extra: _extra,
            contentType: 'application/json',
          )
          .compose(
            _dio.options,
            '/v1/dev/seed',
            queryParameters: queryParameters,
            data: _data,
            cancelToken: cancelToken,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late DevSeedResponse _value;
    try {
      _value = DevSeedResponse.fromJson(_result.data!);
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<void> devSeedClear({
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
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{};
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{
      r'Accept': 'application/json',
      r'X-Request-Id': xRequestId,
    };
    _headers.removeWhere((k, v) => v == null);
    const Map<String, dynamic>? _data = null;
    final _options = _setStreamType<void>(
      Options(method: 'DELETE', headers: _headers, extra: _extra)
          .compose(
            _dio.options,
            '/v1/dev/seed',
            queryParameters: queryParameters,
            data: _data,
            cancelToken: cancelToken,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    await _dio.fetch<void>(_options);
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
