import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../storage/secure_storage.dart';
import 'device_token_api_service.dart';
import 'local_notification_service.dart';

final class PushNotificationService {
  PushNotificationService(
    this._messaging,
    this._deviceTokenApiService,
    this._secureStorage,
    this._localNotificationService,
  );

  final FirebaseMessaging _messaging;
  final DeviceTokenApiService _deviceTokenApiService;
  final SecureStorage _secureStorage;
  final LocalNotificationService _localNotificationService;

  final StreamController<int> _leadTapController =
      StreamController<int>.broadcast();

  Future<void>? _initializationFuture;

  StreamSubscription<String>? _tokenRefreshSubscription;
  StreamSubscription<RemoteMessage>? _foregroundMessageSubscription;
  StreamSubscription<RemoteMessage>? _messageOpenedSubscription;

  bool _permissionGranted = false;

  int? _pendingLeadId;

  Stream<int> get leadTapStream => _leadTapController.stream;

  int? takePendingLeadId() {
    final leadId = _pendingLeadId;
    _pendingLeadId = null;

    return leadId;
  }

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

    try {
      await _localNotificationService.initialize(onLeadTap: _emitLeadTap);
    } catch (error, stackTrace) {
      debugPrint('Unable to initialize local notifications: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
    _foregroundMessageSubscription = FirebaseMessaging.onMessage.listen((
      message,
    ) async {
      final notification = message.notification;
      final leadId = _extractLeadId(message);

      if (notification == null || leadId == null) {
        return;
      }

      await _localNotificationService.showLeadNotification(
        title: notification.title ?? 'New Lead Received',
        body: notification.body ?? 'A new enquiry has been received on Avanor.',
        leadId: leadId,
      );
    });

    _messageOpenedSubscription = FirebaseMessaging.onMessageOpenedApp.listen(
      _handleRemoteNotificationTap,
    );

    final initialMessage = await _messaging.getInitialMessage();

    if (initialMessage != null) {
      _handleRemoteNotificationTap(initialMessage);
    }

    _tokenRefreshSubscription = _messaging.onTokenRefresh.listen((token) async {
      try {
        await _registerToken(token);
      } catch (error, stackTrace) {
        debugPrint('Unable to refresh FCM token registration: $error');
        debugPrintStack(stackTrace: stackTrace);
      }
    });
  }

  void _handleRemoteNotificationTap(RemoteMessage message) {
    final leadId = _extractLeadId(message);

    if (leadId == null) {
      return;
    }

    _emitLeadTap(leadId);
  }

  int? _extractLeadId(RemoteMessage message) {
    if (message.data['type'] != 'lead') {
      return null;
    }

    return int.tryParse(message.data['lead_id']?.toString() ?? '');
  }

  void _emitLeadTap(int leadId) {
    if (_leadTapController.hasListener) {
      _leadTapController.add(leadId);
      return;
    }

    _pendingLeadId = leadId;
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
    await _foregroundMessageSubscription?.cancel();
    await _messageOpenedSubscription?.cancel();
    await _leadTapController.close();
  }
}
