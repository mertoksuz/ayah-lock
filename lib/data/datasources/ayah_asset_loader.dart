import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:ayah_lock/data/datasources/local/ayah_local_datasource.dart';
import 'package:ayah_lock/data/models/ayah_model.dart';

/// Loads bundled Quran ayah data from assets/data/quran_ayahs.json
/// into the local SQLite database on first app launch.
///
/// Performance strategy:
/// - Check if data is already loaded (via settings flag).
/// - If not, parse JSON and bulk-insert in a single transaction.
/// - 6236 ayahs ≈ 2-3MB JSON, parses in ~500ms on modern devices.
/// - Uses batch insert for O(n) performance instead of O(n²).
class AyahAssetLoader {
  AyahAssetLoader._();

  static const String _assetPath = 'assets/data/quran_ayahs.json';
  static const String _dataLoadedKey = 'quran_data_loaded';
  static const String _dataVersionKey = 'quran_data_version';
  static const int _currentDataVersion = 1;

  /// Load Quran data from bundled JSON asset into SQLite.
  /// No-op if data is already loaded at the current version.
  static Future<void> loadIfNeeded() async {
    final datasource = AyahLocalDatasource.instance;

    // Check if data is already loaded
    final loadedVersion = await datasource.getSetting(_dataVersionKey);
    if (loadedVersion != null &&
        int.tryParse(loadedVersion) == _currentDataVersion) {
      return; // Data is up to date
    }

    // Load and parse JSON asset
    final jsonString = await rootBundle.loadString(_assetPath);
    final List<dynamic> jsonList = jsonDecode(jsonString) as List<dynamic>;

    // Convert to models
    final ayahs = jsonList
        .map((json) => AyahModel.fromJson(json as Map<String, dynamic>))
        .toList();

    // Bulk insert into database
    await datasource.insertAllAyahs(ayahs);

    // Mark as loaded
    await datasource.setSetting(
      _dataVersionKey,
      _currentDataVersion.toString(),
    );
    await datasource.setSetting(_dataLoadedKey, 'true');
  }

  /// Force reload data (useful for data updates via app update).
  static Future<void> forceReload() async {
    final datasource = AyahLocalDatasource.instance;
    await datasource.setSetting(_dataVersionKey, '0');
    await loadIfNeeded();
  }
}
