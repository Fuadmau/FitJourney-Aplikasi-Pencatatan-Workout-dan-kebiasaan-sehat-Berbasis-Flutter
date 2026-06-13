import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

    const androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    await _plugin.initialize(initSettings);
  }

  NotificationDetails get _details => const NotificationDetails(
    android: AndroidNotificationDetails(
      'fitjourney_channel',
      'FitJourney Reminder',
      channelDescription: 'Reminder workout dan habit harian',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    ),
    iOS: DarwinNotificationDetails(),
  );

  // ── Notifikasi langsung ──────────────────────────────────
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    try {
      await _plugin.show(id, title, body, _details);
    } catch (e) {
      debugPrint('showNotification error: $e');
    }
  }

  // ── Jadwal notifikasi harian ─────────────────────────────
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        _nextInstanceOf(hour, minute),
        _details,
        // ✅ inexact — tidak butuh permission SCHEDULE_EXACT_ALARM
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
        UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      debugPrint('scheduleDaily error (id=$id): $e');
      // ✅ tidak crash, login/register tetap lanjut
    }
  }

  tz.TZDateTime _nextInstanceOf(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled =
    tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  // ── Setup reminder default ───────────────────────────────
  Future<void> setupDefaultReminders() async {
    await scheduleDaily(
      id: 1,
      title: '💪 Workout Reminder',
      body: 'Jangan lupa latihan hari ini! Tetap semangat!',
      hour: 7,
      minute: 0,
    );
    await scheduleDaily(
      id: 2,
      title: '💧 Minum Air',
      body: 'Sudah minum air hari ini? Jaga hidrasi tubuhmu!',
      hour: 10,
      minute: 0,
    );
    await scheduleDaily(
      id: 3,
      title: '🌙 Recap Harian',
      body: 'Catat progress harianmu sebelum tidur!',
      hour: 21,
      minute: 0,
    );
  }

  Future<void> cancelAll() async => await _plugin.cancelAll();
  Future<void> cancel(int id) async => await _plugin.cancel(id);
}
