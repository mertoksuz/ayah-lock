import 'dart:io';
import 'dart:ui' show Color;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:ayah_lock/domain/entities/ayah.dart';

/// Notification service for Android lock screen ayah display
/// and daily reminder notifications on both platforms.
///
/// Android Lock Screen Strategy:
/// - Uses a persistent (ongoing) notification that appears on the lock screen.
/// - Notification is styled with BigTextStyle to show Arabic + meaning.
/// - Updated each time the screen turns off (via BroadcastReceiver).
/// - Notification channel is configured for lock screen visibility.
///
/// Android 13+ (API 33) Notification Policy:
/// - Must request POST_NOTIFICATIONS permission at runtime.
/// - User must explicitly grant notification permission.
/// - We request this during onboarding flow.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  /// Notification channel IDs
  static const String lockScreenChannelId = 'ayah_lock_screen';
  static const String dailyReminderChannelId = 'ayah_daily_reminder';

  /// Notification IDs (fixed for update-in-place behavior)
  static const int lockScreenNotificationId = 1;
  static const int dailyReminderNotificationId = 2;

  bool _isInitialized = false;

  /// Initialize the notification plugin.
  Future<void> initialize() async {
    if (_isInitialized) return;

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Create Android notification channels
    if (Platform.isAndroid) {
      await _createNotificationChannels();
    }

    _isInitialized = true;
  }

  /// Create notification channels (Android 8.0+).
  Future<void> _createNotificationChannels() async {
    final androidPlugin =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin == null) return;

    // Lock Screen Ayah Channel
    await androidPlugin.createNotificationChannel(
      const AndroidNotificationChannel(
        lockScreenChannelId,
        'Kilit Ekranı Ayeti',
        description: 'Kilit ekranında gösterilen Kur\'an ayetleri',
        importance: Importance.low, // Low = no sound, but visible on lock screen
        enableVibration: false,
        playSound: false,
        showBadge: false,
        enableLights: false,
      ),
    );

    // Daily Reminder Channel
    await androidPlugin.createNotificationChannel(
      const AndroidNotificationChannel(
        dailyReminderChannelId,
        'Günlük Hatırlatıcı',
        description: 'Günlük ayet hatırlatıcı bildirimi',
        importance: Importance.defaultImportance,
        enableVibration: true,
        playSound: true,
      ),
    );
  }

  /// Request notification permission (Android 13+).
  Future<bool> requestPermission() async {
    if (Platform.isAndroid) {
      final status = await Permission.notification.request();
      return status.isGranted;
    }
    // iOS permission is handled separately
    return true;
  }

  /// Show / update the lock screen ayah notification (Android).
  ///
  /// This notification is:
  /// - Ongoing (cannot be swiped away)
  /// - Low priority (no sound/vibration)
  /// - Visible on lock screen
  /// - Uses BigTextStyle for Arabic text
  Future<void> showLockScreenAyah(Ayah ayah) async {
    if (!Platform.isAndroid) return;

    final androidDetails = AndroidNotificationDetails(
      lockScreenChannelId,
      'Kilit Ekranı Ayeti',
      channelDescription: 'Kilit ekranında Kur\'an ayeti',
      importance: Importance.low,
      priority: Priority.low,
      ongoing: true, // Cannot be dismissed
      autoCancel: false,
      showWhen: false,
      enableVibration: false,
      playSound: false,
      visibility: NotificationVisibility.public, // Visible on lock screen
      styleInformation: BigTextStyleInformation(
        ayah.arabicText,
        htmlFormatBigText: false,
        contentTitle: '${ayah.surahName} (${ayah.shortReference})',
        htmlFormatContentTitle: false,
        summaryText: ayah.shortMeaningTR ?? '',
        htmlFormatSummaryText: false,
      ),
      category: AndroidNotificationCategory.status,
      colorized: true,
      color: const Color(0xFF0F3D2E), // Emerald green
    );

    await _plugin.show(
      lockScreenNotificationId,
      '${ayah.surahName} (${ayah.shortReference})',
      ayah.arabicText,
      NotificationDetails(android: androidDetails),
    );
  }

  /// Show daily reminder notification.
  Future<void> showDailyReminder(Ayah ayah) async {
    final androidDetails = AndroidNotificationDetails(
      dailyReminderChannelId,
      'Günlük Hatırlatıcı',
      channelDescription: 'Günlük ayet hatırlatıcı',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      styleInformation: BigTextStyleInformation(
        '${ayah.arabicText}\n\n${ayah.shortMeaningTR ?? ""}',
        contentTitle: 'Günün Ayeti — ${ayah.surahName}',
      ),
      category: AndroidNotificationCategory.reminder,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: false,
      presentSound: true,
    );

    await _plugin.show(
      dailyReminderNotificationId,
      'Günün Ayeti — ${ayah.surahName}',
      ayah.shortMeaningTR ?? ayah.arabicText,
      NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      ),
    );
  }

  /// Cancel lock screen notification.
  Future<void> cancelLockScreenNotification() async {
    await _plugin.cancel(lockScreenNotificationId);
  }

  /// Handle notification tap — navigate to the ayah in the app.
  void _onNotificationTapped(NotificationResponse response) {
    // Navigation logic will be handled by a callback or stream
    // that the presentation layer listens to.
  }
}


