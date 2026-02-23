import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ayah_lock/core/constants/app_colors.dart';
import 'package:ayah_lock/core/constants/app_typography.dart';
import 'package:ayah_lock/core/constants/app_strings.dart';
import 'package:ayah_lock/core/services/share_service.dart';
import 'package:ayah_lock/domain/entities/ayah.dart';
import 'package:ayah_lock/presentation/providers/ayah_provider.dart';
import 'package:ayah_lock/presentation/screens/favorites_screen.dart';
import 'package:ayah_lock/presentation/screens/categories_screen.dart';
import 'package:ayah_lock/presentation/screens/settings_screen.dart';
import 'package:ayah_lock/presentation/widgets/ayah_card.dart';
import 'package:ayah_lock/presentation/widgets/ayah_share_widget.dart';
import 'package:ayah_lock/presentation/widgets/gradient_background.dart';

/// Home screen — the main interface of AyahLock.
///
/// Displays the current random ayah in an elegant card format.
/// Users can:
/// - Tap to get a new random ayah
/// - Favorite the current ayah
/// - Share the ayah as text or image
/// - Navigate to favorites, categories, settings
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  final _screens = const [
    _HomeContent(),
    FavoritesScreen(),
    CategoriesScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          HapticFeedback.selectionClick();
          setState(() => _currentIndex = index);
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: AppStrings.navHome,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            activeIcon: Icon(Icons.favorite),
            label: AppStrings.navFavorites,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.category_outlined),
            activeIcon: Icon(Icons.category),
            label: AppStrings.navCategories,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            activeIcon: Icon(Icons.settings),
            label: AppStrings.navSettings,
          ),
        ],
      ),
    );
  }
}

class _HomeContent extends ConsumerWidget {
  const _HomeContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ayahState = ref.watch(ayahProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GradientBackground(
      child: SafeArea(
        child: Column(
          children: [
            // App bar area
            _buildAppBar(context, isDark),

            // Main content
            Expanded(
              child: ayahState.when(
                data: (ayah) => _buildAyahContent(context, ref, ayah),
                loading: () => _buildLoading(isDark),
                error: (e, _) => _buildError(context, ref, isDark),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          // Logo / App name
          Text(
            AppStrings.appName,
            style: AppTypography.heading2(
              color: isDark ? AppColors.lightGold : AppColors.emeraldGreen,
            ),
          ),
          const Spacer(),
          // Bismillah ornament
          Text(
            '﷽',
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 18,
              color: isDark ? AppColors.gold : AppColors.gold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAyahContent(
    BuildContext context,
    WidgetRef ref,
    Ayah ayah,
  ) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        children: [
          const SizedBox(height: 8),

          // Section label
          Text(
            AppStrings.todaysAyah,
            style: AppTypography.label(),
          ),
          const SizedBox(height: 16),

          // Main ayah card
          AyahCard(
            ayah: ayah,
            onShare: () => _shareAyah(context, ayah),
          ),
          const SizedBox(height: 24),

          // New ayah button
          _buildNewAyahButton(context, ref),
        ],
      ),
    );
  }

  Widget _buildNewAyahButton(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: SizedBox(
        width: double.infinity,
        height: 54,
        child: ElevatedButton.icon(
          onPressed: () {
            HapticFeedback.mediumImpact();
            ref.read(ayahProvider.notifier).loadNewAyah();
          },
          icon: const Icon(Icons.refresh_rounded, size: 20),
          label: Text(
            AppStrings.newAyah,
            style: AppTypography.bodyLarge(
              color: isDark ? AppColors.darkSurface : AppColors.warmWhite,
            ).copyWith(fontWeight: FontWeight.w600),
          ),
          style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoading(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: isDark ? AppColors.mintGreen : AppColors.emeraldGreen,
            strokeWidth: 2,
          ),
          const SizedBox(height: 16),
          Text(
            'Ayet yükleniyor...',
            style: AppTypography.bodyMedium(
              color: isDark ? AppColors.textOnDark : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, WidgetRef ref, bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 48,
            color: AppColors.error.withValues(alpha: 0.6),
          ),
          const SizedBox(height: 16),
          Text(
            AppStrings.errorLoadingAyah,
            style: AppTypography.bodyMedium(
              color: isDark ? AppColors.textOnDark : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              ref.read(ayahProvider.notifier).loadNewAyah();
            },
            child: const Text('Tekrar Dene'),
          ),
        ],
      ),
    );
  }

  Future<void> _shareAyah(BuildContext context, Ayah ayah) async {
    // Try to share as image first, fallback to text
    final shareWidget = AyahShareWidget(ayah: ayah);
    final imageBytes =
        await ShareService.instance.captureWidget(shareWidget);

    if (imageBytes != null) {
      await ShareService.instance.shareAsImage(imageBytes, ayah);
    } else {
      await ShareService.instance.shareAsText(ayah);
    }
  }
}
