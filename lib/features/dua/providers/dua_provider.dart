import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/models/dua_model.dart';

// All categories loaded from JSON
final duaCategoriesProvider =
    FutureProvider<List<DuaCategory>>((ref) async {
  final jsonStr = await rootBundle.loadString('lib/data/local/dua.json');
  final data = json.decode(jsonStr) as Map<String, dynamic>;
  final cats = data['categories'] as List<dynamic>;

  final prefs = await SharedPreferences.getInstance();
  final favorites = prefs.getStringList('dua_favorites') ?? [];

  return cats.map((c) {
    final cat = DuaCategory.fromMap(c as Map<String, dynamic>);
    for (final dua in cat.duas) {
      dua.isFavorite = favorites.contains(dua.id);
    }
    return cat;
  }).toList();
});

// Search state
final duaSearchQueryProvider = StateProvider<String>((_) => '');

// Selected category
final selectedCategoryProvider = StateProvider<String?>((_) => null);

// Filtered duas
final filteredDuasProvider = Provider<List<DuaModel>>((ref) {
  final categoriesAsync = ref.watch(duaCategoriesProvider);
  final query = ref.watch(duaSearchQueryProvider).toLowerCase();
  final selectedCat = ref.watch(selectedCategoryProvider);

  return categoriesAsync.when(
    data: (categories) {
      final allDuas = categories
          .where((c) => selectedCat == null || c.id == selectedCat)
          .expand((c) => c.duas)
          .toList();

      if (query.isEmpty) return allDuas;

      return allDuas.where((d) {
        return d.title.toLowerCase().contains(query) ||
            d.translation.toLowerCase().contains(query) ||
            d.transliteration.toLowerCase().contains(query);
      }).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

// Favorites
final favoriteDuasProvider = Provider<List<DuaModel>>((ref) {
  final categoriesAsync = ref.watch(duaCategoriesProvider);
  return categoriesAsync.when(
    data: (cats) =>
        cats.expand((c) => c.duas).where((d) => d.isFavorite).toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});

// Toggle favorite
Future<void> toggleFavorite(WidgetRef ref, DuaModel dua) async {
  final prefs = await SharedPreferences.getInstance();
  final favorites = prefs.getStringList('dua_favorites') ?? [];

  if (favorites.contains(dua.id)) {
    favorites.remove(dua.id);
  } else {
    favorites.add(dua.id);
  }

  await prefs.setStringList('dua_favorites', favorites);
  ref.invalidate(duaCategoriesProvider);
}
