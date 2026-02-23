import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ayah_lock/core/constants/app_colors.dart';
import 'package:ayah_lock/core/constants/app_typography.dart';
import 'package:ayah_lock/core/constants/app_strings.dart';
import 'package:ayah_lock/domain/entities/ayah_category.dart';
import 'package:ayah_lock/presentation/providers/ayah_provider.dart';
import 'package:ayah_lock/presentation/widgets/ayah_card.dart';
import 'package:ayah_lock/presentation/widgets/gradient_background.dart';

/// Categories screen — browse ayahs by topic.
/// All categories are free and accessible.
class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  AyahCategory? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GradientBackground(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                AppStrings.navCategories,
                style: AppTypography.heading2(
                  color:
                      isDark ? AppColors.textOnDark : AppColors.textPrimary,
                ),
              ),
            ),

            // Category chips
            SizedBox(
              height: 48,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: AyahCategory.values.length,
                itemBuilder: (context, index) {
                  final category = AyahCategory.values[index];
                  final isSelected = _selectedCategory == category;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      selected: isSelected,
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(category.emoji),
                          const SizedBox(width: 4),
                          Text(category.nameTR),
                        ],
                      ),
                      onSelected: (selected) {
                              setState(() {
                                _selectedCategory =
                                    selected ? category : null;
                              });
                            },
                      selectedColor: isDark
                          ? AppColors.forestGreen
                          : AppColors.emeraldGreen.withValues(alpha: 0.15),
                      checkmarkColor: isDark
                          ? AppColors.lightGold
                          : AppColors.emeraldGreen,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // Ayah list for selected category
            Expanded(
              child: _selectedCategory == null
                  ? _buildNoSelection(isDark)
                  : _buildCategoryAyahs(isDark),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoSelection(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.touch_app_outlined,
            size: 48,
            color: (isDark ? AppColors.textOnDark : AppColors.textSecondary)
                .withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'Bir kategori seçin',
            style: AppTypography.bodyLarge(
              color: isDark ? AppColors.textOnDark : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryAyahs(bool isDark) {
    final ayahsAsync =
        ref.watch(ayahsByCategoryProvider(_selectedCategory!.name));

    return ayahsAsync.when(
      data: (ayahs) {
        if (ayahs.isEmpty) {
          return Center(
            child: Text(
              'Bu kategoride ayet bulunamadı',
              style: AppTypography.bodyMedium(
                color:
                    isDark ? AppColors.textOnDark : AppColors.textSecondary,
              ),
            ),
          );
        }
        return ListView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 20),
          itemCount: ayahs.length,
          itemBuilder: (context, index) {
            return AyahCard(
              ayah: ayahs[index],
              compact: true,
            );
          },
        );
      },
      loading: () => Center(
        child: CircularProgressIndicator(
          color: isDark ? AppColors.mintGreen : AppColors.emeraldGreen,
        ),
      ),
      error: (e, _) => Center(
        child: Text(
          AppStrings.errorGeneric,
          style: AppTypography.bodyMedium(),
        ),
      ),
    );
  }
}
