import 'dart:convert';
import 'package:ayah_lock/domain/entities/ayah.dart';

/// Data model for Ayah — handles JSON serialization / SQLite mapping.
/// Maps between domain entity and persistence formats.
class AyahModel {
  const AyahModel({
    required this.id,
    required this.surahName,
    required this.surahNumber,
    required this.ayahNumber,
    required this.arabicText,
    this.transliteration,
    this.shortMeaningTR,
    this.shortMeaningEN,
    this.category,
    this.juzNumber,
    this.hizbNumber,
    this.pageNumber,
  });

  final int id;
  final String surahName;
  final int surahNumber;
  final int ayahNumber;
  final String arabicText;
  final String? transliteration;
  final String? shortMeaningTR;
  final String? shortMeaningEN;
  final String? category;
  final int? juzNumber;
  final int? hizbNumber;
  final int? pageNumber;

  // ─── JSON Serialization ──────────────────────────────────────

  factory AyahModel.fromJson(Map<String, dynamic> json) {
    return AyahModel(
      id: json['id'] as int,
      surahName: json['surah_name'] as String,
      surahNumber: json['surah_number'] as int,
      ayahNumber: json['ayah_number'] as int,
      arabicText: json['arabic_text'] as String,
      transliteration: json['transliteration'] as String?,
      shortMeaningTR: json['short_meaning_tr'] as String?,
      shortMeaningEN: json['short_meaning_en'] as String?,
      category: json['category'] as String?,
      juzNumber: json['juz_number'] as int?,
      hizbNumber: json['hizb_number'] as int?,
      pageNumber: json['page_number'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'surah_name': surahName,
      'surah_number': surahNumber,
      'ayah_number': ayahNumber,
      'arabic_text': arabicText,
      'transliteration': transliteration,
      'short_meaning_tr': shortMeaningTR,
      'short_meaning_en': shortMeaningEN,
      'category': category,
      'juz_number': juzNumber,
      'hizb_number': hizbNumber,
      'page_number': pageNumber,
    };
  }

  // ─── SQLite Mapping ──────────────────────────────────────────

  factory AyahModel.fromMap(Map<String, dynamic> map) {
    return AyahModel(
      id: map['id'] as int,
      surahName: map['surah_name'] as String,
      surahNumber: map['surah_number'] as int,
      ayahNumber: map['ayah_number'] as int,
      arabicText: map['arabic_text'] as String,
      transliteration: map['transliteration'] as String?,
      shortMeaningTR: map['short_meaning_tr'] as String?,
      shortMeaningEN: map['short_meaning_en'] as String?,
      category: map['category'] as String?,
      juzNumber: map['juz_number'] as int?,
      hizbNumber: map['hizb_number'] as int?,
      pageNumber: map['page_number'] as int?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'surah_name': surahName,
      'surah_number': surahNumber,
      'ayah_number': ayahNumber,
      'arabic_text': arabicText,
      'transliteration': transliteration,
      'short_meaning_tr': shortMeaningTR,
      'short_meaning_en': shortMeaningEN,
      'category': category,
      'juz_number': juzNumber,
      'hizb_number': hizbNumber,
      'page_number': pageNumber,
    };
  }

  // ─── Domain Entity Conversion ────────────────────────────────

  Ayah toEntity({bool isFavorite = false}) {
    return Ayah(
      id: id,
      surahName: surahName,
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
      arabicText: arabicText,
      transliteration: transliteration,
      shortMeaningTR: shortMeaningTR,
      shortMeaningEN: shortMeaningEN,
      category: category,
      isFavorite: isFavorite,
      juzNumber: juzNumber,
      hizbNumber: hizbNumber,
      pageNumber: pageNumber,
    );
  }

  factory AyahModel.fromEntity(Ayah entity) {
    return AyahModel(
      id: entity.id,
      surahName: entity.surahName,
      surahNumber: entity.surahNumber,
      ayahNumber: entity.ayahNumber,
      arabicText: entity.arabicText,
      transliteration: entity.transliteration,
      shortMeaningTR: entity.shortMeaningTR,
      shortMeaningEN: entity.shortMeaningEN,
      category: entity.category,
      juzNumber: entity.juzNumber,
      hizbNumber: entity.hizbNumber,
      pageNumber: entity.pageNumber,
    );
  }

  // ─── App Group JSON (for iOS Widget) ─────────────────────────

  /// Compact JSON for App Group UserDefaults (iOS Lock Screen Widget).
  /// Keeps only fields needed by the widget to minimize storage.
  String toWidgetJson() {
    return jsonEncode({
      'id': id,
      'sn': surahName,
      's': surahNumber,
      'a': ayahNumber,
      'ar': arabicText,
      'tr': shortMeaningTR ?? '',
    });
  }

  factory AyahModel.fromWidgetJson(String json) {
    final map = jsonDecode(json) as Map<String, dynamic>;
    return AyahModel(
      id: map['id'] as int,
      surahName: map['sn'] as String,
      surahNumber: map['s'] as int,
      ayahNumber: map['a'] as int,
      arabicText: map['ar'] as String,
      shortMeaningTR: map['tr'] as String?,
    );
  }
}
