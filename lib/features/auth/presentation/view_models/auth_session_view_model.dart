import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/notifications/push_notification_service.dart';
import '../../data/repositories/auth_repository.dart';

enum AuthStatus { checking, authenticated, unauthenticated }

class AuthSessionViewModel extends ChangeNotifier {
  AuthSessionViewModel(this._authRepository, this._pushNotificationService);

  final AuthRepository _authRepository;
  final PushNotificationService _pushNotificationService;

  AuthStatus _status = AuthStatus.checking;

  AuthStatus get status => _status;

  bool get isAuthenticated => _status == AuthStatus.authenticated;

  Future<void> initialize() async {
    try {
      final isAuthenticated = await _authRepository.restoreSession();

      _status = isAuthenticated
          ? AuthStatus.authenticated
          : AuthStatus.unauthenticated;

      if (isAuthenticated) {
        await _registerNotificationsSafely();
      }
    } catch (error, stackTrace) {
      debugPrint('Session validation failed: $error');
      debugPrintStack(stackTrace: stackTrace);

      final hasStoredToken = await _authRepository.hasStoredToken();

      _status = hasStoredToken
          ? AuthStatus.authenticated
          : AuthStatus.unauthenticated;

      if (hasStoredToken) {
        unawaited(_registerNotificationsSafely());
      }
    }

    notifyListeners();
  }

  void markAuthenticated() {
    _status = AuthStatus.authenticated;
    notifyListeners();

    unawaited(_registerNotificationsSafely());
  }

  Future<void> _registerNotificationsSafely() async {
    try {
      await _pushNotificationService.registerCurrentDevice();
    } catch (error, stackTrace) {
      debugPrint('Unable to register push notifications: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> logout() async {
    try {
      await _pushNotificationService.unregisterCurrentDevice();
    } catch (error, stackTrace) {
      debugPrint('Unable to unregister push notifications: $error');
      debugPrintStack(stackTrace: stackTrace);
    }

    try {
      await _authRepository.logout();
    } catch (error, stackTrace) {
      debugPrint('Unable to logout from server: $error');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
    }
  }
}
