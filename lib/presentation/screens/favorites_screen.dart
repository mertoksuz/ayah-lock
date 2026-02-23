import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ayah_lock/core/constants/app_colors.dart';
import 'package:ayah_lock/core/constants/app_typography.dart';
import 'package:ayah_lock/core/constants/app_strings.dart';
import 'package:ayah_lock/presentation/providers/favorites_provider.dart';
import 'package:ayah_lock/presentation/widgets/ayah_card.dart';
import 'package:ayah_lock/presentation/widgets/gradient_background.dart';

/// Favorites screen — displays all user-favorited ayahs.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesState = ref.watch(favoritesProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GradientBackground(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Icon(
                    Icons.favorite,
                    color: isDark ? AppColors.lightGold : AppColors.gold,
                    size: 24,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    AppStrings.navFavorites,
                    style: AppTypography.heading2(
                      color: isDark
                          ? AppColors.textOnDark
                          : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: favoritesState.when(
                data: (favorites) {
                  if (favorites.isEmpty) {
                    return _buildEmptyState(isDark);
                  }
                  return ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 20),
                    itemCount: favorites.length,
                    itemBuilder: (context, index) {
                      return AyahCard(
                        ayah: favorites[index],
                        compact: true,
                      );
                    },
                  );
                },
                loading: () => Center(
                  child: CircularProgressIndicator(
                    color: isDark
                        ? AppColors.mintGreen
                        : AppColors.emeraldGreen,
                  ),
                ),
                error: (e, _) => Center(
                  child: Text(
                    AppStrings.errorGeneric,
                    style: AppTypography.bodyMedium(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.favorite_border,
            size: 64,
            color: (isDark ? AppColors.textOnDark : AppColors.textSecondary)
                .withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'Henüz favori ayetiniz yok',
            style: AppTypography.bodyLarge(
              color: isDark ? AppColors.textOnDark : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Beğendiğiniz ayetleri ♡ ile favorilerinize ekleyin',
            style: AppTypography.bodySmall(
              color: (isDark ? AppColors.textOnDark : AppColors.textSecondary)
                  .withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}
