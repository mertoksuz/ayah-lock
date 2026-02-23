import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:ayah_lock/data/datasources/local/database_helper.dart';
import 'package:ayah_lock/data/datasources/ayah_asset_loader.dart';
import 'package:ayah_lock/core/services/notification_service.dart';

/// Centralized app initialization service.
///
/// Handles platform-aware startup:
/// - Mobile (iOS/Android): SQLite database + asset loading + notifications
/// - Web: Skips native services (uses in-memory data via providers)
class InitService {
  InitService._();

  static bool _initialized = false;
  static bool get isInitialized => _initialized;

  static Future<void> initialize() async {
    if (_initialized) return;

    if (!kIsWeb) {
      // ── Mobile initialization ──
      // Open SQLite database
      final db = DatabaseHelper.instance;
      await db.database;

      // Load bundled Quran ayahs into database on first launch
      await AyahAssetLoader.loadIfNeeded();

      // Initialize notification channels (Android)
      await NotificationService.instance.initialize();
    }
    // Web: No native init needed. Providers will handle mock/in-memory data.

    _initialized = true;
  }
}
