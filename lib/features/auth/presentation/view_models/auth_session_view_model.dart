import 'package:flutter/foundation.dart';

import '../../data/repositories/auth_repository.dart';

enum AuthStatus { checking, authenticated, unauthenticated }

class AuthSessionViewModel extends ChangeNotifier {
  AuthSessionViewModel(this._authRepository);

  final AuthRepository _authRepository;

  AuthStatus _status = AuthStatus.checking;

  AuthStatus get status => _status;

  bool get isAuthenticated => _status == AuthStatus.authenticated;

  Future<void> initialize() async {
    try {
      final isAuthenticated = await _authRepository.restoreSession();

      _status = isAuthenticated
          ? AuthStatus.authenticated
          : AuthStatus.unauthenticated;
    } catch (error, stackTrace) {
      debugPrint('Session validation failed: $error');
      debugPrintStack(stackTrace: stackTrace);

      final hasStoredToken = await _authRepository.hasStoredToken();

      _status = hasStoredToken
          ? AuthStatus.authenticated
          : AuthStatus.unauthenticated;
    }

    notifyListeners();
  }

  void markAuthenticated() {
    _status = AuthStatus.authenticated;
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      await _authRepository.logout();
    } catch (error, stackTrace) {
      debugPrint('Logout failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
    }
  }
}
