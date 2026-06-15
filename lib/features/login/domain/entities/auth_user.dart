/// Signed-in user returned by the domain layer (no JSON details).
class AuthUser {
  const AuthUser({
    required this.id,
    required this.accessToken,
    required this.refreshToken,
    required this.email,
    required this.name,
    required this.userType,
  });

  final int id;
  /// JWT / bearer secret without the `Bearer ` prefix.
  final String accessToken;
  final String refreshToken;
  final String email;
  final String name;
  final String userType;

  String get authorizationHeaderValue => 'Bearer $accessToken';
}
