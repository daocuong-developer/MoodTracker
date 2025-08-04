import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationHelper {
  static final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(initSettings);
  }

  static Future<void> scheduleDailyReminder() async {
    try {
      // Kiểm tra quyền EXACT_ALARM (Android 12+)
      if (Platform.isAndroid) {
        final sdkInt = (await _plugin
            .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
            ?.getActiveNotifications()) ??
            [];

        if (sdkInt.isEmpty) {
          debugPrint('⚠️ Không thể lấy thông tin notification');
        }
      }

      const androidDetails = AndroidNotificationDetails(
        'daily_reminder_channel',
        'Nhắc ghi nhật ký',
        channelDescription: 'Nhắc bạn ghi lại cảm xúc mỗi ngày',
        importance: Importance.max,
        priority: Priority.high,
      );

      const notificationDetails = NotificationDetails(android: androidDetails);

      await _plugin.zonedSchedule(
        0,
        'Ghi nhật ký hôm nay chưa?',
        'Hãy dành vài phút để ghi lại cảm xúc của bạn 💖',
        _nextInstanceOf20PM(),
        notificationDetails,
        androidAllowWhileIdle: true,
        uiLocalNotificationDateInterpretation:
        UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      debugPrint('❌ Lỗi khi đặt nhắc nhở: $e');
    }
  }

  static tz.TZDateTime _nextInstanceOf20PM() {
    final now = tz.TZDateTime.now(tz.local);
    final scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, 20);
    return scheduled.isBefore(now)
        ? scheduled.add(const Duration(days: 1))
        : scheduled;
  }
}
