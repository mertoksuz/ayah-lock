import 'package:flutter/material.dart';
import 'package:ayah_lock/core/constants/app_colors.dart';
import 'package:ayah_lock/core/constants/app_typography.dart';

/// Small chip displaying surah info: "البقرة 2:255"
class SurahInfoChip extends StatelessWidget {
  const SurahInfoChip({
    super.key,
    required this.surahName,
    required this.surahNumber,
    required this.ayahNumber,
    this.compact = false,
  });

  final String surahName;
  final int surahNumber;
  final int ayahNumber;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 14,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkElevated
            : AppColors.parchment,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? AppColors.gold.withValues(alpha: 0.3)
              : AppColors.gold.withValues(alpha: 0.4),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.auto_stories_outlined,
            size: compact ? 12 : 14,
            color: AppColors.gold,
          ),
          SizedBox(width: compact ? 4 : 6),
          Text(
            '$surahName  $surahNumber:$ayahNumber',
            style: compact
                ? AppTypography.caption(
                    color: isDark
                        ? AppColors.lightGold
                        : AppColors.emeraldGreen,
                  )
                : AppTypography.surahName(
                    color: isDark
                        ? AppColors.lightGold
                        : AppColors.emeraldGreen,
                  ),
          ),
        ],
      ),
    );
  }
}
