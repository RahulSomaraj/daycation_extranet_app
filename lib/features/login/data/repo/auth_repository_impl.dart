import 'package:extranet_app/core/auth/auth_token_storage.dart';
import 'package:extranet_app/core/config/auth_api_paths.dart';
import 'package:extranet_app/core/network/network_client.dart';
import 'package:extranet_app/features/login/data/models/login_api_response.dart';
import 'package:extranet_app/features/login/domain/entities/auth_user.dart';
import 'package:extranet_app/features/login/domain/failures/login_failure.dart';
import 'package:extranet_app/features/login/domain/repo/auth_repository.dart';

/// REST implementation of [AuthRepository].
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required NetworkClient networkClient,
    required AuthTokenStorage tokenStorage,
    required void Function() onSessionEstablished,
  })  : _networkClient = networkClient,
        _tokenStorage = tokenStorage,
        _onSessionEstablished = onSessionEstablished;

  final NetworkClient _networkClient;
  final AuthTokenStorage _tokenStorage;
  final void Function() _onSessionEstablished;

  @override
  Future<AuthUser> login({
    required String username,
    required String password,
  }) async {
    try {
      final body = await _networkClient.post(
        AuthApiPaths.login,
        data: <String, dynamic>{'username': username, 'password': password},
        skipAuthInterceptor: true,
      );

      final parsed = LoginApiResponse.fromJson(body);
      if (!parsed.status || parsed.data == null) {
        throw LoginFailure(
          parsed.message.isEmpty ? 'Login failed' : parsed.message,
        );
      }

      final user = parsed.data!.toEntity();
      await _tokenStorage.saveTokens(
        accessToken: user.accessToken,
        refreshToken: user.refreshToken,
      );
      _onSessionEstablished();
      return user;
    } on LoginFailure {
      rethrow;
    } on NetworkException catch (e) {
      throw LoginFailure(e.message);
    }
  }

  @override
  Future<void> logout() async {
    final refresh = await _tokenStorage.readRefreshToken();
    if (refresh == null || refresh.isEmpty) return;
    try {
      await _networkClient.post(
        AuthApiPaths.logout,
        data: <String, dynamic>{'refreshToken': refresh},
      );
    } on NetworkException {
      // Local sign-out still proceeds in [performAppLogout].
    }
  }
}
