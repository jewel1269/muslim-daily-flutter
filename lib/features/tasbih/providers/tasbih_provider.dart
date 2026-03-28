import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DhikrOption {
  final String id;
  final String name;
  final String arabic;
  final int defaultTarget;

  const DhikrOption({
    required this.id,
    required this.name,
    required this.arabic,
    required this.defaultTarget,
  });
}

const dhikrOptions = [
  DhikrOption(
    id: 'subhanallah',
    name: 'SubhanAllah',
    arabic: 'سُبْحَانَ اللَّهِ',
    defaultTarget: 33,
  ),
  DhikrOption(
    id: 'alhamdulillah',
    name: 'Alhamdulillah',
    arabic: 'الْحَمْدُ لِلَّهِ',
    defaultTarget: 33,
  ),
  DhikrOption(
    id: 'allahuakbar',
    name: 'Allahu Akbar',
    arabic: 'اللَّهُ أَكْبَرُ',
    defaultTarget: 33,
  ),
  DhikrOption(
    id: 'lailaha',
    name: 'La ilaha illallah',
    arabic: 'لَا إِلَهَ إِلَّا اللَّهُ',
    defaultTarget: 100,
  ),
  DhikrOption(
    id: 'astaghfirullah',
    name: 'Astaghfirullah',
    arabic: 'أَسْتَغْفِرُ اللَّهَ',
    defaultTarget: 100,
  ),
  DhikrOption(
    id: 'salawat',
    name: 'Salawat',
    arabic: 'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ',
    defaultTarget: 100,
  ),
];

class TasbihState {
  final int count;
  final int target;
  final int selectedDhikrIndex;
  final int totalCount;

  const TasbihState({
    this.count = 0,
    this.target = 33,
    this.selectedDhikrIndex = 0,
    this.totalCount = 0,
  });

  DhikrOption get dhikr => dhikrOptions[selectedDhikrIndex];
  double get progress => target > 0 ? (count / target).clamp(0, 1) : 0;
  bool get isCompleted => count >= target;

  TasbihState copyWith({
    int? count,
    int? target,
    int? selectedDhikrIndex,
    int? totalCount,
  }) {
    return TasbihState(
      count: count ?? this.count,
      target: target ?? this.target,
      selectedDhikrIndex: selectedDhikrIndex ?? this.selectedDhikrIndex,
      totalCount: totalCount ?? this.totalCount,
    );
  }
}

class TasbihNotifier extends StateNotifier<TasbihState> {
  TasbihNotifier() : super(const TasbihState()) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final dhikrIndex = prefs.getInt('tasbih_dhikr_index') ?? 0;
    final totalCount = prefs.getInt('tasbih_total_count') ?? 0;
    final dhikr = dhikrOptions[dhikrIndex];
    state = state.copyWith(
      selectedDhikrIndex: dhikrIndex,
      target: dhikr.defaultTarget,
      totalCount: totalCount,
    );
  }

  void increment() {
    if (state.count < state.target) {
      state = state.copyWith(
        count: state.count + 1,
        totalCount: state.totalCount + 1,
      );
      _saveTotalCount();
    }
  }

  void reset() {
    state = state.copyWith(count: 0);
  }

  void selectDhikr(int index) {
    final dhikr = dhikrOptions[index];
    state = state.copyWith(
      selectedDhikrIndex: index,
      count: 0,
      target: dhikr.defaultTarget,
    );
    _savePrefs();
  }

  void setTarget(int target) {
    state = state.copyWith(target: target);
  }

  Future<void> _saveTotalCount() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('tasbih_total_count', state.totalCount);
  }

  Future<void> _savePrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('tasbih_dhikr_index', state.selectedDhikrIndex);
  }
}

final tasbihProvider =
    StateNotifierProvider<TasbihNotifier, TasbihState>((_) => TasbihNotifier());
