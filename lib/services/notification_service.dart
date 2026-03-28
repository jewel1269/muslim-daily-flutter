import '../data/models/prayer_model.dart';

class NotificationService {
  static Future<void> initialize() async {}

  static Future<bool> requestPermission() async => false;

  static Future<void> schedulePrayerNotifications(
      PrayerTimesModel prayerTimes) async {}

  static Future<void> cancelAllPrayerNotifications() async {}

  static Future<void> showInstantNotification(
      String title, String body) async {}
}