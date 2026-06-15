import 'package:extranet_app/app/di/app_dependencies.dart';
import 'package:extranet_app/app/router/app_routes.dart';
import 'package:extranet_app/features/QR_Scan/presentation/view/pass_selection_page.dart';
import 'package:extranet_app/features/QR_Scan/presentation/view/qr_scan_page.dart';
import 'package:extranet_app/features/login/presentation/view/login_page.dart';
import 'package:extranet_app/features/pass_allocation/presentation/view/pass_allocation_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Application navigation graph. Configure all top-level [GoRoute]s here.
abstract final class AppRouter {
  AppRouter._();

  /// Used by [AuthInterceptor] to send users to login when refresh fails.
  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>();

  static late final GoRouter router;

  /// Call after [AppDependencies.bootstrapSession] so [initialLocation] matches tokens.
  static void initRouter() {
    final loggedIn = AppDependencies.authSession.loggedIn;
    router = GoRouter(
      navigatorKey: rootNavigatorKey,
      refreshListenable: AppDependencies.authSession,
      initialLocation: loggedIn ? AppRoutes.qrScan : AppRoutes.login,
      redirect: _redirect,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.login,
          builder: (BuildContext context, GoRouterState state) {
            return const LoginPage();
          },
        ),
        GoRoute(
          path: AppRoutes.passAllocation,
          builder: (BuildContext context, GoRouterState state) {
            return const PassAllocationPage();
          },
        ),
        GoRoute(
          path: AppRoutes.qrScan,
          builder: (BuildContext context, GoRouterState state) {
            return const QrScanPage();
          },
        ),
        GoRoute(
          path: AppRoutes.passSelection,
          builder: (BuildContext context, GoRouterState state) {
            return const PassSelectionPage();
          },
        ),
      ],
    );
  }

  static String? _redirect(BuildContext context, GoRouterState state) {
    final loggedIn = AppDependencies.authSession.loggedIn;
    final onLogin = state.matchedLocation == AppRoutes.login;

    if (!loggedIn && !onLogin) {
      return AppRoutes.login;
    }
    if (loggedIn && onLogin) {
      return AppRoutes.qrScan;
    }
    return null;
  }
}
