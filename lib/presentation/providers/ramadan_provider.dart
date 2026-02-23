import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ayah_lock/core/services/ramadan_service.dart';

/// Providers for Ramadan mode state.

/// Whether we're currently in Ramadan.
final isRamadanProvider = Provider<bool>((ref) {
  return RamadanService.instance.isRamadan;
});

/// Current Ramadan day (1-30) or null.
final ramadanDayProvider = Provider<int?>((ref) {
  return RamadanService.instance.ramadanDay;
});

/// Hijri date info.
final hijriDateProvider = Provider<HijriDateInfo>((ref) {
  return RamadanService.instance.getHijriDate();
});

/// Today's recommended Juz number during Ramadan.
final ramadanJuzProvider = Provider<int?>((ref) {
  return RamadanService.instance.getJuzForToday();
});
