import 'package:flutter/material.dart';
import 'package:ayah_lock/core/constants/app_colors.dart';
import 'package:ayah_lock/core/constants/app_typography.dart';
import 'package:ayah_lock/domain/entities/ayah.dart';
import 'package:ayah_lock/presentation/widgets/geometric_pattern.dart';

/// Widget for generating the ayah share image.
/// This widget is captured as a PNG and shared.
///
/// Design: Elegant card with Islamic geometric pattern,
/// gold accents, and elegant typography.
class AyahShareWidget extends StatelessWidget {
  const AyahShareWidget({
    super.key,
    required this.ayah,
  });

  final Ayah ayah;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1080, // Instagram-friendly 1080px width
      padding: const EdgeInsets.all(60),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.darkGreen,
            AppColors.emeraldGreen,
            AppColors.darkGreen,
          ],
        ),
      ),
      child: Stack(
        children: [
          // Background pattern
          Positioned.fill(
            child: GeometricPattern(
              color: AppColors.gold,
              opacity: 0.06,
              patternSize: 100,
            ),
          ),

          // Content
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top ornament
              _buildOrnament(),
              const SizedBox(height: 40),

              // Surah info
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: 0.4),
                  ),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  '${ayah.surahName}  ﴿${ayah.surahNumber}:${ayah.ayahNumber}﴾',
                  style: AppTypography.surahName(
                    color: AppColors.lightGold,
                  ).copyWith(fontSize: 20),
                ),
              ),
              const SizedBox(height: 50),

              // Arabic text
              Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  ayah.arabicText,
                  textAlign: TextAlign.center,
                  style: AppTypography.arabicLarge(
                    color: AppColors.warmWhite,
                  ).copyWith(fontSize: 38, height: 2.2),
                ),
              ),

              // Meaning
              if (ayah.shortMeaningTR != null) ...[
                const SizedBox(height: 40),
                _buildGoldDivider(),
                const SizedBox(height: 30),
                Text(
                  ayah.shortMeaningTR!,
                  textAlign: TextAlign.center,
                  style: AppTypography.meaningTurkish(
                    color: AppColors.softBeige.withValues(alpha: 0.8),
                  ).copyWith(fontSize: 18),
                ),
              ],

              const SizedBox(height: 50),

              // Bottom ornament
              _buildOrnament(),
              const SizedBox(height: 24),

              // App branding
              Text(
                'AyahLock',
                style: AppTypography.label(
                  color: AppColors.gold.withValues(alpha: 0.5),
                ).copyWith(fontSize: 14, letterSpacing: 3),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrnament() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _ornamentLine(true),
        const SizedBox(width: 12),
        Icon(
          Icons.diamond_outlined,
          size: 16,
          color: AppColors.gold.withValues(alpha: 0.5),
        ),
        const SizedBox(width: 12),
        _ornamentLine(false),
      ],
    );
  }

  Widget _ornamentLine(bool leftToRight) {
    return Container(
      width: 80,
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: leftToRight
              ? [Colors.transparent, AppColors.gold.withValues(alpha: 0.5)]
              : [AppColors.gold.withValues(alpha: 0.5), Colors.transparent],
        ),
      ),
    );
  }

  Widget _buildGoldDivider() {
    return Row(
      children: [
        const Spacer(),
        Container(
          width: 200,
          height: 0.5,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                AppColors.gold.withValues(alpha: 0.6),
                Colors.transparent,
              ],
            ),
          ),
        ),
        const Spacer(),
      ],
    );
  }
}
