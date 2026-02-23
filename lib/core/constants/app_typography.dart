import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ayah_lock/core/constants/app_colors.dart';

/// AyahLock Typography System
/// Arabic text uses Amiri / Scheherazade (bundled)
/// UI text uses Google Fonts Poppins / Inter
abstract final class AppTypography {
  // ─── Arabic Typography (Bundled Fonts) ───────────────────────

  static TextStyle arabicLarge({Color? color}) => TextStyle(
        fontFamily: 'Amiri',
        fontSize: 32,
        fontWeight: FontWeight.w400,
        height: 2.0,
        color: color ?? AppColors.textArabic,
        letterSpacing: 0,
      );

  static TextStyle arabicMedium({Color? color}) => TextStyle(
        fontFamily: 'Amiri',
        fontSize: 24,
        fontWeight: FontWeight.w400,
        height: 1.9,
        color: color ?? AppColors.textArabic,
      );

  static TextStyle arabicSmall({Color? color}) => TextStyle(
        fontFamily: 'Amiri',
        fontSize: 18,
        fontWeight: FontWeight.w400,
        height: 1.8,
        color: color ?? AppColors.textArabic,
      );

  static TextStyle arabicWidget({Color? color}) => TextStyle(
        fontFamily: 'Scheherazade',
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.7,
        color: color ?? AppColors.textArabic,
      );

  // ─── UI Typography (Google Fonts) ────────────────────────────

  static TextStyle heading1({Color? color}) => GoogleFonts.poppins(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: color ?? AppColors.textPrimary,
        height: 1.3,
      );

  static TextStyle heading2({Color? color}) => GoogleFonts.poppins(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.textPrimary,
        height: 1.3,
      );

  static TextStyle heading3({Color? color}) => GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.textPrimary,
        height: 1.4,
      );

  static TextStyle bodyLarge({Color? color}) => GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: color ?? AppColors.textPrimary,
        height: 1.5,
      );

  static TextStyle bodyMedium({Color? color}) => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: color ?? AppColors.textSecondary,
        height: 1.5,
      );

  static TextStyle bodySmall({Color? color}) => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: color ?? AppColors.textSecondary,
        height: 1.4,
      );

  static TextStyle label({Color? color}) => GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.emeraldGreen,
        letterSpacing: 0.5,
      );

  static TextStyle surahName({Color? color}) => GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: color ?? AppColors.gold,
        letterSpacing: 0.3,
      );

  static TextStyle caption({Color? color}) => GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: color ?? AppColors.textSecondary,
        letterSpacing: 0.3,
      );

  // ─── Meaning / Translation ───────────────────────────────────

  static TextStyle meaningTurkish({Color? color}) => GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        fontStyle: FontStyle.italic,
        color: color ?? AppColors.textSecondary,
        height: 1.6,
      );

  static TextStyle meaningEnglish({Color? color}) => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: color ?? AppColors.textSecondary,
        height: 1.5,
      );
}
