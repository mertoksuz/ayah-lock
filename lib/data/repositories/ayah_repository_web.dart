import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:ayah_lock/domain/entities/ayah.dart';
import 'package:ayah_lock/domain/repositories/ayah_repository.dart';

/// In-memory implementation of [AyahRepository] for web platform.
/// Loads ayahs from bundled JSON asset and keeps everything in memory.
/// No SQLite dependency — works everywhere.
class AyahRepositoryWeb implements AyahRepository {
  AyahRepositoryWeb();

  List<Ayah> _ayahs = [];
  final Set<int> _favoriteIds = {};
  final List<int> _shownHistory = [];
  final _random = Random();
  bool _loaded = false;

  Future<void> _ensureLoaded() async {
    if (_loaded) return;
    try {
      final jsonString =
          await rootBundle.loadString('assets/data/quran_ayahs.json');
      final List<dynamic> jsonList =
          jsonDecode(jsonString) as List<dynamic>;
      _ayahs = jsonList.map((json) {
        final j = json as Map<String, dynamic>;
        return Ayah(
          id: j['id'] as int,
          surahName: j['surah_name'] as String,
          surahNumber: j['surah_number'] as int,
          ayahNumber: j['ayah_number'] as int,
          arabicText: j['arabic_text'] as String,
          transliteration: j['transliteration'] as String?,
          shortMeaningTR: j['short_meaning_tr'] as String?,
          shortMeaningEN: j['short_meaning_en'] as String?,
          category: j['category'] as String?,
          juzNumber: j['juz_number'] as int?,
          hizbNumber: j['hizb_number'] as int?,
          pageNumber: j['page_number'] as int?,
          isFavorite: false,
        );
      }).toList();
      _loaded = true;
    } catch (e) {
      // Provide a fallback ayah if asset loading fails
      _ayahs = [
        const Ayah(
          id: 1,
          surahName: 'الفاتحة',
          surahNumber: 1,
          ayahNumber: 1,
          arabicText: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
          transliteration: 'Bismillahir Rahmanir Rahim',
          shortMeaningTR:
              'Rahman ve Rahim olan Allah\'ın adıyla',
          shortMeaningEN:
              'In the name of Allah, the Most Gracious, the Most Merciful',
          category: 'faith',
          isFavorite: false,
        ),
      ];
      _loaded = true;
    }
  }

  @override
  Future<Ayah> getRandomAyah({List<int> excludeIds = const []}) async {
    await _ensureLoaded();
    final candidates = _ayahs
        .where((a) => !excludeIds.contains(a.id))
        .toList();
    if (candidates.isEmpty) {
      return _ayahs[_random.nextInt(_ayahs.length)];
    }
    final ayah = candidates[_random.nextInt(candidates.length)];
    _shownHistory.add(ayah.id);
    return ayah.copyWith(isFavorite: _favoriteIds.contains(ayah.id));
  }

  @override
  Future<Ayah> getAyahById(int id) async {
    await _ensureLoaded();
    return _ayahs.firstWhere(
      (a) => a.id == id,
      orElse: () => _ayahs.first,
    );
  }

  @override
  Future<List<Ayah>> getAyahsBySurah(int surahNumber) async {
    await _ensureLoaded();
    return _ayahs
        .where((a) => a.surahNumber == surahNumber)
        .map((a) => a.copyWith(isFavorite: _favoriteIds.contains(a.id)))
        .toList();
  }

  @override
  Future<List<Ayah>> getAyahsByCategory(String category) async {
    await _ensureLoaded();
    return _ayahs
        .where((a) => a.category == category)
        .map((a) => a.copyWith(isFavorite: _favoriteIds.contains(a.id)))
        .toList();
  }

  @override
  Future<List<Ayah>> searchAyahs(String query) async {
    await _ensureLoaded();
    final q = query.toLowerCase();
    return _ayahs.where((a) {
      return (a.arabicText.toLowerCase().contains(q)) ||
          (a.shortMeaningTR?.toLowerCase().contains(q) ?? false) ||
          (a.shortMeaningEN?.toLowerCase().contains(q) ?? false) ||
          (a.transliteration?.toLowerCase().contains(q) ?? false) ||
          (a.surahName.toLowerCase().contains(q));
    }).toList();
  }

  @override
  Future<int> getTotalAyahCount() async {
    await _ensureLoaded();
    return _ayahs.length;
  }

  @override
  Future<List<Ayah>> getFavorites() async {
    await _ensureLoaded();
    return _ayahs
        .where((a) => _favoriteIds.contains(a.id))
        .map((a) => a.copyWith(isFavorite: true))
        .toList();
  }

  @override
  Future<void> toggleFavorite(int ayahId) async {
    if (_favoriteIds.contains(ayahId)) {
      _favoriteIds.remove(ayahId);
    } else {
      _favoriteIds.add(ayahId);
    }
  }

  @override
  Future<bool> isFavorite(int ayahId) async {
    return _favoriteIds.contains(ayahId);
  }

  @override
  Future<void> markAsShown(int ayahId) async {
    _shownHistory.add(ayahId);
    if (_shownHistory.length > 50) {
      _shownHistory.removeAt(0);
    }
  }

  @override
  Future<List<int>> getRecentlyShownIds({int limit = 50}) async {
    return _shownHistory.take(limit).toList();
  }

  @override
  Future<void> clearHistory() async {
    _shownHistory.clear();
  }
}
