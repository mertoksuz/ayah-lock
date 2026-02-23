import 'package:ayah_lock/domain/entities/ayah.dart';
import 'package:ayah_lock/domain/repositories/ayah_repository.dart';

/// Use case: Get ayahs filtered by category.
class GetAyahsByCategory {
  const GetAyahsByCategory(this._repository);

  final AyahRepository _repository;

  Future<List<Ayah>> call(String category) async {
    return _repository.getAyahsByCategory(category);
  }
}
