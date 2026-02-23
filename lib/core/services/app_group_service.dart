import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';
import 'package:ayah_lock/data/models/ayah_model.dart';
import 'package:ayah_lock/domain/entities/ayah.dart';

/// Service for communicating with iOS App Group shared container.
///
/// Architecture:
/// ┌─────────────────┐     App Group      ┌──────────────────┐
/// │  Flutter App     │ ──UserDefaults──▶  │  iOS Widget      │
/// │  (writes data)   │                    │  (reads data)    │
/// └─────────────────┘                    └──────────────────┘
///
/// The Flutter app writes the current ayah to App Group UserDefaults.
/// The iOS Lock Screen Widget reads from the same App Group.
/// This is the ONLY way to share data between app and widget on iOS.
///
/// App Group ID must match in:
/// 1. Runner.entitlements
/// 2. AyahLockWidget.entitlements
/// 3. This constant below
class AppGroupService {
  AppGroupService._();
  static final AppGroupService instance = AppGroupService._();

  /// App Group identifier — MUST match Xcode entitlements
  static const String appGroupId = 'group.com.ayahlock.shared';

  /// UserDefaults keys for widget data
  static const String _currentAyahKey = 'current_ayah';
  static const String _ayahListKey = 'ayah_list';
  static const String _widgetConfigKey = 'widget_config';
  static const String _lastUpdateKey = 'last_update';

  /// Platform channel for native iOS communication
  static const MethodChannel _channel = MethodChannel(
    'com.ayahlock/app_group',
  );

  /// Initialize home_widget with our app group.
  Future<void> initialize() async {
    await HomeWidget.setAppGroupId(appGroupId);
  }

  /// Write current ayah to App Group for widget to read.
  /// This is called every time a new random ayah is selected.
  Future<void> writeCurrentAyah(Ayah ayah) async {
    final model = AyahModel.fromEntity(ayah);

    // Write individual fields for easy widget access
    await HomeWidget.saveWidgetData<String>(
      'ayah_arabic',
      ayah.arabicText,
    );
    await HomeWidget.saveWidgetData<String>(
      'ayah_meaning_tr',
      ayah.shortMeaningTR ?? '',
    );
    await HomeWidget.saveWidgetData<String>(
      'surah_name',
      ayah.surahName,
    );
    await HomeWidget.saveWidgetData<int>(
      'surah_number',
      ayah.surahNumber,
    );
    await HomeWidget.saveWidgetData<int>(
      'ayah_number',
      ayah.ayahNumber,
    );

    // Also write compact JSON for complex widget layouts
    await HomeWidget.saveWidgetData<String>(
      _currentAyahKey,
      model.toWidgetJson(),
    );

    // Timestamp
    await HomeWidget.saveWidgetData<String>(
      _lastUpdateKey,
      DateTime.now().toIso8601String(),
    );

    // Request widget timeline reload
    await _requestWidgetUpdate();
  }

  /// Write a batch of ayahs for widget timeline pre-generation.
  /// iOS widgets can display multiple entries in a timeline.
  /// We pre-generate 10-20 ayahs so the widget can cycle through them.
  Future<void> writeAyahBatch(List<Ayah> ayahs) async {
    final jsonList = ayahs
        .map((a) => AyahModel.fromEntity(a).toWidgetJson())
        .toList();

    await HomeWidget.saveWidgetData<String>(
      _ayahListKey,
      jsonEncode(jsonList),
    );

    await _requestWidgetUpdate();
  }

  /// Write widget configuration (display mode, font size, etc.)
  Future<void> writeWidgetConfig({
    required bool showArabicOnly,
    required String fontSize, // 'small', 'medium', 'large'
  }) async {
    final config = jsonEncode({
      'arabic_only': showArabicOnly,
      'font_size': fontSize,
    });

    await HomeWidget.saveWidgetData<String>(_widgetConfigKey, config);
    await _requestWidgetUpdate();
  }

  /// Trigger iOS widget timeline reload.
  Future<void> _requestWidgetUpdate() async {
    if (Platform.isIOS) {
      // Update all widget kinds
      await HomeWidget.updateWidget(
        iOSName: 'AyahLockWidget',
        qualifiedAndroidName: 'com.ayahlock.AyahLockWidget',
      );
    }
  }

  /// Read the current ayah from App Group (for debugging / sync check).
  Future<String?> readCurrentAyah() async {
    return HomeWidget.getWidgetData<String>(_currentAyahKey);
  }
}
