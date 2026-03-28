import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../services/firebase_service.dart';
import '../../auth/providers/auth_provider.dart';

// Theme mode preference
enum AppThemeMode { system, light, dark }

final themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, AppThemeMode>(
        ThemeModeNotifier.new);

class ThemeModeNotifier extends StateNotifier<AppThemeMode> {
  ThemeModeNotifier(this.ref) : super(AppThemeMode.system) {
    _load();
  }
  final Ref ref;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final val = prefs.getInt('theme_mode') ?? 0;
    state = AppThemeMode.values[val];
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme_mode', mode.index);
  }
}

// Calculation method
final calculationMethodProvider =
    StateNotifierProvider<CalcMethodNotifier, int>(CalcMethodNotifier.new);

class CalcMethodNotifier extends StateNotifier<int> {
  CalcMethodNotifier(this.ref) : super(2) {
    _load();
  }
  final Ref ref;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getInt('prayer_method') ?? 2;
  }

  Future<void> setMethod(int method) async {
    state = method;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('prayer_method', method);
    // Refresh prayer times
    ref.invalidate(authStateProvider); // triggers reload
  }
}

const calculationMethods = {
  1: 'University of Islamic Sciences, Karachi',
  2: 'ISNA (North America)',
  3: 'Muslim World League',
  4: 'Umm Al-Qura, Makkah',
  5: 'Egyptian General Authority of Survey',
};
