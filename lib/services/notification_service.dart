import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (details) async {
        // Handle notification tap
      },
    );
  }

  Future<void> scheduleWaterReminder() async {
    const androidDetails = AndroidNotificationDetails(
      'water_reminder',
      'Water Reminders',
      channelDescription: 'Reminds you to drink water throughout the day',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Schedule notification every 2 hours from 8 AM to 8 PM
    final now = DateTime.now();
    final startTime = DateTime(now.year, now.month, now.day, 8, 0);

    for (var i = 0; i < 7; i++) {
      final scheduledTime = startTime.add(Duration(hours: i * 2));
      if (scheduledTime.isAfter(now)) {
        await _notificationsPlugin.zonedSchedule(
          i,
          'Stay Hydrated!',
          'Time to drink some water 💧',
          tz.TZDateTime.from(scheduledTime, tz.local),
          notificationDetails,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      }
    }
  }

  Future<void> scheduleActivityReminder() async {
    const androidDetails = AndroidNotificationDetails(
      'activity_reminder',
      'Activity Reminders',
      channelDescription: 'Reminds you to stay active',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final now = DateTime.now();
    final scheduledTime = DateTime(now.year, now.month, now.day, 14, 0); // 2 PM

    if (scheduledTime.isAfter(now)) {
      await _notificationsPlugin.zonedSchedule(
        10,
        'Time to Move!',
        'Take a short walk to reach your daily step goal 🚶‍♂️',
        tz.TZDateTime.from(scheduledTime, tz.local),
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }

  Future<void> showGoalAchievedNotification(String goal) async {
    const androidDetails = AndroidNotificationDetails(
      'goal_achieved',
      'Goal Achievements',
      channelDescription: 'Notifications for achieved health goals',
      importance: Importance.max,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notificationsPlugin.show(
      20,
      'Goal Achieved! 🎉',
      'Congratulations! You\'ve reached your $goal goal!',
      notificationDetails,
    );
  }

  Future<void> cancelAllNotifications() async {
    await _notificationsPlugin.cancelAll();
  }
}
