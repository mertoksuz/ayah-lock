import 'package:hijri/hijri_calendar.dart';

/// Ramadan mode service — automatically detects Ramadan month
/// and enhances the experience with special features.
///
/// During Ramadan:
/// - More frequent ayah refreshes
/// - Ramadan-specific categories prioritized
/// - Special dua/supplication ayahs mixed in
/// - Suhoor & Iftar reminders (optional)
/// - Juz-a-day reading tracker
///
/// Hijri Calendar Detection:
/// Uses the hijri package which implements the Umm al-Qura calendar
/// (Saudi Arabia's official calendar). Month 9 = Ramadan.
class RamadanService {
  RamadanService._();
  static final RamadanService instance = RamadanService._();

  /// Check if today is within Ramadan.
  bool get isRamadan {
    try {
      final hijriDate = HijriCalendar.now();
      return hijriDate.hMonth == 9; // Ramadan is the 9th month
    } catch (_) {
      // Fallback: not Ramadan if calendar fails
      return false;
    }
  }

  /// Get current Ramadan day (1-30) or null if not Ramadan.
  int? get ramadanDay {
    if (!isRamadan) return null;
    try {
      final hijriDate = HijriCalendar.now();
      return hijriDate.hDay;
    } catch (_) {
      return null;
    }
  }

  /// Get today's Hijri date info.
  HijriDateInfo getHijriDate() {
    try {
      final hijri = HijriCalendar.now();
      return HijriDateInfo(
        day: hijri.hDay,
        month: hijri.hMonth,
        year: hijri.hYear,
        monthName: hijri.longMonthName,
        dayName: _getArabicDayName(DateTime.now().weekday),
        isRamadan: hijri.hMonth == 9,
        isJumuah: DateTime.now().weekday == DateTime.friday,
      );
    } catch (_) {
      return HijriDateInfo.unknown();
    }
  }

  /// Get the recommended Juz number for today's Ramadan reading.
  /// Maps Ramadan day → Juz number (1:1 for days 1-30).
  int? getJuzForToday() {
    final day = ramadanDay;
    if (day == null) return null;
    return day.clamp(1, 30);
  }

  /// Get special Ramadan categories to prioritize.
  List<String> get ramadanPriorityCategories => [
        'patience',
        'gratitude',
        'prayer',
        'forgiveness',
        'faith',
      ];

  /// Calculate approximate suhoor and iftar times.
  /// NOTE: For production, integrate with a proper prayer time API
  /// like Aladhan or use adhan_dart package for precise calculations.
  RamadanTimes? getApproximateTimes({
    required double latitude,
    required double longitude,
  }) {
    if (!isRamadan) return null;

    // This is a placeholder — production should use adhan_dart
    // or a prayer time API for accurate calculations.
    return RamadanTimes(
      suhoor: DateTime.now().copyWith(hour: 4, minute: 30),
      iftar: DateTime.now().copyWith(hour: 19, minute: 30),
      isApproximate: true,
    );
  }

  String _getArabicDayName(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'الإثنين';
      case DateTime.tuesday:
        return 'الثلاثاء';
      case DateTime.wednesday:
        return 'الأربعاء';
      case DateTime.thursday:
        return 'الخميس';
      case DateTime.friday:
        return 'الجمعة';
      case DateTime.saturday:
        return 'السبت';
      case DateTime.sunday:
        return 'الأحد';
      default:
        return '';
    }
  }
}

/// Hijri date information.
class HijriDateInfo {
  final int day;
  final int month;
  final int year;
  final String monthName;
  final String dayName;
  final bool isRamadan;
  final bool isJumuah;

  const HijriDateInfo({
    required this.day,
    required this.month,
    required this.year,
    required this.monthName,
    required this.dayName,
    required this.isRamadan,
    required this.isJumuah,
  });

  factory HijriDateInfo.unknown() => const HijriDateInfo(
        day: 0,
        month: 0,
        year: 0,
        monthName: '',
        dayName: '',
        isRamadan: false,
        isJumuah: false,
      );

  String get formatted => '$day $monthName $year';
}

/// Ramadan suhoor/iftar times.
class RamadanTimes {
  final DateTime suhoor;
  final DateTime iftar;
  final bool isApproximate;

  const RamadanTimes({
    required this.suhoor,
    required this.iftar,
    this.isApproximate = false,
  });
}
