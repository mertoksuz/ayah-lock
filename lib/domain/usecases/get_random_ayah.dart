import 'package:ayah_lock/domain/entities/ayah.dart';
import 'package:ayah_lock/domain/repositories/ayah_repository.dart';

/// Use case: Get a random ayah ensuring no recent repetition.
///
/// Algorithm:
/// 1. Fetch last N shown ayah IDs from history (default 50).
/// 2. Query a random ayah excluding those IDs.
/// 3. If all ayahs exhausted (unlikely with 6236), reset window.
/// 4. Mark the new ayah as shown.
/// 5. Return the ayah.
///
/// This guarantees at minimum 50 unique ayahs before any repeat,
/// providing months of daily use without repetition.
class GetRandomAyah {
  const GetRandomAyah(this._repository);

  final AyahRepository _repository;

  /// [windowSize] — number of recent ayahs to exclude (anti-repetition window)
  Future<Ayah> call({int windowSize = 50}) async {
    // 1. Get recently shown IDs
    List<int> excludeIds = await _repository.getRecentlyShownIds(
      limit: windowSize,
    );

    // 2. Get total count to check if window exceeds available
    final totalCount = await _repository.getTotalAyahCount();

    // 3. If window covers all ayahs, shrink it (safety valve)
    if (excludeIds.length >= totalCount - 1) {
      await _repository.clearHistory();
      excludeIds = [];
    }

    // 4. Fetch random ayah excluding recent ones
    final ayah = await _repository.getRandomAyah(excludeIds: excludeIds);

    // 5. Record it in history
    await _repository.markAsShown(ayah.id);

    return ayah;
  }
}
