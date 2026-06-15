import 'package:dio/dio.dart';
import 'package:extranet_app/core/network/network_client.dart';
import 'package:extranet_app/core/network/network_extra_keys.dart';

class DioNetworkClient implements NetworkClient {
  DioNetworkClient({required Dio dio}) : _dio = dio;

  final Dio _dio;

  @override
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool skipAuthInterceptor = false,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: queryParameters,
        options: _options(skipAuthInterceptor),
      );
      return _requireBody(response.data);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  @override
  Future<Map<String, dynamic>> post(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    bool skipAuthInterceptor = false,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: _options(skipAuthInterceptor),
      );
      return _requireBody(response.data);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  Options? _options(bool skipAuthInterceptor) {
    if (!skipAuthInterceptor) return null;
    return Options(
      extra: const <String, dynamic>{
        NetworkExtraKeys.skipAuthInterceptor: true,
      },
    );
  }

  Map<String, dynamic> _requireBody(Map<String, dynamic>? body) {
    if (body == null) {
      throw const NetworkException(message: 'Empty response');
    }
    return body;
  }

  NetworkException _mapDioException(DioException e) {
    final data = e.response?.data;
    String message = e.message ?? 'Network error';

    if (data is Map<String, dynamic>) {
      final msg = data['message'];
      if (msg is String && msg.isNotEmpty) {
        message = msg;
      } else {
        final errors = data['errors'];
        if (errors is List && errors.isNotEmpty) {
          final first = errors.first;
          if (first is Map<String, dynamic>) {
            final err = first['message'];
            if (err is String && err.isNotEmpty) {
              message = err;
            }
          }
        }
      }
    }

    return NetworkException(
      message: message,
      statusCode: e.response?.statusCode,
      data: data,
    );
  }
}
