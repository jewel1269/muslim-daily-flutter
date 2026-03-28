import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/dua_model.dart';
import '../../../services/quran_api_service.dart';

final quranApiServiceProvider = Provider((_) => QuranApiService());

// Surah list
final surahListProvider = FutureProvider<List<SurahModel>>((ref) async {
  final service = ref.read(quranApiServiceProvider);
  return service.fetchSurahList();
});

// Search query for surahs
final surahSearchProvider = StateProvider<String>((_) => '');

// Filtered surahs
final filteredSurahsProvider = Provider<List<SurahModel>>((ref) {
  final surahsAsync = ref.watch(surahListProvider);
  final query = ref.watch(surahSearchProvider).toLowerCase();

  return surahsAsync.when(
    data: (surahs) {
      if (query.isEmpty) return surahs;
      return surahs.where((s) {
        return s.name.toLowerCase().contains(query) ||
            s.arabicName.contains(query) ||
            s.englishName.toLowerCase().contains(query) ||
            s.number.toString() == query;
      }).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

// Individual surah ayahs
final surahAyahsProvider =
    FutureProvider.family<List<AyahModel>, int>((ref, surahNumber) async {
  final service = ref.read(quranApiServiceProvider);
  return service.fetchSurahAyahs(surahNumber);
});

// Ayah of the day
final ayahOfDayProvider = FutureProvider<AyahModel?>((ref) async {
  final service = ref.read(quranApiServiceProvider);
  return service.fetchAyahOfTheDay();
});

// Last read surah
final lastReadSurahProvider =
    StateNotifierProvider<LastReadNotifier, int?>((_) => LastReadNotifier());

class LastReadNotifier extends StateNotifier<int?> {
  LastReadNotifier() : super(null);

  void setLastRead(int surahNumber) {
    state = surahNumber;
  }
}
