import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ayah_lock/core/constants/app_colors.dart';
import 'package:ayah_lock/core/constants/app_typography.dart';
import 'package:ayah_lock/core/constants/app_strings.dart';
import 'package:ayah_lock/core/services/lock_screen_service.dart';
import 'package:ayah_lock/core/services/notification_service.dart';
import 'package:ayah_lock/presentation/providers/settings_provider.dart';
import 'package:ayah_lock/presentation/widgets/gradient_background.dart';

/// Settings screen — app configuration.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GradientBackground(
      child: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            // Header
            Text(
              AppStrings.settingsTitle,
              style: AppTypography.heading2(
                color: isDark ? AppColors.textOnDark : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 24),

            // ─── Appearance ─────────────────────────────────────
            _buildSectionTitle('Görünüm', isDark),
            const SizedBox(height: 8),
            _buildSettingsCard(
              isDark: isDark,
              children: [
                _buildThemeTile(context, settings, notifier, isDark),
                _buildDivider(isDark),
                _buildFontSizeTile(settings, notifier, isDark),
              ],
            ),
            const SizedBox(height: 20),

            // ─── Widget Configuration ──────────────────────────
            _buildSectionTitle(AppStrings.widgetConfig, isDark),
            const SizedBox(height: 8),
            _buildSettingsCard(
              isDark: isDark,
              children: [
                _buildWidgetModeTile(settings, notifier, isDark),
              ],
            ),
            const SizedBox(height: 20),

            // ─── Notifications ─────────────────────────────────
            _buildSectionTitle(AppStrings.notifications, isDark),
            const SizedBox(height: 8),
            _buildSettingsCard(
              isDark: isDark,
              children: [
                _buildSwitchTile(
                  title: AppStrings.dailyReminder,
                  subtitle: 'Her gün sabah ayet hatırlatıcısı',
                  icon: Icons.notifications_outlined,
                  value: settings.dailyReminderEnabled,
                  onChanged: (v) => notifier.setDailyReminder(v),
                  isDark: isDark,
                ),
                if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) ...[
                  _buildDivider(isDark),
                  _buildSwitchTile(
                    title: AppStrings.lockScreenNotification,
                    subtitle: 'Kilit ekranında ayet bildirimi',
                    icon: Icons.lock_outline,
                    value: settings.lockScreenNotificationEnabled,
                    onChanged: (v) async {
                      if (v) {
                        final granted = await NotificationService.instance
                            .requestPermission();
                        if (granted) {
                          await notifier.setLockScreenNotification(true);
                          await LockScreenService.instance.startListening();
                        }
                      } else {
                        await notifier.setLockScreenNotification(false);
                        await LockScreenService.instance.stopListening();
                      }
                    },
                    isDark: isDark,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 20),

            // ─── Special Modes ─────────────────────────────────
            _buildSectionTitle('Özel Modlar', isDark),
            const SizedBox(height: 8),
            _buildSettingsCard(
              isDark: isDark,
              children: [
                _buildSwitchTile(
                  title: AppStrings.ramadanMode,
                  subtitle: 'Ramazan ayına özel ayetler ve hatırlatıcılar',
                  icon: Icons.mosque_outlined,
                  value: settings.ramadanModeEnabled,
                  onChanged: (v) => notifier.setRamadanMode(v),
                  isDark: isDark,
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ─── About ─────────────────────────────────────────
            _buildSectionTitle('Hakkında', isDark),
            const SizedBox(height: 8),
            _buildSettingsCard(
              isDark: isDark,
              children: [
                ListTile(
                  leading: Icon(
                    Icons.info_outline,
                    color: isDark ? AppColors.mintGreen : AppColors.emeraldGreen,
                  ),
                  title: Text(
                    'Sürüm',
                    style: AppTypography.bodyLarge(
                      color: isDark ? AppColors.textOnDark : AppColors.textPrimary,
                    ),
                  ),
                  trailing: Text(
                    '1.0.0',
                    style: AppTypography.bodyMedium(),
                  ),
                ),

              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title.toUpperCase(),
        style: AppTypography.caption(
          color: isDark ? AppColors.gold : AppColors.emeraldGreen,
        ).copyWith(letterSpacing: 1.5, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _buildSettingsCard({
    required bool isDark,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.cream,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? AppColors.darkElevated
              : AppColors.parchment,
          width: 0.5,
        ),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildDivider(bool isDark) {
    return Divider(
      height: 1,
      indent: 56,
      color: isDark ? AppColors.darkElevated : AppColors.parchment,
    );
  }

  Widget _buildThemeTile(
    BuildContext context,
    AppSettings settings,
    SettingsNotifier notifier,
    bool isDark,
  ) {
    return ListTile(
      leading: Icon(
        isDark ? Icons.dark_mode : Icons.light_mode,
        color: isDark ? AppColors.mintGreen : AppColors.emeraldGreen,
      ),
      title: Text(
        AppStrings.darkMode,
        style: AppTypography.bodyLarge(
          color: isDark ? AppColors.textOnDark : AppColors.textPrimary,
        ),
      ),
      trailing: SegmentedButton<ThemeMode>(
        segments: const [
          ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode, size: 16)),
          ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.auto_mode, size: 16)),
          ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode, size: 16)),
        ],
        selected: {settings.themeMode},
        onSelectionChanged: (modes) {
          notifier.setThemeMode(modes.first);
        },
        style: ButtonStyle(
          visualDensity: VisualDensity.compact,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }

  Widget _buildFontSizeTile(
    AppSettings settings,
    SettingsNotifier notifier,
    bool isDark,
  ) {
    return ListTile(
      leading: Icon(
        Icons.text_fields,
        color: isDark ? AppColors.mintGreen : AppColors.emeraldGreen,
      ),
      title: Text(
        AppStrings.fontSize,
        style: AppTypography.bodyLarge(
          color: isDark ? AppColors.textOnDark : AppColors.textPrimary,
        ),
      ),
      trailing: SegmentedButton<FontSizePreference>(
        segments: const [
          ButtonSegment(value: FontSizePreference.small, label: Text('A', style: TextStyle(fontSize: 12))),
          ButtonSegment(value: FontSizePreference.medium, label: Text('A', style: TextStyle(fontSize: 16))),
          ButtonSegment(value: FontSizePreference.large, label: Text('A', style: TextStyle(fontSize: 20))),
        ],
        selected: {settings.fontSizePreference},
        onSelectionChanged: (sizes) {
          notifier.setFontSize(sizes.first);
        },
        style: ButtonStyle(
          visualDensity: VisualDensity.compact,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }

  Widget _buildWidgetModeTile(
    AppSettings settings,
    SettingsNotifier notifier,
    bool isDark,
  ) {
    return ListTile(
      leading: Icon(
        Icons.widgets_outlined,
        color: isDark ? AppColors.mintGreen : AppColors.emeraldGreen,
      ),
      title: Text(
        'Widget Görünümü',
        style: AppTypography.bodyLarge(
          color: isDark ? AppColors.textOnDark : AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        _widgetModeLabel(settings.widgetDisplayMode),
        style: AppTypography.bodySmall(),
      ),
      trailing: PopupMenuButton<WidgetDisplayMode>(
        onSelected: (mode) => notifier.setWidgetDisplayMode(mode),
        itemBuilder: (context) => [
          const PopupMenuItem(
            value: WidgetDisplayMode.arabicOnly,
            child: Text('Sadece Arapça'),
          ),
          const PopupMenuItem(
            value: WidgetDisplayMode.arabicAndMeaning,
            child: Text('Arapça + Meal'),
          ),
          const PopupMenuItem(
            value: WidgetDisplayMode.meaningOnly,
            child: Text('Sadece Meal'),
          ),
        ],
      ),
    );
  }

  String _widgetModeLabel(WidgetDisplayMode mode) {
    switch (mode) {
      case WidgetDisplayMode.arabicOnly:
        return AppStrings.showArabicOnly;
      case WidgetDisplayMode.arabicAndMeaning:
        return AppStrings.showArabicAndMeaning;
      case WidgetDisplayMode.meaningOnly:
        return 'Sadece Meal';
    }
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
    required bool isDark,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDark ? AppColors.mintGreen : AppColors.emeraldGreen,
      ),
      title: Text(
        title,
        style: AppTypography.bodyLarge(
          color: isDark ? AppColors.textOnDark : AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: AppTypography.bodySmall(
          color: isDark
              ? AppColors.textOnDark.withValues(alpha: 0.6)
              : AppColors.textSecondary,
        ),
      ),
      trailing: Switch.adaptive(
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}
