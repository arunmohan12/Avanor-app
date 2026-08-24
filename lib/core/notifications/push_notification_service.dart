import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../storage/secure_storage.dart';
import 'device_token_api_service.dart';

final class PushNotificationService {
  PushNotificationService(
    this._messaging,
    this._deviceTokenApiService,
    this._secureStorage,
  );

  final FirebaseMessaging _messaging;
  final DeviceTokenApiService _deviceTokenApiService;
  final SecureStorage _secureStorage;

  Future<void>? _initializationFuture;
  StreamSubscription<String>? _tokenRefreshSubscription;
  bool _permissionGranted = false;

  Future<void> initialize() {
    return _initializationFuture ??= _initialize();
  }

  Future<void> _initialize() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    _permissionGranted =
        settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;

    _tokenRefreshSubscription = _messaging.onTokenRefresh.listen((token) async {
      try {
        await _registerToken(token);
      } catch (error, stackTrace) {
        debugPrint('Unable to refresh FCM token registration: $error');
        debugPrintStack(stackTrace: stackTrace);
      }
    });
  }

  Future<void> registerCurrentDevice() async {
    await initialize();

    if (!_permissionGranted) {
      return;
    }

    final token = await _messaging.getToken();

    if (token == null || token.isEmpty) {
      return;
    }

    await _registerToken(token);
  }

  Future<void> _registerToken(String fcmToken) async {
    final accessToken = await _secureStorage.readAccessToken();

    if (accessToken == null || accessToken.isEmpty) {
      return;
    }

    await _deviceTokenApiService.register(
      accessToken: accessToken,
      fcmToken: fcmToken,
      platform: _platform,
    );
  }

  Future<void> unregisterCurrentDevice() async {
    final accessToken = await _secureStorage.readAccessToken();
    final fcmToken = await _messaging.getToken();

    try {
      if (accessToken != null &&
          accessToken.isNotEmpty &&
          fcmToken != null &&
          fcmToken.isNotEmpty) {
        await _deviceTokenApiService.unregister(
          accessToken: accessToken,
          fcmToken: fcmToken,
        );
      }
    } finally {
      await _messaging.deleteToken();
    }
  }

  String get _platform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'android';

      case TargetPlatform.iOS:
        return 'ios';

      default:
        throw UnsupportedError(
          'Push notifications are not configured for this platform.',
        );
    }
  }

  Future<void> dispose() async {
    await _tokenRefreshSubscription?.cancel();
  }
}
