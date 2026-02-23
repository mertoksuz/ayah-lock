import 'dart:io';
import 'package:flutter/services.dart';
import 'package:workmanager/workmanager.dart';
import 'package:ayah_lock/core/services/notification_service.dart';
import 'package:ayah_lock/data/repositories/ayah_repository_impl.dart';
import 'package:ayah_lock/domain/usecases/get_random_ayah.dart';

/// Service to manage lock screen behavior across platforms.
///
/// iOS: Uses WidgetKit timeline refresh (handled natively via App Group).
/// Android: Uses BroadcastReceiver for SCREEN_OFF + WorkManager for periodic refresh.
///
/// Android Lock Screen Architecture:
/// ┌──────────────┐   SCREEN_OFF    ┌─────────────────┐
/// │  System      │ ──broadcast──▶  │ ScreenState      │
/// │  (screen off)│                 │ Receiver         │
/// └──────────────┘                 └────────┬─────────┘
///                                           │
///                                           ▼
///                                  ┌─────────────────┐
///                                  │ Get Random Ayah  │
///                                  │ (from SQLite)    │
///                                  └────────┬─────────┘
///                                           │
///                                           ▼
///                                  ┌─────────────────┐
///                                  │ Update Lock      │
///                                  │ Screen Notif.    │
///                                  └─────────────────┘
class LockScreenService {
  LockScreenService._();
  static final LockScreenService instance = LockScreenService._();

  static const MethodChannel _channel = MethodChannel(
    'com.ayahlock/lock_screen',
  );

  /// WorkManager task names
  static const String periodicRefreshTask = 'ayah_periodic_refresh';
  static const String oneTimeRefreshTask = 'ayah_one_time_refresh';

  bool _isListening = false;

  /// Start listening for screen lock events (Android).
  /// On iOS, widget updates are handled by WidgetKit timeline.
  Future<void> startListening() async {
    if (_isListening) return;

    if (Platform.isAndroid) {
      // Register the screen state listener via platform channel
      _channel.setMethodCallHandler(_handleMethodCall);

      // Tell native side to start BroadcastReceiver
      await _channel.invokeMethod('startScreenStateListener');

      // Register WorkManager periodic task as backup
      await _registerPeriodicRefresh();
    }

    _isListening = true;
  }

  /// Stop listening for screen lock events.
  Future<void> stopListening() async {
    if (!_isListening) return;

    if (Platform.isAndroid) {
      await _channel.invokeMethod('stopScreenStateListener');
      await Workmanager().cancelByTag('ayah_refresh');
    }

    _isListening = false;
  }

  /// Handle method calls from native Android code.
  Future<dynamic> _handleMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'onScreenOff':
        await _onScreenLocked();
        return null;
      case 'onScreenOn':
        // Optional: could be used for analytics
        return null;
      default:
        throw MissingPluginException('Unknown method: ${call.method}');
    }
  }

  /// Called when the screen turns off — select new ayah and update notification.
  Future<void> _onScreenLocked() async {
    try {
      final repo = AyahRepositoryImpl();
      final useCase = GetRandomAyah(repo);
      final ayah = await useCase();

      // Update lock screen notification
      await NotificationService.instance.showLockScreenAyah(ayah);
    } catch (e) {
      // Silently fail — don't crash for a notification update
    }
  }

  /// Register a periodic WorkManager task as a backup refresh mechanism.
  /// This handles cases where the BroadcastReceiver might be killed.
  ///
  /// Strategy:
  /// - Runs every 15 minutes (minimum WorkManager interval).
  /// - Only updates if the last update was > 5 minutes ago.
  /// - Respects battery optimizations (uses ExistingWorkPolicy.keep).
  /// - Handles Doze mode via WorkManager's built-in Doze handling.
  Future<void> _registerPeriodicRefresh() async {
    await Workmanager().registerPeriodicTask(
      periodicRefreshTask,
      periodicRefreshTask,
      frequency: const Duration(minutes: 15),
      constraints: Constraints(
        networkType: NetworkType.not_required,
        requiresBatteryNotLow: false,
        requiresCharging: false,
        requiresStorageNotLow: false,
        requiresDeviceIdle: false,
      ),
      existingWorkPolicy: ExistingWorkPolicy.keep,
      tag: 'ayah_refresh',
      backoffPolicy: BackoffPolicy.linear,
      backoffPolicyDelay: const Duration(minutes: 10),
    );
  }
}

/// WorkManager callback dispatcher — must be a top-level function.
/// Called in main.dart during initialization.
@pragma('vm:entry-point')
void workManagerCallbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      final repo = AyahRepositoryImpl();
      final useCase = GetRandomAyah(repo);
      final ayah = await useCase();

      await NotificationService.instance.initialize();
      await NotificationService.instance.showLockScreenAyah(ayah);

      return true;
    } catch (e) {
      return false;
    }
  });
}
