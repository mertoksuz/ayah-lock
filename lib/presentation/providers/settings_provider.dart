import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App settings model.
class AppSettings {
  const AppSettings({
    this.isFirstLaunch = true,
    this.themeMode = ThemeMode.system,
    this.showArabicOnly = false,
    this.fontSizePreference = FontSizePreference.medium,
    this.dailyReminderEnabled = false,
    this.dailyReminderTime = const TimeOfDay(hour: 8, minute: 0),
    this.lockScreenNotificationEnabled = true,
    this.ramadanModeEnabled = false,
    this.widgetDisplayMode = WidgetDisplayMode.arabicAndMeaning,
  });

  final bool isFirstLaunch;
  final ThemeMode themeMode;
  final bool showArabicOnly;
  final FontSizePreference fontSizePreference;
  final bool dailyReminderEnabled;
  final TimeOfDay dailyReminderTime;
  final bool lockScreenNotificationEnabled;
  final bool ramadanModeEnabled;
  final WidgetDisplayMode widgetDisplayMode;

  AppSettings copyWith({
    bool? isFirstLaunch,
    ThemeMode? themeMode,
    bool? showArabicOnly,
    FontSizePreference? fontSizePreference,
    bool? dailyReminderEnabled,
    TimeOfDay? dailyReminderTime,
    bool? lockScreenNotificationEnabled,
    bool? ramadanModeEnabled,
    WidgetDisplayMode? widgetDisplayMode,
  }) {
    return AppSettings(
      isFirstLaunch: isFirstLaunch ?? this.isFirstLaunch,
      themeMode: themeMode ?? this.themeMode,
      showArabicOnly: showArabicOnly ?? this.showArabicOnly,
      fontSizePreference: fontSizePreference ?? this.fontSizePreference,
      dailyReminderEnabled:
          dailyReminderEnabled ?? this.dailyReminderEnabled,
      dailyReminderTime: dailyReminderTime ?? this.dailyReminderTime,
      lockScreenNotificationEnabled:
          lockScreenNotificationEnabled ?? this.lockScreenNotificationEnabled,
      ramadanModeEnabled: ramadanModeEnabled ?? this.ramadanModeEnabled,
      widgetDisplayMode: widgetDisplayMode ?? this.widgetDisplayMode,
    );
  }
}

enum FontSizePreference { small, medium, large }

enum WidgetDisplayMode { arabicOnly, arabicAndMeaning, meaningOnly }

// ═══════════════════════════════════════════════════════════════
//  SETTINGS NOTIFIER
// ═══════════════════════════════════════════════════════════════

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier() : super(const AppSettings()) {
    _loadSettings();
  }

  static const _prefix = 'settings_';

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    state = AppSettings(
      isFirstLaunch: prefs.getBool('${_prefix}first_launch') ?? true,
      themeMode: ThemeMode.values[
          prefs.getInt('${_prefix}theme_mode') ?? ThemeMode.system.index],
      showArabicOnly: prefs.getBool('${_prefix}arabic_only') ?? false,
      fontSizePreference: FontSizePreference.values[
          prefs.getInt('${_prefix}font_size') ??
              FontSizePreference.medium.index],
      dailyReminderEnabled:
          prefs.getBool('${_prefix}daily_reminder') ?? false,
      lockScreenNotificationEnabled:
          prefs.getBool('${_prefix}lock_notification') ?? true,
      ramadanModeEnabled:
          prefs.getBool('${_prefix}ramadan_mode') ?? false,
      widgetDisplayMode: WidgetDisplayMode.values[
          prefs.getInt('${_prefix}widget_mode') ??
              WidgetDisplayMode.arabicAndMeaning.index],
    );
  }

  Future<void> _save(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is bool) {
      await prefs.setBool('$_prefix$key', value);
    } else if (value is int) {
      await prefs.setInt('$_prefix$key', value);
    } else if (value is String) {
      await prefs.setString('$_prefix$key', value);
    }
  }

  Future<void> setFirstLaunchComplete() async {
    state = state.copyWith(isFirstLaunch: false);
    await _save('first_launch', false);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _save('theme_mode', mode.index);
  }

  Future<void> setArabicOnly(bool value) async {
    state = state.copyWith(showArabicOnly: value);
    await _save('arabic_only', value);
  }

  Future<void> setFontSize(FontSizePreference size) async {
    state = state.copyWith(fontSizePreference: size);
    await _save('font_size', size.index);
  }

  Future<void> setDailyReminder(bool enabled) async {
    state = state.copyWith(dailyReminderEnabled: enabled);
    await _save('daily_reminder', enabled);
  }

  Future<void> setLockScreenNotification(bool enabled) async {
    state = state.copyWith(lockScreenNotificationEnabled: enabled);
    await _save('lock_notification', enabled);
  }

  Future<void> setRamadanMode(bool enabled) async {
    state = state.copyWith(ramadanModeEnabled: enabled);
    await _save('ramadan_mode', enabled);
  }

  Future<void> setWidgetDisplayMode(WidgetDisplayMode mode) async {
    state = state.copyWith(widgetDisplayMode: mode);
    await _save('widget_mode', mode.index);
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier();
});
