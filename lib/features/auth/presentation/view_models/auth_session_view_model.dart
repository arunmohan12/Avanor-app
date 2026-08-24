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
    final hasSession = await _authRepository.hasStoredSession();

    _status = hasSession
        ? AuthStatus.authenticated
        : AuthStatus.unauthenticated;

    notifyListeners();
  }

  void markAuthenticated() {
    _status = AuthStatus.authenticated;
    notifyListeners();
  }

  Future<void> logout() async {
    await _authRepository.logout();

    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}
