class DuaModel {
  final String id;
  final String title;
  final String arabic;
  final String transliteration;
  final String translation;
  final String reference;
  final String categoryId;
  bool isFavorite;

  DuaModel({
    required this.id,
    required this.title,
    required this.arabic,
    required this.transliteration,
    required this.translation,
    required this.reference,
    required this.categoryId,
    this.isFavorite = false,
  });

  factory DuaModel.fromMap(Map<String, dynamic> map, String categoryId) {
    return DuaModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      arabic: map['arabic'] ?? '',
      transliteration: map['transliteration'] ?? '',
      translation: map['translation'] ?? '',
      reference: map['reference'] ?? '',
      categoryId: categoryId,
    );
  }
}

class DuaCategory {
  final String id;
  final String name;
  final String arabicName;
  final String icon;
  final List<DuaModel> duas;

  const DuaCategory({
    required this.id,
    required this.name,
    required this.arabicName,
    required this.icon,
    required this.duas,
  });

  factory DuaCategory.fromMap(Map<String, dynamic> map) {
    final duasList = (map['duas'] as List<dynamic>? ?? [])
        .map((d) => DuaModel.fromMap(d as Map<String, dynamic>, map['id'] ?? ''))
        .toList();
    return DuaCategory(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      arabicName: map['arabicName'] ?? '',
      icon: map['icon'] ?? '📖',
      duas: duasList,
    );
  }
}

class SurahModel {
  final int number;
  final String name;
  final String arabicName;
  final String englishName;
  final int numberOfAyahs;
  final String revelationType;

  const SurahModel({
    required this.number,
    required this.name,
    required this.arabicName,
    required this.englishName,
    required this.numberOfAyahs,
    required this.revelationType,
  });

  factory SurahModel.fromMap(Map<String, dynamic> map) {
    return SurahModel(
      number: map['number'] ?? 0,
      name: map['englishName'] ?? '',
      arabicName: map['name'] ?? '',
      englishName: map['englishNameTranslation'] ?? '',
      numberOfAyahs: map['numberOfAyahs'] ?? 0,
      revelationType: map['revelationType'] ?? '',
    );
  }

  bool get isMeccan => revelationType.toLowerCase() == 'meccan';
}

class AyahModel {
  final int number;
  final String arabic;
  final String translation;
  final int surahNumber;

  const AyahModel({
    required this.number,
    required this.arabic,
    required this.translation,
    required this.surahNumber,
  });
}
