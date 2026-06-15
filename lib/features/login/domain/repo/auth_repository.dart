import 'package:extranet_app/features/login/domain/entities/auth_user.dart';

/// Contract for authentication — implemented under `data/repo`.
abstract interface class AuthRepository {
  Future<AuthUser> login({
    required String username,
    required String password,
  });

  /// POST [AuthApiPaths.logout] with stored refresh token (best-effort).
  Future<void> logout();
}
