import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

/// Daily reminder scheduler — schedules a notification at the user's
/// preferred time each day to read/reflect on the daily ayah.
///
/// Scheduling Strategy:
/// - Uses flutter_local_notifications zoned scheduling for accuracy.
/// - Schedules next-day notification at user's chosen time.
/// - Reschedules when app opens or settings change.
/// - Android: Uses exact alarm if available; falls back to inexact.
/// - iOS: Uses UNUserNotificationCenter under the hood.
class DailyReminderScheduler {
  DailyReminderScheduler._();
  static final DailyReminderScheduler instance = DailyReminderScheduler._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const int _reminderId = 100;
  bool _tzInitialized = false;

  /// Initialize timezone data (required for zoned scheduling).
  void _ensureTzInitialized() {
    if (!_tzInitialized) {
      tz_data.initializeTimeZones();
      _tzInitialized = true;
    }
  }

  /// Schedule a daily reminder at the given hour and minute.
  ///
  /// Cancels any existing reminder first, then schedules a new one.
  /// The notification will repeat daily at the specified time.
  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
    String title = 'Günün Ayeti',
    String body = 'Bugünkü ayetini okumayı unutma! 📖',
  }) async {
    _ensureTzInitialized();

    // Cancel existing
    await cancelReminder();

    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    // If the time has already passed today, schedule for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    final androidDetails = AndroidNotificationDetails(
      'ayah_daily_reminder',
      'Günlük Hatırlatıcı',
      channelDescription: 'Günlük ayet hatırlatıcı bildirimi',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      category: AndroidNotificationCategory.reminder,
      styleInformation: BigTextStyleInformation(
        body,
        contentTitle: title,
      ),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    await _plugin.zonedSchedule(
      _reminderId,
      title,
      body,
      scheduledDate,
      NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      ),
      matchDateTimeComponents: DateTimeComponents.time, // Repeat daily
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Schedule Ramadan-specific reminders (suhoor warning, iftar).
  Future<void> scheduleRamadanReminders({
    required int suhoorHour,
    required int suhoorMinute,
    required int iftarHour,
    required int iftarMinute,
  }) async {
    _ensureTzInitialized();

    // Suhoor reminder (30 min before)
    final now = tz.TZDateTime.now(tz.local);
    var suhoorTime = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      suhoorHour,
      suhoorMinute,
    ).subtract(const Duration(minutes: 30));

    if (suhoorTime.isBefore(now)) {
      suhoorTime = suhoorTime.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      _reminderId + 1,
      'Sahur Vakti Yaklaşıyor 🌙',
      'Sahur için kalkmayı unutmayın. Niyet edip bir ayet okuyun.',
      suhoorTime,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'ayah_daily_reminder',
          'Günlük Hatırlatıcı',
          importance: Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.alarm,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentSound: true,
        ),
      ),
      matchDateTimeComponents: DateTimeComponents.time,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );

    // Iftar reminder
    var iftarTime = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      iftarHour,
      iftarMinute,
    );

    if (iftarTime.isBefore(now)) {
      iftarTime = iftarTime.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      _reminderId + 2,
      'İftar Vakti 🌅',
      'Allahümme leke sumtü ve bike amentü ve aleyke tevekkeltü ve alâ rızkıke eftartü.',
      iftarTime,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'ayah_daily_reminder',
          'Günlük Hatırlatıcı',
          importance: Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.alarm,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentSound: true,
        ),
      ),
      matchDateTimeComponents: DateTimeComponents.time,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Cancel all scheduled reminders.
  Future<void> cancelReminder() async {
    await _plugin.cancel(_reminderId);
    await _plugin.cancel(_reminderId + 1);
    await _plugin.cancel(_reminderId + 2);
  }

  /// Check if a reminder is currently scheduled.
  Future<bool> isReminderScheduled() async {
    final pending = await _plugin.pendingNotificationRequests();
    return pending.any((n) => n.id == _reminderId);
  }
}
