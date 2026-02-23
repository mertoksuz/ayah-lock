import 'package:flutter/material.dart';

/// Useful Dart/Flutter extensions for the AyahLock app.

extension StringExtensions on String {
  /// Truncate string to [maxLength] with ellipsis.
  String truncate(int maxLength) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength)}…';
  }

  /// Check if string contains Arabic characters.
  bool get isArabic => RegExp(r'[\u0600-\u06FF]').hasMatch(this);
}

extension ContextExtensions on BuildContext {
  /// Quick access to theme.
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => theme.colorScheme;
  TextTheme get textTheme => theme.textTheme;

  /// Screen dimensions.
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;

  /// Safe area padding.
  EdgeInsets get safePadding => MediaQuery.paddingOf(this);

  /// Is dark mode active?
  bool get isDarkMode => theme.brightness == Brightness.dark;
}

extension DateTimeExtensions on DateTime {
  /// Is this date during Ramadan? (approximate — real calculation
  /// requires Hijri calendar library, but this serves as a placeholder).
  /// In production, use a proper Islamic calendar library.
  bool get isApproximatelyRamadan {
    // This is a placeholder. Real implementation should use
    // a Hijri calendar package like `hijri` or `hijri_calendar`.
    return false;
  }
}
