import 'package:dio/dio.dart';

/// Calls [onUpdateRequired] when any response carries `UPDATE_REQUIRED`.
class UpdateRequiredInterceptor extends Interceptor {
  /// Creates an [UpdateRequiredInterceptor].
  new({required this.onUpdateRequired});

  /// Told once per refused request.
  final void Function() onUpdateRequired;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.data case {'error': {'code': 'UPDATE_REQUIRED'}}) {
      onUpdateRequired();
    }
    handler.next(err);
  }
}
