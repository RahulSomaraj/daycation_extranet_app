import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Builds a reusable [Dio] instance for API calls (usable across apps / packages).
abstract final class DioFactory {
  DioFactory._();

  /// [baseUrl] should usually end with `/` so relative paths like `admin/login` resolve correctly.
  static Dio create({
    required String baseUrl,
    Map<String, dynamic>? defaultHeaders,
    Duration connectTimeout = const Duration(seconds: 30),
    Duration receiveTimeout = const Duration(seconds: 30),
    List<Interceptor>? extraInterceptors,
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: connectTimeout,
        receiveTimeout: receiveTimeout,
        headers: <String, dynamic>{
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          ...?defaultHeaders,
        },
      ),
    );

    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          error: true,
        ),
      );
    }

    if (extraInterceptors != null) {
      dio.interceptors.addAll(extraInterceptors);
    }

    return dio;
  }
}
