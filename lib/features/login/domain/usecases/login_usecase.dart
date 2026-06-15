import 'package:extranet_app/features/login/domain/entities/auth_user.dart';
import 'package:extranet_app/features/login/domain/repo/auth_repository.dart';

/// Application login use case (presentation depends on this, not on data).
class LoginUseCase {
  LoginUseCase(this._repository);

  final AuthRepository _repository;

  Future<AuthUser> call({
    required String username,
    required String password,
  }) {
    return _repository.login(username: username, password: password);
  }
}
