import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Central place for API host configuration loaded from `.env`.
abstract final class NetworkConfig {
  NetworkConfig._();

  static String get apiBaseUrl {
    final value = dotenv.env['API_BASE_URL'];
    if (value == null || value.trim().isEmpty) {
      throw StateError(
        'API_BASE_URL is not set. Copy .env.example to .env and add your value.',
      );
    }
    return value.trim();
  }
}
