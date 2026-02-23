import 'package:ayah_lock/domain/entities/ayah.dart';

/// Repository contract for Ayah data operations.
/// Follows the repository pattern — implementation in data layer.
abstract class AyahRepository {
  /// Get a random ayah that hasn't been shown recently.
  /// [excludeIds] — list of recently shown ayah IDs to avoid repetition.
  Future<Ayah> getRandomAyah({List<int> excludeIds = const []});

  /// Get a specific ayah by its global ID (1-6236).
  Future<Ayah> getAyahById(int id);

  /// Get all ayahs for a specific surah.
  Future<List<Ayah>> getAyahsBySurah(int surahNumber);

  /// Get ayahs filtered by category.
  Future<List<Ayah>> getAyahsByCategory(String category);

  /// Search ayahs by text (Arabic or meaning).
  Future<List<Ayah>> searchAyahs(String query);

  /// Get total number of ayahs in the database.
  Future<int> getTotalAyahCount();

  // ─── Favorites ─────────────────────────────────────────────

  /// Get all favorited ayahs.
  Future<List<Ayah>> getFavorites();

  /// Toggle favorite status for an ayah.
  Future<void> toggleFavorite(int ayahId);

  /// Check if a specific ayah is favorited.
  Future<bool> isFavorite(int ayahId);

  // ─── History / Tracking ────────────────────────────────────

  /// Record an ayah as shown (for anti-repetition).
  Future<void> markAsShown(int ayahId);

  /// Get list of recently shown ayah IDs.
  /// [limit] — how many recent IDs to return (default 50).
  Future<List<int>> getRecentlyShownIds({int limit = 50});

  /// Clear the shown history (useful for reset).
  Future<void> clearHistory();
}
