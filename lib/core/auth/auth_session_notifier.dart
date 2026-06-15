import 'package:extranet_app/core/auth/auth_token_storage.dart';
import 'package:extranet_app/core/auth/session_restore.dart';
import 'package:flutter/foundation.dart';

/// Drives [GoRouter.refreshListenable] and redirect rules for auth vs public routes.
final class AuthSessionNotifier extends ChangeNotifier {
  bool _loggedIn = false;

  bool get loggedIn => _loggedIn;

  /// Reads secure storage before first frame (call from `main` after [AppDependencies.init]).
  Future<void> bootstrap(AuthTokenStorage storage) async {
    _loggedIn = await SessionRestore.hasRecoverableSession(storage);
    notifyListeners();
  }

  void markLoggedIn() {
    if (_loggedIn) return;
    _loggedIn = true;
    notifyListeners();
  }

  void markLoggedOut() {
    _loggedIn = false;
    notifyListeners();
  }
}
