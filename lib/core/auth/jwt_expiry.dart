import 'package:jwt_decoder/jwt_decoder.dart';

/// Client-side JWT expiry helpers (server remains authoritative).
abstract final class JwtExpiry {
  JwtExpiry._();

  /// Returns `true` if [token] looks like a JWT and its `exp` is in the past.
  /// Returns `false` if decoding fails (opaque tokens — caller may still try refresh).
  static bool isExpired(String token) {
    try {
      return JwtDecoder.isExpired(token);
    } catch (_) {
      return false;
    }
  }
}
