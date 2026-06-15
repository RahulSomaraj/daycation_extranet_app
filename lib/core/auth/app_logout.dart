import 'package:extranet_app/app/di/app_dependencies.dart';
import 'package:extranet_app/app/router/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Calls `POST /admin/logout` with the stored refresh token, then clears
/// tokens, updates session, and navigates to [AppRoutes.login].
Future<void> performAppLogout(BuildContext context) async {
  await AppDependencies.authRepository.logout();
  await AppDependencies.authTokenStorage.clear();
  AppDependencies.authSession.markLoggedOut();
  if (context.mounted) {
    context.go(AppRoutes.login);
  }
}
