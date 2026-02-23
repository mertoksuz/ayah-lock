import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ayah_lock/domain/entities/ayah.dart';
import 'package:ayah_lock/domain/usecases/get_favorites.dart';
import 'package:ayah_lock/domain/usecases/toggle_favorite.dart';
import 'package:ayah_lock/presentation/providers/ayah_provider.dart';

// ═══════════════════════════════════════════════════════════════
//  USE CASE PROVIDERS
// ═══════════════════════════════════════════════════════════════

final getFavoritesUseCaseProvider = Provider<GetFavorites>((ref) {
  return GetFavorites(ref.watch(ayahRepositoryProvider));
});

final toggleFavoriteUseCaseProvider = Provider<ToggleFavorite>((ref) {
  return ToggleFavorite(ref.watch(ayahRepositoryProvider));
});

// ═══════════════════════════════════════════════════════════════
//  FAVORITES STATE
// ═══════════════════════════════════════════════════════════════

class FavoritesNotifier extends StateNotifier<AsyncValue<List<Ayah>>> {
  FavoritesNotifier(this._getFavorites, this._toggleFavorite)
      : super(const AsyncValue.loading()) {
    loadFavorites();
  }

  final GetFavorites _getFavorites;
  final ToggleFavorite _toggleFavorite;

  Future<void> loadFavorites() async {
    state = const AsyncValue.loading();
    try {
      final favorites = await _getFavorites();
      state = AsyncValue.data(favorites);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> toggle(int ayahId) async {
    try {
      await _toggleFavorite(ayahId);
      await loadFavorites(); // Reload the list
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  bool isFavorite(int ayahId) {
    return state.whenOrNull(
          data: (favorites) => favorites.any((a) => a.id == ayahId),
        ) ??
        false;
  }
}

final favoritesProvider =
    StateNotifierProvider<FavoritesNotifier, AsyncValue<List<Ayah>>>((ref) {
  return FavoritesNotifier(
    ref.watch(getFavoritesUseCaseProvider),
    ref.watch(toggleFavoriteUseCaseProvider),
  );
});

/// Quick check if a specific ayah is favorited.
final isFavoriteProvider = Provider.family<bool, int>((ref, ayahId) {
  return ref.watch(favoritesProvider).whenOrNull(
            data: (favorites) => favorites.any((a) => a.id == ayahId),
          ) ??
      false;
});
