import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/models/prayer_model.dart';
import '../../../services/prayer_api_service.dart';
import '../../../services/notification_service.dart';

final prayerApiServiceProvider = Provider((_) => PrayerApiService());

// Main prayer times provider
final prayerTimesProvider =
    AsyncNotifierProvider<PrayerTimesNotifier, PrayerTimesModel?>(
        PrayerTimesNotifier.new);

class PrayerTimesNotifier extends AsyncNotifier<PrayerTimesModel?> {
  @override
  Future<PrayerTimesModel?> build() async {
    return _loadPrayerTimes();
  }

  Future<PrayerTimesModel?> _loadPrayerTimes() async {
    try {
      final service = ref.read(prayerApiServiceProvider);
      final prefs = await SharedPreferences.getInstance();
      final method = prefs.getInt('prayer_method') ?? 2;
      return await service.fetchWithLocation(method: method);
    } catch (_) {
      return null;
    }
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    final service = ref.read(prayerApiServiceProvider);
    service.clearCache();
    state = await AsyncValue.guard(_loadPrayerTimes);
  }

  Future<void> scheduleNotifications() async {
    final times = state.value;
    if (times == null) return;
    await NotificationService.schedulePrayerNotifications(times);
  }
}

// Countdown timer provider - updates every second
final prayerCountdownProvider =
    StateNotifierProvider<PrayerCountdownNotifier, String>(
        PrayerCountdownNotifier.new);

class PrayerCountdownNotifier extends StateNotifier<String> {
  Timer? _timer;

  PrayerCountdownNotifier(this.ref) : super('--:--') {
    _start();
  }

  final Ref ref;

  void _start() {
    _tick();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final times = ref.read(prayerTimesProvider).value;
    if (times == null) {
      state = '--:--';
      return;
    }
    final next = times.nextPrayer;
    if (next == null) {
      state = '--:--';
      return;
    }
    final diff = next.time.difference(DateTime.now());
    if (diff.isNegative) {
      state = '00:00';
      return;
    }
    final h = diff.inHours;
    final m = diff.inMinutes % 60;
    final s = diff.inSeconds % 60;
    if (h > 0) {
      state =
          '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    } else {
      state =
          '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

// Notification preference provider
final notificationsEnabledProvider =
    StateNotifierProvider<NotifNotifier, bool>(NotifNotifier.new);

class NotifNotifier extends StateNotifier<bool> {
  NotifNotifier(this.ref) : super(false) {
    _load();
  }
  final Ref ref;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool('prayer_notifications') ?? true;
  }

  Future<void> toggle() async {
    state = !state;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('prayer_notifications', state);
    if (state) {
      ref.read(prayerTimesProvider.notifier).scheduleNotifications();
    } else {
      await NotificationService.cancelAllPrayerNotifications();
    }
  }
}
