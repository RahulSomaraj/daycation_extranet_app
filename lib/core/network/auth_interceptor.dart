import 'package:dio/dio.dart';
import 'package:extranet_app/app/router/app_routes.dart';
import 'package:extranet_app/core/auth/auth_token_storage.dart';
import 'package:extranet_app/core/auth/jwt_expiry.dart';
import 'package:extranet_app/core/config/auth_api_paths.dart';
import 'package:extranet_app/core/network/network_extra_keys.dart';
import 'package:extranet_app/features/login/data/models/login_api_response.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Attaches access tokens, refreshes when access JWT expires or on 401, clears session
/// and navigates to [AppRoutes.login] when the refresh token is missing, expired, or invalid.
final class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required Dio dio,
    required AuthTokenStorage tokenStorage,
    required GlobalKey<NavigatorState> navigatorKey,
    required void Function() onSessionCleared,
  })  : _dio = dio,
        _tokenStorage = tokenStorage,
        _navigatorKey = navigatorKey,
        _onSessionCleared = onSessionCleared;

  final Dio _dio;
  final AuthTokenStorage _tokenStorage;
  final GlobalKey<NavigatorState> _navigatorKey;
  final void Function() _onSessionCleared;

  Future<bool>? _refreshFuture;

  bool _skipAuth(RequestOptions options) {
    return options.extra[NetworkExtraKeys.skipAuthInterceptor] == true;
  }

  void _goToLogin() {
    bool tryNavigate() {
      final ctx = _navigatorKey.currentContext;
      if (ctx != null && ctx.mounted) {
        ctx.go(AppRoutes.login);
        return true;
      }
      return false;
    }

    if (tryNavigate()) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (tryNavigate()) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        tryNavigate();
      });
    });
  }

  Future<void> _clearSessionAndLogin() async {
    await _tokenStorage.clear();
    _onSessionCleared();
    _goToLogin();
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_skipAuth(options)) {
      handler.next(options);
      return;
    }

    var access = await _tokenStorage.readAccessToken();
    if (access != null &&
        access.isNotEmpty &&
        JwtExpiry.isExpired(access)) {
      final refreshToken = await _tokenStorage.readRefreshToken();
      if (refreshToken == null ||
          refreshToken.isEmpty ||
          JwtExpiry.isExpired(refreshToken)) {
        await _clearSessionAndLogin();
        handler.reject(
          DioException(
            requestOptions: options,
            error: 'Session expired',
            type: DioExceptionType.cancel,
          ),
        );
        return;
      }

      final refreshed = await _refreshTokensSerialized(refreshToken);
      if (!refreshed) {
        await _clearSessionAndLogin();
        handler.reject(
          DioException(
            requestOptions: options,
            error: 'Session expired',
            type: DioExceptionType.cancel,
          ),
        );
        return;
      }

      access = await _tokenStorage.readAccessToken();
    }

    if (access != null && access.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $access';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final status = err.response?.statusCode;
    final request = err.requestOptions;

    if (status != 401 || _skipAuth(request)) {
      handler.next(err);
      return;
    }

    final refreshToken = await _tokenStorage.readRefreshToken();
    if (refreshToken == null ||
        refreshToken.isEmpty ||
        JwtExpiry.isExpired(refreshToken)) {
      await _clearSessionAndLogin();
      handler.next(err);
      return;
    }

    final refreshed = await _refreshTokensSerialized(refreshToken);
    if (!refreshed) {
      await _clearSessionAndLogin();
      handler.next(err);
      return;
    }

    try {
      final newAccess = await _tokenStorage.readAccessToken();
      if (newAccess == null || newAccess.isEmpty) {
        await _clearSessionAndLogin();
        handler.next(err);
        return;
      }

      final opts = request.copyWith(
        headers: Map<String, dynamic>.from(request.headers)
          ..['Authorization'] = 'Bearer $newAccess',
      );

      final response = await _dio.fetch(opts);
      handler.resolve(response);
    } catch (e) {
      await _clearSessionAndLogin();
      handler.next(err);
    }
  }

  /// Single in-flight refresh so concurrent 401s share one token rotation.
  Future<bool> _refreshTokensSerialized(String refreshToken) {
    if (_refreshFuture != null) {
      return _refreshFuture!;
    }
    _refreshFuture = _performRefresh(refreshToken).whenComplete(() {
      _refreshFuture = null;
    });
    return _refreshFuture!;
  }

  Future<bool> _performRefresh(String refreshToken) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        AuthApiPaths.refreshToken,
        data: <String, dynamic>{'refreshToken': refreshToken},
        options: Options(
          extra: <String, dynamic>{
            NetworkExtraKeys.skipAuthInterceptor: true,
          },
        ),
      );

      final body = response.data;
      if (body == null) return false;

      final parsed = LoginApiResponse.fromJson(body);
      final dto = parsed.data;
      if (!parsed.status || dto == null) return false;

      final entity = dto.toEntity();
      await _tokenStorage.saveTokens(
        accessToken: entity.accessToken,
        refreshToken: entity.refreshToken,
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}
