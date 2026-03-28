import 'package:dio/dio.dart';
import '../data/models/dua_model.dart';

class QuranApiService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'https://api.alquran.cloud/v1',
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
  ));

  Future<List<SurahModel>> fetchSurahList() async {
    final response = await _dio.get('/surah');
    if (response.statusCode == 200) {
      final data = response.data['data'] as List<dynamic>;
      return data.map((s) => SurahModel.fromMap(s as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to load surah list');
  }

  Future<Map<String, dynamic>> fetchSurahWithTranslation(int surahNumber) async {
    final response = await _dio.get(
      '/surah/$surahNumber/editions/quran-simple,en.sahih',
    );
    if (response.statusCode == 200) {
      return response.data as Map<String, dynamic>;
    }
    throw Exception('Failed to load surah');
  }

  Future<List<AyahModel>> fetchSurahAyahs(int surahNumber) async {
    final data = await fetchSurahWithTranslation(surahNumber);
    final editions = data['data'] as List<dynamic>;

    // First edition = Arabic, second = translation
    final arabicEdition = editions[0] as Map<String, dynamic>;
    final translationEdition = editions[1] as Map<String, dynamic>;

    final arabicAyahs = arabicEdition['ayahs'] as List<dynamic>;
    final translationAyahs = translationEdition['ayahs'] as List<dynamic>;

    return List.generate(arabicAyahs.length, (i) {
      final arabic = arabicAyahs[i] as Map<String, dynamic>;
      final translation = translationAyahs[i] as Map<String, dynamic>;
      return AyahModel(
        number: arabic['numberInSurah'] ?? i + 1,
        arabic: arabic['text'] ?? '',
        translation: translation['text'] ?? '',
        surahNumber: surahNumber,
      );
    });
  }

  // Get a random ayah for "Ayah of the Day"
  Future<AyahModel?> fetchAyahOfTheDay() async {
    try {
      // Use date-based seed for consistency within a day
      final today = DateTime.now();
      final ayahNumber = ((today.year * today.month * today.day) % 6236) + 1;

      final response = await _dio.get(
        '/ayah/$ayahNumber/editions/quran-simple,en.sahih',
      );

      if (response.statusCode == 200) {
        final editions = response.data['data'] as List<dynamic>;
        final arabic = editions[0] as Map<String, dynamic>;
        final translation = editions[1] as Map<String, dynamic>;
        return AyahModel(
          number: arabic['numberInSurah'] ?? 1,
          arabic: arabic['text'] ?? '',
          translation: translation['text'] ?? '',
          surahNumber: arabic['surah']?['number'] ?? 1,
        );
      }
    } catch (_) {}
    return null;
  }
}
