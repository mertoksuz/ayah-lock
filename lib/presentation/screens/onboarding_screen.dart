import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ayah_lock/core/constants/app_colors.dart';
import 'package:ayah_lock/core/constants/app_typography.dart';
import 'package:ayah_lock/core/constants/app_strings.dart';
import 'package:ayah_lock/presentation/providers/settings_provider.dart';
import 'package:ayah_lock/presentation/screens/home_screen.dart';
import 'package:ayah_lock/presentation/widgets/geometric_pattern.dart';

/// Onboarding screen — shown on first launch.
///
/// 3-step flow:
/// 1. Welcome + value proposition
/// 2. Widget setup instructions (iOS / Android specific)
/// 3. Permission requests + get started
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  final _pages = const [
    _OnboardingPage(
      icon: Icons.auto_stories,
      title: AppStrings.onboardingTitle1,
      description: AppStrings.onboardingDesc1,
      emoji: '📖',
    ),
    _OnboardingPage(
      icon: Icons.widgets_outlined,
      title: AppStrings.onboardingTitle2,
      description: AppStrings.onboardingDesc2,
      emoji: '🔒',
    ),
    _OnboardingPage(
      icon: Icons.check_circle_outline,
      title: AppStrings.onboardingTitle3,
      description: AppStrings.onboardingDesc3,
      emoji: '✨',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background
          Container(
            decoration: const BoxDecoration(
              gradient: AppColors.primaryGradient,
            ),
          ),
          Positioned.fill(
            child: GeometricPattern(
              color: AppColors.gold,
              opacity: 0.04,
              patternSize: 80,
            ),
          ),

          // Content
          SafeArea(
            child: Column(
              children: [
                // Skip button
                Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: _currentPage < _pages.length - 1
                        ? TextButton(
                            onPressed: _completeOnboarding,
                            child: Text(
                              AppStrings.skip,
                              style: AppTypography.bodyMedium(
                                color: AppColors.lightGold,
                              ),
                            ),
                          )
                        : const SizedBox(height: 48),
                  ),
                ),

                // Pages
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _pages.length,
                    onPageChanged: (page) {
                      setState(() => _currentPage = page);
                    },
                    itemBuilder: (context, index) => _pages[index],
                  ),
                ),

                // Page indicators
                _buildPageIndicators(),
                const SizedBox(height: 24),

                // Next / Get Started button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_currentPage < _pages.length - 1) {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        } else {
                          _completeOnboarding();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.gold,
                        foregroundColor: AppColors.darkGreen,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        _currentPage < _pages.length - 1
                            ? AppStrings.next
                            : AppStrings.getStarted,
                        style: AppTypography.heading3(
                          color: AppColors.darkGreen,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageIndicators() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_pages.length, (index) {
        final isActive = index == _currentPage;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 28 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.gold
                : AppColors.gold.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }

  void _completeOnboarding() {
    ref.read(settingsProvider.notifier).setFirstLaunchComplete();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (route) => false,
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({
    required this.icon,
    required this.title,
    required this.description,
    required this.emoji,
  });

  final IconData icon;
  final String title;
  final String description;
  final String emoji;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Emoji with glow effect
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.gold.withValues(alpha: 0.15),
              boxShadow: [
                BoxShadow(
                  color: AppColors.gold.withValues(alpha: 0.1),
                  blurRadius: 40,
                  spreadRadius: 10,
                ),
              ],
            ),
            child: Center(
              child: Text(
                emoji,
                style: const TextStyle(fontSize: 48),
              ),
            ),
          ),
          const SizedBox(height: 40),

          // Title
          Text(
            title,
            style: AppTypography.heading1(color: AppColors.warmWhite),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),

          // Description
          Text(
            description,
            style: AppTypography.bodyLarge(
              color: AppColors.softBeige.withValues(alpha: 0.8),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
