import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:screenshot/screenshot.dart';
import 'package:ayah_lock/domain/entities/ayah.dart';

/// Service for sharing ayahs as beautifully designed images.
///
/// Generates a high-resolution image with:
/// - Elegant Islamic background
/// - Arabic text prominently displayed
/// - Turkish meaning
/// - Surah reference
/// - AyahLock watermark
class ShareService {
  ShareService._();
  static final ShareService instance = ShareService._();

  final ScreenshotController _screenshotController = ScreenshotController();

  ScreenshotController get screenshotController => _screenshotController;

  /// Share an ayah as text.
  Future<void> shareAsText(Ayah ayah) async {
    final text = StringBuffer();
    text.writeln(ayah.arabicText);
    text.writeln();
    if (ayah.shortMeaningTR != null) {
      text.writeln(ayah.shortMeaningTR);
      text.writeln();
    }
    text.writeln('— ${ayah.reference}');
    text.writeln();
    text.write('📱 AyahLock');

    await Share.share(text.toString());
  }

  /// Share an ayah as an image.
  /// The [captureWidget] should be a pre-built widget with the ayah card design.
  Future<void> shareAsImage(Uint8List imageBytes, Ayah ayah) async {
    try {
      if (kIsWeb) {
        // On web, fall back to text sharing (no file system access)
        await shareAsText(ayah);
        return;
      }

      // On mobile, use path_provider + dart:io dynamically
      // For now fall back to share_plus XFile.fromData
      await Share.shareXFiles(
        [XFile.fromData(imageBytes, name: 'ayah_${ayah.surahNumber}_${ayah.ayahNumber}.png', mimeType: 'image/png')],
        text: '${ayah.reference} — AyahLock',
      );
    } catch (e) {
      // Fallback to text sharing
      await shareAsText(ayah);
    }
  }

  /// Capture the share widget as a high-res PNG.
  Future<Uint8List?> captureWidget(Widget widget) async {
    try {
      return await _screenshotController.captureFromLongWidget(
        widget,
        pixelRatio: 3.0, // 3x for high resolution
        delay: const Duration(milliseconds: 100),
      );
    } catch (e) {
      return null;
    }
  }
}
