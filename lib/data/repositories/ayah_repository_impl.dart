import 'package:ayah_lock/data/datasources/local/ayah_local_datasource.dart';
import 'package:ayah_lock/domain/entities/ayah.dart';
import 'package:ayah_lock/domain/repositories/ayah_repository.dart';

/// Concrete implementation of [AyahRepository].
/// Bridges domain layer with SQLite data source.
class AyahRepositoryImpl implements AyahRepository {
  AyahRepositoryImpl({AyahLocalDatasource? datasource})
      : _datasource = datasource ?? AyahLocalDatasource.instance;

  final AyahLocalDatasource _datasource;

  // Cache favorite IDs for quick lookup
  Set<int>? _favoriteIdsCache;

  Future<Set<int>> get _favoriteIds async {
    _favoriteIdsCache ??=
        (await _datasource.getFavoriteIds()).toSet();
    return _favoriteIdsCache!;
  }

  void _invalidateFavoriteCache() => _favoriteIdsCache = null;

  @override
  Future<Ayah> getRandomAyah({List<int> excludeIds = const []}) async {
    final model = await _datasource.getRandomAyah(excludeIds: excludeIds);
    final favIds = await _favoriteIds;
    return model.toEntity(isFavorite: favIds.contains(model.id));
  }

  @override
  Future<Ayah> getAyahById(int id) async {
    final model = await _datasource.getAyahById(id);
    if (model == null) {
      throw Exception('Ayah with id $id not found');
    }
    final favIds = await _favoriteIds;
    return model.toEntity(isFavorite: favIds.contains(model.id));
  }

  @override
  Future<List<Ayah>> getAyahsBySurah(int surahNumber) async {
    final models = await _datasource.getAyahsBySurah(surahNumber);
    final favIds = await _favoriteIds;
    return models
        .map((m) => m.toEntity(isFavorite: favIds.contains(m.id)))
        .toList();
  }

  @override
  Future<List<Ayah>> getAyahsByCategory(String category) async {
    final models = await _datasource.getAyahsByCategory(category);
    final favIds = await _favoriteIds;
    return models
        .map((m) => m.toEntity(isFavorite: favIds.contains(m.id)))
        .toList();
  }

  @override
  Future<List<Ayah>> searchAyahs(String query) async {
    final models = await _datasource.searchAyahs(query);
    final favIds = await _favoriteIds;
    return models
        .map((m) => m.toEntity(isFavorite: favIds.contains(m.id)))
        .toList();
  }

  @override
  Future<int> getTotalAyahCount() async {
    return _datasource.getTotalCount();
  }

  @override
  Future<List<Ayah>> getFavorites() async {
    final models = await _datasource.getFavoriteAyahs();
    return models.map((m) => m.toEntity(isFavorite: true)).toList();
  }

  @override
  Future<void> toggleFavorite(int ayahId) async {
    await _datasource.toggleFavorite(ayahId);
    _invalidateFavoriteCache();
  }

  @override
  Future<bool> isFavorite(int ayahId) async {
    return _datasource.isFavorite(ayahId);
  }

  @override
  Future<void> markAsShown(int ayahId) async {
    await _datasource.markAsShown(ayahId);
  }

  @override
  Future<List<int>> getRecentlyShownIds({int limit = 50}) async {
    return _datasource.getRecentlyShownIds(limit: limit);
  }

  @override
  Future<void> clearHistory() async {
    await _datasource.clearHistory();
  }
}
