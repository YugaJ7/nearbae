import 'package:dio/dio.dart';
import 'package:nearbae/core/errors/app_failure.dart';

/// Converts a [DioException] into an [AppFailure].
AppFailure mapDioException(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionError:
      return const NetworkFailure();
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      return const ServerUnavailableFailure();
    case DioExceptionType.badResponse:
      return _fromResponse(e.response);
    case DioExceptionType.cancel:
    case DioExceptionType.badCertificate:
    case DioExceptionType.unknown:
      return UnknownFailure(e.error);
  }
}

AppFailure _fromResponse(Response<Object?>? response) {
  final status = response?.statusCode ?? 0;
  final data = response?.data;
  if (data is Map<String, Object?>) {
    final error = data['error'];
    if (error is Map<String, Object?>) {
      final code = error['code'];
      final details = error['details'];
      if (code is String && code.isNotEmpty) {
        return ApiFailure(
          statusCode: status,
          code: code,
          details: details is Map<String, Object?> ? details : const {},
        );
      }
    }
  }
  if (status == 502 || status == 503 || status == 504) {
    return const ServerUnavailableFailure();
  }
  return ApiFailure(statusCode: status, code: 'UNKNOWN');
}
