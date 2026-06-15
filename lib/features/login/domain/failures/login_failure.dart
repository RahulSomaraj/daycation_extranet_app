/// Domain-level login error (message safe to show or map in UI).
class LoginFailure implements Exception {
  const LoginFailure(this.message);

  final String message;

  @override
  String toString() => message;
}
