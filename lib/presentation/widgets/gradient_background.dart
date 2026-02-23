import 'package:flutter/material.dart';
import 'package:ayah_lock/core/constants/app_colors.dart';
import 'package:ayah_lock/presentation/widgets/geometric_pattern.dart';

/// Gradient background with optional geometric pattern overlay.
/// Used across all screens for consistent visual identity.
class GradientBackground extends StatelessWidget {
  const GradientBackground({
    super.key,
    required this.child,
    this.showPattern = true,
    this.gradient,
  });

  final Widget child;
  final bool showPattern;
  final LinearGradient? gradient;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        gradient: gradient ??
            (isDark
                ? AppColors.darkCardGradient
                : AppColors.cardGradient),
      ),
      child: Stack(
        children: [
          if (showPattern)
            Positioned.fill(
              child: GeometricPattern(
                color: isDark ? AppColors.mintGreen : AppColors.gold,
                opacity: isDark ? 0.03 : 0.04,
              ),
            ),
          child,
        ],
      ),
    );
  }
}
