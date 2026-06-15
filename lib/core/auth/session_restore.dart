import 'package:extranet_app/core/auth/auth_token_storage.dart';
import 'package:extranet_app/core/auth/jwt_expiry.dart';

/// Cold-start checks against persisted tokens (same rules as token refresh flow).
abstract final class SessionRestore {
  SessionRestore._();

  /// `true` if a non-expired refresh JWT exists — session can continue after restart.
  /// Clears storage when refresh exists but is already expired.
  static Future<bool> hasRecoverableSession(AuthTokenStorage storage) async {
    final refresh = await storage.readRefreshToken();
    if (refresh == null || refresh.isEmpty) {
      return false;
    }
    if (JwtExpiry.isExpired(refresh)) {
      await storage.clear();
      return false;
    }
    return true;
  }
}
