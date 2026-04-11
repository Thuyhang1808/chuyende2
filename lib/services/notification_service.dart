import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/diary_entry.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    if (kIsWeb) return; // Không hỗ trợ trên Web

    tz_data.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(settings);
  }

  Future<void> scheduleReminder(DiaryEntry entry) async {
    if (kIsWeb) return; // Không hỗ trợ trên Web
    if (!entry.reminder || entry.reminderInterval == null) return;

    final reminderDate = _getReminderDate(entry.date, entry.reminderInterval!);
    if (reminderDate.isBefore(DateTime.now())) return;

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'diary_reminders',
        'Nhắc nhở nhật ký',
        channelDescription: 'Nhắc bạn về kỷ niệm trong nhật ký',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: DarwinNotificationDetails(),
    );

    await _plugin.zonedSchedule(
      entry.id ?? DateTime.now().millisecondsSinceEpoch,
      '📔 Kỷ niệm hôm nay!',
      entry.title,
      tz.TZDateTime.from(reminderDate, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelReminder(int id) async {
    if (kIsWeb) return;
    await _plugin.cancel(id);
  }

  DateTime _getReminderDate(DateTime baseDate, String interval) {
    switch (interval) {
      case '3_months':
        return baseDate.add(const Duration(days: 90));
      case '1_year':
        return DateTime(baseDate.year + 1, baseDate.month, baseDate.day);
      case '10_years':
        return DateTime(baseDate.year + 10, baseDate.month, baseDate.day);
      default:
        return baseDate.add(const Duration(days: 90));
    }
  }
}
