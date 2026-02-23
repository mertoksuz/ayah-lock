import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// SQLite database singleton for AyahLock.
///
/// Tables:
///   - ayahs: Full Quran ayah data (6236 rows)
///   - favorites: User-favorited ayah IDs
///   - shown_history: Recently shown ayah IDs (anti-repetition)
///   - settings: Key-value settings store
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _database;
  static const String _dbName = 'ayah_lock.db';
  static const int _dbVersion = 1;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // ── Ayahs table ──
    await db.execute('''
      CREATE TABLE ayahs (
        id INTEGER PRIMARY KEY,
        surah_name TEXT NOT NULL,
        surah_number INTEGER NOT NULL,
        ayah_number INTEGER NOT NULL,
        arabic_text TEXT NOT NULL,
        transliteration TEXT,
        short_meaning_tr TEXT,
        short_meaning_en TEXT,
        category TEXT,
        juz_number INTEGER,
        hizb_number INTEGER,
        page_number INTEGER
      )
    ''');

    // ── Indexes for performance ──
    await db.execute(
      'CREATE INDEX idx_ayahs_surah ON ayahs(surah_number)',
    );
    await db.execute(
      'CREATE INDEX idx_ayahs_category ON ayahs(category)',
    );

    // ── Favorites table ──
    await db.execute('''
      CREATE TABLE favorites (
        ayah_id INTEGER PRIMARY KEY,
        created_at TEXT NOT NULL DEFAULT (datetime('now'))
      )
    ''');

    // ── Shown history table (ring buffer behavior) ──
    await db.execute('''
      CREATE TABLE shown_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ayah_id INTEGER NOT NULL,
        shown_at TEXT NOT NULL DEFAULT (datetime('now'))
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_history_shown_at ON shown_history(shown_at DESC)',
    );

    // ── Settings table ──
    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    // ── Full-text search for Arabic and meaning ──
    await db.execute('''
      CREATE VIRTUAL TABLE ayahs_fts USING fts5(
        arabic_text,
        short_meaning_tr,
        short_meaning_en,
        content='ayahs',
        content_rowid='id'
      )
    ''');

    // ── Trigger to keep FTS in sync ──
    await db.execute('''
      CREATE TRIGGER ayahs_ai AFTER INSERT ON ayahs BEGIN
        INSERT INTO ayahs_fts(rowid, arabic_text, short_meaning_tr, short_meaning_en)
        VALUES (new.id, new.arabic_text, new.short_meaning_tr, new.short_meaning_en);
      END
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Future migration logic goes here.
    // Use a switch-case waterfall pattern for sequential migrations.
  }

  /// Close the database connection.
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
