import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class PrayerEntry {
  final String name;
  final String arabicName;
  final DateTime time;
  final Color color;
  final String icon;

  const PrayerEntry({
    required this.name,
    required this.arabicName,
    required this.time,
    required this.color,
    required this.icon,
  });

  bool get isPast => DateTime.now().isAfter(time);
}

class PrayerTimesModel {
  final PrayerEntry fajr;
  final PrayerEntry sunrise;
  final PrayerEntry dhuhr;
  final PrayerEntry asr;
  final PrayerEntry maghrib;
  final PrayerEntry isha;
  final String location;
  final DateTime date;

  const PrayerTimesModel({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.location,
    required this.date,
  });

  List<PrayerEntry> get allPrayers =>
      [fajr, sunrise, dhuhr, asr, maghrib, isha];

  List<PrayerEntry> get fivePrayers => [fajr, dhuhr, asr, maghrib, isha];

  PrayerEntry? get nextPrayer {
    final now = DateTime.now();
    for (final p in allPrayers) {
      if (p.time.isAfter(now)) return p;
    }
    return fajr; // Next day Fajr
  }

  PrayerEntry? get currentOrLastPrayer {
    final now = DateTime.now();
    PrayerEntry? last;
    for (final p in fivePrayers) {
      if (p.time.isBefore(now)) last = p;
    }
    return last;
  }

  factory PrayerTimesModel.fromApiResponse(
    Map<String, dynamic> timings,
    String location,
    DateTime date,
  ) {
    DateTime parseTime(String timeStr) {
      final parts = timeStr.split(':');
      return DateTime(
        date.year,
        date.month,
        date.day,
        int.parse(parts[0]),
        int.parse(parts[1].substring(0, 2)),
      );
    }

    return PrayerTimesModel(
      fajr: PrayerEntry(
        name: 'Fajr',
        arabicName: 'الفجر',
        time: parseTime(timings['Fajr']),
        color: AppColors.fajrColor,
        icon: '🌙',
      ),
      sunrise: PrayerEntry(
        name: 'Sunrise',
        arabicName: 'الشروق',
        time: parseTime(timings['Sunrise']),
        color: AppColors.sunriseColor,
        icon: '🌅',
      ),
      dhuhr: PrayerEntry(
        name: 'Dhuhr',
        arabicName: 'الظهر',
        time: parseTime(timings['Dhuhr']),
        color: AppColors.dhuhrColor,
        icon: '☀️',
      ),
      asr: PrayerEntry(
        name: 'Asr',
        arabicName: 'العصر',
        time: parseTime(timings['Asr']),
        color: AppColors.asrColor,
        icon: '🌤',
      ),
      maghrib: PrayerEntry(
        name: 'Maghrib',
        arabicName: 'المغرب',
        time: parseTime(timings['Maghrib']),
        color: AppColors.maghribColor,
        icon: '🌇',
      ),
      isha: PrayerEntry(
        name: 'Isha',
        arabicName: 'العشاء',
        time: parseTime(timings['Isha']),
        color: AppColors.ishaColor,
        icon: '🌃',
      ),
      location: location,
      date: date,
    );
  }
}
