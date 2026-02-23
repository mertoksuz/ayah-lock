import 'package:ayah_lock/domain/repositories/ayah_repository.dart';

/// Use case: Toggle favorite status of an ayah.
class ToggleFavorite {
  const ToggleFavorite(this._repository);

  final AyahRepository _repository;

  Future<void> call(int ayahId) async {
    await _repository.toggleFavorite(ayahId);
  }
}
