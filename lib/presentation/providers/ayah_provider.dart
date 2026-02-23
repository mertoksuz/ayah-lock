import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ayah_lock/data/repositories/ayah_repository_impl.dart';
import 'package:ayah_lock/data/repositories/ayah_repository_web.dart';
import 'package:ayah_lock/domain/entities/ayah.dart';
import 'package:ayah_lock/domain/repositories/ayah_repository.dart';
import 'package:ayah_lock/domain/usecases/get_random_ayah.dart';

// ═══════════════════════════════════════════════════════════════
//  REPOSITORY PROVIDER
// ═══════════════════════════════════════════════════════════════

final ayahRepositoryProvider = Provider<AyahRepository>((ref) {
  if (kIsWeb) {
    return AyahRepositoryWeb();
  }
  return AyahRepositoryImpl();
});

// ═══════════════════════════════════════════════════════════════
//  USE CASE PROVIDERS
// ═══════════════════════════════════════════════════════════════

final getRandomAyahUseCaseProvider = Provider<GetRandomAyah>((ref) {
  return GetRandomAyah(ref.watch(ayahRepositoryProvider));
});

// ═══════════════════════════════════════════════════════════════
//  CURRENT AYAH STATE
// ═══════════════════════════════════════════════════════════════

/// State notifier for the currently displayed ayah.
/// Manages loading, error, and data states.
class AyahNotifier extends StateNotifier<AsyncValue<Ayah>> {
  AyahNotifier(this._getRandomAyah) : super(const AsyncValue.loading()) {
    loadNewAyah();
  }

  final GetRandomAyah _getRandomAyah;

  /// Load a new random ayah.
  Future<void> loadNewAyah() async {
    state = const AsyncValue.loading();
    try {
      final ayah = await _getRandomAyah();
      state = AsyncValue.data(ayah);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Refresh without showing loading state (silent refresh).
  Future<void> silentRefresh() async {
    try {
      final ayah = await _getRandomAyah();
      state = AsyncValue.data(ayah);
    } catch (_) {
      // Keep current state on silent refresh failure
    }
  }
}

final ayahProvider =
    StateNotifierProvider<AyahNotifier, AsyncValue<Ayah>>((ref) {
  return AyahNotifier(ref.watch(getRandomAyahUseCaseProvider));
});

// ═══════════════════════════════════════════════════════════════
//  AYAH BY CATEGORY
// ═══════════════════════════════════════════════════════════════

final ayahsByCategoryProvider =
    FutureProvider.family<List<Ayah>, String>((ref, category) async {
  final repo = ref.watch(ayahRepositoryProvider);
  return repo.getAyahsByCategory(category);
});

// ═══════════════════════════════════════════════════════════════
//  SEARCH
// ═══════════════════════════════════════════════════════════════

final searchQueryProvider = StateProvider<String>((ref) => '');

final searchResultsProvider = FutureProvider<List<Ayah>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  if (query.trim().isEmpty) return [];
  final repo = ref.watch(ayahRepositoryProvider);
  return repo.searchAyahs(query);
});

// ═══════════════════════════════════════════════════════════════
//  TOTAL AYAH COUNT
// ═══════════════════════════════════════════════════════════════

final totalAyahCountProvider = FutureProvider<int>((ref) async {
  final repo = ref.watch(ayahRepositoryProvider);
  return repo.getTotalAyahCount();
});
