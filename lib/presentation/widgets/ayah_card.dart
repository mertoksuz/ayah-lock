import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ayah_lock/core/constants/app_colors.dart';
import 'package:ayah_lock/core/constants/app_typography.dart';
import 'package:ayah_lock/domain/entities/ayah.dart';
import 'package:ayah_lock/presentation/providers/favorites_provider.dart';
import 'package:ayah_lock/presentation/widgets/geometric_pattern.dart';
import 'package:ayah_lock/presentation/widgets/surah_info_chip.dart';

/// Main ayah display card — elegant Islamic design.
///
/// Layout:
/// ┌────────────────────────────────────┐
/// │  ┌─ Geometric Pattern BG ────────┐ │
/// │  │                               │ │
/// │  │   ﷽                          │ │
/// │  │                               │ │
/// │  │  ┌── Surah Info Chip ───────┐ │ │
/// │  │  │ البقرة  2:255            │ │ │
/// │  │  └──────────────────────────┘ │ │
/// │  │                               │ │
/// │  │  Arabic Ayah Text (centered)  │ │
/// │  │  بِسْمِ ٱللَّٰهِ ٱلرَّحْمَٰنِ│ │
/// │  │                               │ │
/// │  │  ── Gold Divider ──           │ │
/// │  │                               │ │
/// │  │  Turkish Meaning (italic)     │ │
/// │  │                               │ │
/// │  │  [♡ Fav] [↗ Share]           │ │
/// │  └───────────────────────────────┘ │
/// └────────────────────────────────────┘
class AyahCard extends ConsumerWidget {
  const AyahCard({
    super.key,
    required this.ayah,
    this.showMeaning = true,
    this.showActions = true,
    this.onShare,
    this.compact = false,
  });

  final Ayah ayah;
  final bool showMeaning;
  final bool showActions;
  final VoidCallback? onShare;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isFav = ref.watch(isFavoriteProvider(ayah.id));

    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 16,
        vertical: compact ? 4 : 8,
      ),
      decoration: BoxDecoration(
        gradient: isDark
            ? AppColors.darkCardGradient
            : AppColors.cardGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : AppColors.emeraldGreen)
                .withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(
          color: isDark
              ? AppColors.gold.withValues(alpha: 0.15)
              : AppColors.gold.withValues(alpha: 0.2),
          width: 0.5,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Background pattern
            Positioned.fill(
              child: GeometricPattern(
                color: isDark ? AppColors.mintGreen : AppColors.gold,
                opacity: isDark ? 0.02 : 0.03,
                patternSize: 80,
              ),
            ),
            // Content
            Padding(
              padding: EdgeInsets.all(compact ? 16 : 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Surah info chip
                  SurahInfoChip(
                    surahName: ayah.surahName,
                    surahNumber: ayah.surahNumber,
                    ayahNumber: ayah.ayahNumber,
                    compact: compact,
                  ),
                  SizedBox(height: compact ? 16 : 24),

                  // Arabic text
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(
                      ayah.arabicText,
                      textAlign: TextAlign.center,
                      style: compact
                          ? AppTypography.arabicSmall(
                              color: isDark
                                  ? AppColors.textArabicDark
                                  : AppColors.textArabic,
                            )
                          : AppTypography.arabicLarge(
                              color: isDark
                                  ? AppColors.textArabicDark
                                  : AppColors.textArabic,
                            ),
                    ),
                  ),

                  // Turkish meaning
                  if (showMeaning &&
                      ayah.shortMeaningTR != null &&
                      ayah.shortMeaningTR!.isNotEmpty) ...[
                    SizedBox(height: compact ? 12 : 20),

                    // Gold divider
                    _buildGoldDivider(isDark),

                    SizedBox(height: compact ? 12 : 16),

                    Text(
                      ayah.shortMeaningTR!,
                      textAlign: TextAlign.center,
                      style: compact
                          ? AppTypography.bodySmall(
                              color: isDark
                                  ? AppColors.textOnDark
                                      .withValues(alpha: 0.7)
                                  : AppColors.textSecondary,
                            )
                          : AppTypography.meaningTurkish(
                              color: isDark
                                  ? AppColors.textOnDark
                                      .withValues(alpha: 0.8)
                                  : AppColors.textSecondary,
                            ),
                    ),
                  ],

                  // Action buttons
                  if (showActions && !compact) ...[
                    const SizedBox(height: 20),
                    _buildActionRow(context, ref, isDark, isFav),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoldDivider(bool isDark) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 0.5,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  (isDark ? AppColors.gold : AppColors.lightGold)
                      .withValues(alpha: 0.6),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Icon(
            Icons.diamond_outlined,
            size: 12,
            color: AppColors.gold.withValues(alpha: 0.6),
          ),
        ),
        Expanded(
          child: Container(
            height: 0.5,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  (isDark ? AppColors.gold : AppColors.lightGold)
                      .withValues(alpha: 0.6),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionRow(
    BuildContext context,
    WidgetRef ref,
    bool isDark,
    bool isFav,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Favorite button
        _ActionButton(
          icon: isFav ? Icons.favorite : Icons.favorite_border,
          label: isFav ? 'Favorilerde' : 'Favori',
          color: isFav
              ? AppColors.error
              : (isDark ? AppColors.textOnDark : AppColors.textSecondary),
          onTap: () {
            ref.read(favoritesProvider.notifier).toggle(ayah.id);
          },
        ),
        const SizedBox(width: 24),

        // Share button
        _ActionButton(
          icon: Icons.share_outlined,
          label: 'Paylaş',
          color: isDark ? AppColors.textOnDark : AppColors.textSecondary,
          onTap: onShare,
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTypography.caption(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
