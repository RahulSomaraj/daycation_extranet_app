import 'package:extranet_app/features/login/domain/entities/auth_user.dart';
import 'package:meta/meta.dart';

@immutable
sealed class LoginState {}

class LoginInitial extends LoginState {}

class LoginLoading extends LoginState {}

class LoginSuccess extends LoginState {
  LoginSuccess(this.user);

  final AuthUser user;
}

/// Presentational failure (message from domain / network).
class LoginSubmitFailed extends LoginState {
  LoginSubmitFailed(this.message);

  final String message;
}
