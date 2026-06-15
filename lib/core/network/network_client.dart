abstract interface class NetworkClient {
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool skipAuthInterceptor = false,
  });

  Future<Map<String, dynamic>> post(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    bool skipAuthInterceptor = false,
  });
}

class NetworkException implements Exception {
  const NetworkException({
    required this.message,
    this.statusCode,
    this.data,
  });

  final String message;
  final int? statusCode;
  final Object? data;

  @override
  String toString() => message;
}
