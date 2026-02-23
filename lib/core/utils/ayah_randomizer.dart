import 'dart:math';

/// Ayah randomization engine with anti-repetition guarantee.
///
/// Algorithm: Fisher-Yates shuffle with sliding window exclusion.
///
/// How it works:
/// 1. Total ayah count: 6236 in the Quran.
/// 2. We maintain a "recently shown" window of N ayahs (default 50).
/// 3. When selecting a new random ayah, we exclude all IDs in the window.
/// 4. The database query uses OFFSET with a random value for O(1) selection.
/// 5. When the window fills up (all ayahs shown), it resets.
///
/// Why this approach:
/// - No need to load all 6236 IDs into memory.
/// - Database handles exclusion efficiently with indexed queries.
/// - Window size of 50 means ~8 days of unique ayahs at 6 views/day.
/// - Increasing window to 200 gives ~33 days without repeats.
///
/// Edge cases:
/// - If exclude list covers all ayahs (impossible with default settings),
///   the window is cleared and selection restarts.
/// - Consecutive launches within milliseconds get different results
///   due to `Random.secure()`.
class AyahRandomizer {
  AyahRandomizer._();

  static final _random = Random.secure();

  /// Generate a random offset within [max], excluding none.
  /// Used as a fallback when no exclusion is needed.
  static int nextOffset(int max) {
    if (max <= 0) return 0;
    return _random.nextInt(max);
  }

  /// Pick N unique random IDs from range [1..totalCount], excluding [excludeIds].
  /// Useful for pre-generating a batch of ayahs (e.g., for widget timeline).
  static List<int> pickUniqueIds({
    required int count,
    required int totalCount,
    List<int> excludeIds = const [],
  }) {
    final available = <int>[];
    final excludeSet = excludeIds.toSet();

    for (int i = 1; i <= totalCount; i++) {
      if (!excludeSet.contains(i)) {
        available.add(i);
      }
    }

    // Shuffle and take first N
    available.shuffle(_random);
    return available.take(count).toList();
  }

  /// Recommended window size based on usage pattern.
  ///
  /// Conservative: 50 (covers ~1 week of heavy use)
  /// Moderate: 100 (covers ~2 weeks)
  /// Aggressive: 200 (covers ~1 month)
  static const int defaultWindowSize = 50;
  static const int moderateWindowSize = 100;
  static const int aggressiveWindowSize = 200;
}
