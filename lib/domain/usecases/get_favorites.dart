import 'package:ayah_lock/domain/entities/ayah.dart';
import 'package:ayah_lock/domain/repositories/ayah_repository.dart';

/// Use case: Get all favorite ayahs.
class GetFavorites {
  const GetFavorites(this._repository);

  final AyahRepository _repository;

  Future<List<Ayah>> call() async {
    return _repository.getFavorites();
  }
}
