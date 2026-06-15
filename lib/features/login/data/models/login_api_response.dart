import 'package:extranet_app/features/login/domain/entities/auth_user.dart';

class LoginApiResponse {
  LoginApiResponse({
    required this.status,
    required this.statusCode,
    required this.message,
    this.data,
  });

  factory LoginApiResponse.fromJson(Map<String, dynamic> json) {
    return LoginApiResponse(
      status: json['status'] as bool? ?? false,
      statusCode: (json['statusCode'] as num?)?.toInt() ?? 0,
      message: json['message'] as String? ?? '',
      data: json['data'] != null
          ? LoginUserDataDto.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }

  final bool status;
  final int statusCode;
  final String message;
  final LoginUserDataDto? data;
}

class LoginUserDataDto {
  LoginUserDataDto({
    required this.id,
    required this.token,
    required this.refreshToken,
    required this.email,
    required this.name,
    required this.userType,
  });

  factory LoginUserDataDto.fromJson(Map<String, dynamic> json) {
    return LoginUserDataDto(
      id: (json['id'] as num).toInt(),
      token: json['token'] as String? ?? '',
      refreshToken: json['refreshToken'] as String? ?? '',
      email: json['email'] as String? ?? '',
      name: json['name'] as String? ?? '',
      userType: json['userType'] as String? ?? '',
    );
  }

  final int id;
  final String token;
  final String refreshToken;
  final String email;
  final String name;
  final String userType;

  AuthUser toEntity() {
    return AuthUser(
      id: id,
      accessToken: _stripBearerPrefix(token),
      refreshToken: refreshToken,
      email: email,
      name: name,
      userType: userType,
    );
  }

  static String _stripBearerPrefix(String value) {
    const prefix = 'Bearer ';
    if (value.startsWith(prefix)) {
      return value.substring(prefix.length);
    }
    return value;
  }
}
