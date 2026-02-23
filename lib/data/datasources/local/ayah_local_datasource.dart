import 'dart:math';
import 'package:sqflite/sqflite.dart';
import 'package:ayah_lock/data/datasources/local/database_helper.dart';
import 'package:ayah_lock/data/models/ayah_model.dart';

/// Local data source for Ayah CRUD operations via SQLite.
class AyahLocalDatasource {
  AyahLocalDatasource._();
  static final AyahLocalDatasource instance = AyahLocalDatasource._();

  final _random = Random.secure();

  Future<Database> get _db => DatabaseHelper.instance.database;

  // ═══════════════════════════════════════════════════════════════
  //  AYAH QUERIES
  // ═══════════════════════════════════════════════════════════════

  /// Get a random ayah, excluding [excludeIds].
  ///
  /// Strategy:
  /// 1. Query total count minus excluded
  /// 2. Generate random offset
  /// 3. Fetch one row at that offset
  ///
  /// This is O(1) memory — no need to load all ayahs into memory.
  Future<AyahModel> getRandomAyah({List<int> excludeIds = const []}) async {
    final db = await _db;

    String whereClause = '';
    List<dynamic> whereArgs = [];

    if (excludeIds.isNotEmpty) {
      final placeholders = List.filled(excludeIds.length, '?').join(',');
      whereClause = 'WHERE id NOT IN ($placeholders)';
      whereArgs = excludeIds;
    }

    // Get count of available ayahs
    final countResult = await db.rawQuery(
      'SELECT COUNT(*) as cnt FROM ayahs $whereClause',
      whereArgs,
    );
    final count = Sqflite.firstIntValue(countResult) ?? 0;

    if (count == 0) {
      // Fallback: return any random ayah (shouldn't happen in normal use)
      final fallbackResult = await db.rawQuery(
        'SELECT * FROM ayahs ORDER BY RANDOM() LIMIT 1',
      );
      return AyahModel.fromMap(fallbackResult.first);
    }

    // Random offset within available range
    final offset = _random.nextInt(count);

    final result = await db.rawQuery(
      'SELECT * FROM ayahs $whereClause LIMIT 1 OFFSET ?',
      [...whereArgs, offset],
    );

    return AyahModel.fromMap(result.first);
  }

  /// Get an ayah by its global ID.
  Future<AyahModel?> getAyahById(int id) async {
    final db = await _db;
    final result = await db.query(
      'ayahs',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isEmpty) return null;
    return AyahModel.fromMap(result.first);
  }

  /// Get all ayahs for a surah.
  Future<List<AyahModel>> getAyahsBySurah(int surahNumber) async {
    final db = await _db;
    final result = await db.query(
      'ayahs',
      where: 'surah_number = ?',
      whereArgs: [surahNumber],
      orderBy: 'ayah_number ASC',
    );
    return result.map((row) => AyahModel.fromMap(row)).toList();
  }

  /// Get ayahs filtered by category.
  Future<List<AyahModel>> getAyahsByCategory(String category) async {
    final db = await _db;
    final result = await db.query(
      'ayahs',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'surah_number ASC, ayah_number ASC',
    );
    return result.map((row) => AyahModel.fromMap(row)).toList();
  }

  /// Full-text search across Arabic text and meanings.
  Future<List<AyahModel>> searchAyahs(String query) async {
    final db = await _db;
    final result = await db.rawQuery('''
      SELECT ayahs.* FROM ayahs
      INNER JOIN ayahs_fts ON ayahs.id = ayahs_fts.rowid
      WHERE ayahs_fts MATCH ?
      LIMIT 50
    ''', [query]);
    return result.map((row) => AyahModel.fromMap(row)).toList();
  }

  /// Get total ayah count.
  Future<int> getTotalCount() async {
    final db = await _db;
    final result = await db.rawQuery('SELECT COUNT(*) as cnt FROM ayahs');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Bulk insert ayahs (used during initial data load).
  Future<void> insertAllAyahs(List<AyahModel> ayahs) async {
    final db = await _db;
    final batch = db.batch();
    for (final ayah in ayahs) {
      batch.insert('ayahs', ayah.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  // ═══════════════════════════════════════════════════════════════
  //  FAVORITES
  // ═══════════════════════════════════════════════════════════════

  Future<List<int>> getFavoriteIds() async {
    final db = await _db;
    final result = await db.query(
      'favorites',
      columns: ['ayah_id'],
      orderBy: 'created_at DESC',
    );
    return result.map((row) => row['ayah_id'] as int).toList();
  }

  Future<List<AyahModel>> getFavoriteAyahs() async {
    final db = await _db;
    final result = await db.rawQuery('''
      SELECT ayahs.* FROM ayahs
      INNER JOIN favorites ON ayahs.id = favorites.ayah_id
      ORDER BY favorites.created_at DESC
    ''');
    return result.map((row) => AyahModel.fromMap(row)).toList();
  }

  Future<bool> isFavorite(int ayahId) async {
    final db = await _db;
    final result = await db.query(
      'favorites',
      where: 'ayah_id = ?',
      whereArgs: [ayahId],
    );
    return result.isNotEmpty;
  }

  Future<void> toggleFavorite(int ayahId) async {
    final db = await _db;
    final exists = await isFavorite(ayahId);

    if (exists) {
      await db.delete('favorites', where: 'ayah_id = ?', whereArgs: [ayahId]);
    } else {
      await db.insert('favorites', {'ayah_id': ayahId});
    }
  }

  // ═══════════════════════════════════════════════════════════════
  //  SHOWN HISTORY (Anti-Repetition)
  // ═══════════════════════════════════════════════════════════════

  Future<void> markAsShown(int ayahId) async {
    final db = await _db;
    await db.insert('shown_history', {'ayah_id': ayahId});

    // Prune old entries to keep table size bounded (keep last 200)
    await db.rawDelete('''
      DELETE FROM shown_history
      WHERE id NOT IN (
        SELECT id FROM shown_history ORDER BY id DESC LIMIT 200
      )
    ''');
  }

  Future<List<int>> getRecentlyShownIds({int limit = 50}) async {
    final db = await _db;
    final result = await db.query(
      'shown_history',
      columns: ['ayah_id'],
      orderBy: 'id DESC',
      limit: limit,
    );
    return result.map((row) => row['ayah_id'] as int).toList();
  }

  Future<void> clearHistory() async {
    final db = await _db;
    await db.delete('shown_history');
  }

  // ═══════════════════════════════════════════════════════════════
  //  SETTINGS
  // ═══════════════════════════════════════════════════════════════

  Future<void> setSetting(String key, String value) async {
    final db = await _db;
    await db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getSetting(String key) async {
    final db = await _db;
    final result = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: [key],
    );
    if (result.isEmpty) return null;
    return result.first['value'] as String;
  }
}
