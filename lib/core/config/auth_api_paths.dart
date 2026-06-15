/// Auth-related paths relative to [NetworkConfig.apiBaseUrl].
///
/// Change [refreshToken] if your backend uses a different route (e.g. `admin/refresh`).
abstract final class AuthApiPaths {
  AuthApiPaths._();

  static const login = 'admin/login';

  /// POST `/admin/logout` — body `{ "refreshToken": "<jwt>" }`.
  static const logout = 'admin/logout';

  /// POST `/refresh-token` — body `{ "refreshToken": "<jwt>" }`.
  static const refreshToken = 'refresh-token';
}
