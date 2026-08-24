import 'package:flutter_local_notifications/flutter_local_notifications.dart';

final class LocalNotificationService {
  LocalNotificationService(this._notifications);

  final FlutterLocalNotificationsPlugin _notifications;

  static const String _channelId = 'new_leads';
  static const String _channelName = 'New Leads';
  static const String _channelDescription =
      'Notifications when a new lead is received.';

  Future<void> initialize({
    required void Function(int leadId) onLeadTap,
  }) async {
    const initializationSettings = InitializationSettings(
      android: AndroidInitializationSettings('ic_stat_avanor'),
    );

    await _notifications.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (response) {
        final leadId = int.tryParse(response.payload ?? '');

        if (leadId != null) {
          onLeadTap(leadId);
        }
      },
    );

    const channel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: _channelDescription,
      importance: Importance.max,
    );

    await _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  }

  Future<void> showLeadNotification({
    required String title,
    required String body,
    required int leadId,
  }) async {
    const notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.max,
        priority: Priority.high,
      ),
    );

    await _notifications.show(
      id: leadId,
      title: title,
      body: body,
      notificationDetails: notificationDetails,
      payload: leadId.toString(),
    );
  }
}
