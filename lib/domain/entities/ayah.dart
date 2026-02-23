import 'package:equatable/equatable.dart';

/// Domain entity for a Quran Ayah.
/// This is a pure domain object with no framework dependencies.
class Ayah extends Equatable {
  const Ayah({
    required this.id,
    required this.surahName,
    required this.surahNumber,
    required this.ayahNumber,
    required this.arabicText,
    this.transliteration,
    this.shortMeaningTR,
    this.shortMeaningEN,
    this.category,
    this.isFavorite = false,
    this.juzNumber,
    this.hizbNumber,
    this.pageNumber,
  });

  /// Unique ID (1-based, sequential across entire Quran)
  final int id;

  /// Surah name in Arabic (e.g. "الفاتحة")
  final String surahName;

  /// Surah number (1-114)
  final int surahNumber;

  /// Ayah number within the surah
  final int ayahNumber;

  /// Arabic text of the ayah
  final String arabicText;

  /// Latin transliteration (optional)
  final String? transliteration;

  /// Short Turkish meaning / meal
  final String? shortMeaningTR;

  /// Short English meaning (for internationalization)
  final String? shortMeaningEN;

  /// Category tag for filtered display
  final String? category;

  /// Whether user has favorited this ayah
  final bool isFavorite;

  /// Juz (part) number (1-30)
  final int? juzNumber;

  /// Hizb number
  final int? hizbNumber;

  /// Mushaf page number
  final int? pageNumber;

  /// Formatted reference: "Surah Name (2:255)"
  String get reference => '$surahName ($surahNumber:$ayahNumber)';

  /// Short reference: "2:255"
  String get shortReference => '$surahNumber:$ayahNumber';

  Ayah copyWith({
    int? id,
    String? surahName,
    int? surahNumber,
    int? ayahNumber,
    String? arabicText,
    String? transliteration,
    String? shortMeaningTR,
    String? shortMeaningEN,
    String? category,
    bool? isFavorite,
    int? juzNumber,
    int? hizbNumber,
    int? pageNumber,
  }) {
    return Ayah(
      id: id ?? this.id,
      surahName: surahName ?? this.surahName,
      surahNumber: surahNumber ?? this.surahNumber,
      ayahNumber: ayahNumber ?? this.ayahNumber,
      arabicText: arabicText ?? this.arabicText,
      transliteration: transliteration ?? this.transliteration,
      shortMeaningTR: shortMeaningTR ?? this.shortMeaningTR,
      shortMeaningEN: shortMeaningEN ?? this.shortMeaningEN,
      category: category ?? this.category,
      isFavorite: isFavorite ?? this.isFavorite,
      juzNumber: juzNumber ?? this.juzNumber,
      hizbNumber: hizbNumber ?? this.hizbNumber,
      pageNumber: pageNumber ?? this.pageNumber,
    );
  }

  @override
  List<Object?> get props => [
        id,
        surahNumber,
        ayahNumber,
        arabicText,
        isFavorite,
      ];
}
