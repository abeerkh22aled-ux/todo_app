
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as timezone_data;
import 'package:timezone/timezone.dart' as timezone;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    timezone_data.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const settings = InitializationSettings(
      android: androidSettings,
    );

    await _notifications.initialize(
      settings: settings,
    );

    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  static Future<void> scheduleNotification({
    required String id,
    required String title,
    required DateTime date,
  }) async {
    if (!date.isAfter(DateTime.now())) return;

    await _notifications.zonedSchedule(
      id: id.hashCode,
      title: 'تذكير بالمهمة',
      body: title,
      scheduledDate: timezone.TZDateTime.from(date, timezone.local),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'tasks_channel',
          'Task Reminders',
          channelDescription: 'Notifications for task reminders',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  static Future<void> cancelNotification(String id) async {
    await _notifications.cancel(
      id: id.hashCode,
    );
  }
}
