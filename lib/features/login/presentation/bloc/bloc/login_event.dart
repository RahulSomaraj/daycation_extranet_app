import 'package:meta/meta.dart';

@immutable
sealed class LoginEvent {}

class LoginSubmitted extends LoginEvent {
  LoginSubmitted({required this.username, required this.password});

  final String username;
  final String password;
}
