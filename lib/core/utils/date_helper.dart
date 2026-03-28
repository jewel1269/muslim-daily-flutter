import 'package:intl/intl.dart';

class DateHelper {
  DateHelper._();

  static String formatTime(DateTime dt) => DateFormat('hh:mm a').format(dt);
  static String formatTime24(DateTime dt) => DateFormat('HH:mm').format(dt);
  static String formatDate(DateTime dt) => DateFormat('EEEE, dd MMMM yyyy').format(dt);
  static String formatShortDate(DateTime dt) => DateFormat('dd MMM yyyy').format(dt);

  static String formatCountdown(Duration duration) {
    final h = duration.inHours;
    final m = duration.inMinutes % 60;
    final s = duration.inSeconds % 60;
    if (h > 0) return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  // Simple Hijri conversion (approximate)
  static Map<String, dynamic> toHijri(DateTime gregorian) {
    // Approximate conversion using Julian Day Number
    final jd = _gregorianToJd(gregorian.year, gregorian.month, gregorian.day);
    return _jdToHijri(jd);
  }

  static int _gregorianToJd(int y, int m, int d) {
    return (1461 * (y + 4800 + (m - 14) ~/ 12)) ~/ 4 +
        (367 * (m - 2 - 12 * ((m - 14) ~/ 12))) ~/ 12 -
        (3 * ((y + 4900 + (m - 14) ~/ 12) ~/ 100)) ~/ 4 +
        d - 32075;
  }

  static Map<String, dynamic> _jdToHijri(int jd) {
    final l = jd - 1948440 + 10632;
    final n = (l - 1) ~/ 10631;
    final l2 = l - 10631 * n + 354;
    final j = ((10985 - l2) ~/ 5316) * ((50 * l2) ~/ 17719) +
        (l2 ~/ 5670) * ((43 * l2) ~/ 15238);
    final l3 = l2 - ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) -
        (j ~/ 16) * ((15238 * j) ~/ 43) + 29;
    final m = (24 * l3) ~/ 709;
    final d = l3 - (709 * m) ~/ 24;
    final y = 30 * n + j - 30;
    return {'year': y, 'month': m, 'day': d};
  }

  static String hijriMonthName(int month) {
    const months = [
      'Muharram', 'Safar', "Rabi' al-Awwal", "Rabi' al-Thani",
      "Jumada al-Awwal", "Jumada al-Thani", 'Rajab', "Sha'ban",
      'Ramadan', 'Shawwal', "Dhu al-Qi'dah", "Dhu al-Hijjah",
    ];
    if (month < 1 || month > 12) return '';
    return months[month - 1];
  }

  static String getHijriDateString(DateTime gregorian) {
    final h = toHijri(gregorian);
    return '${h['day']} ${hijriMonthName(h['month'])} ${h['year']} AH';
  }

  static String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static DateTime todayAt(int hour, int minute) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, hour, minute);
  }

  static Duration untilNextPrayer(DateTime prayerTime) {
    final now = DateTime.now();
    if (prayerTime.isAfter(now)) return prayerTime.difference(now);
    return prayerTime.add(const Duration(days: 1)).difference(now);
  }
}
