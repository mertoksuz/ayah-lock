import 'package:flutter/material.dart';

/// AyahLock Design System Colors
/// Modern minimal Islamic theme — Emerald green with gold accents
abstract final class AppColors {
  // ─── Primary Palette ─────────────────────────────────────────
  static const Color emeraldGreen = Color(0xFF0F3D2E);
  static const Color darkGreen = Color(0xFF0B2E22);
  static const Color forestGreen = Color(0xFF1A5C44);
  static const Color mintGreen = Color(0xFF2D8B6E);

  // ─── Accent ──────────────────────────────────────────────────
  static const Color gold = Color(0xFFC8A951);
  static const Color lightGold = Color(0xFFE5D5A0);
  static const Color warmGold = Color(0xFFD4AF37);

  // ─── Neutrals ────────────────────────────────────────────────
  static const Color softBeige = Color(0xFFF5F1E6);
  static const Color cream = Color(0xFFFAF8F0);
  static const Color warmWhite = Color(0xFFFFFDF7);
  static const Color parchment = Color(0xFFF0EBD8);

  // ─── Dark Mode ───────────────────────────────────────────────
  static const Color darkSurface = Color(0xFF0D1F17);
  static const Color darkCard = Color(0xFF142B21);
  static const Color darkElevated = Color(0xFF1A3A2C);

  // ─── Text Colors ─────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF6B6B6B);
  static const Color textArabic = Color(0xFF0F3D2E);
  static const Color textArabicDark = Color(0xFFE5D5A0);
  static const Color textOnDark = Color(0xFFF5F1E6);

  // ─── Semantic ────────────────────────────────────────────────
  static const Color error = Color(0xFFB3261E);
  static const Color success = Color(0xFF2D8B6E);
  static const Color info = Color(0xFF1976D2);

  // ─── Gradients ───────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [emeraldGreen, darkGreen],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [gold, warmGold],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [cream, softBeige],
  );

  static const LinearGradient darkCardGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [darkCard, darkSurface],
  );
}
