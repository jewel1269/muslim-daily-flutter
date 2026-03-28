import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/dua_provider.dart';
import '../widgets/dua_card.dart';
import '../../../core/theme/app_colors.dart';

class DuaScreen extends ConsumerWidget {
  const DuaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(duaCategoriesProvider);
    final searchQuery = ref.watch(duaSearchQueryProvider);
    final selectedCat = ref.watch(selectedCategoryProvider);
    final filteredDuas = ref.watch(filteredDuasProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.background,
      body: CustomScrollView(
        slivers: [
          // App bar
          SliverAppBar(
            floating: true,
            snap: true,
            backgroundColor:
                isDark ? AppColors.darkBackground : AppColors.background,
            title: Text('Dua Collection',
                style: Theme.of(context).textTheme.headlineSmall),
            centerTitle: false,
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(60),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextField(
                  onChanged: (v) =>
                      ref.read(duaSearchQueryProvider.notifier).state = v,
                  decoration: InputDecoration(
                    hintText: 'Search duas...',
                    prefixIcon: const Icon(Icons.search,
                        color: AppColors.textSecondary),
                    suffixIcon: searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear,
                                color: AppColors.textSecondary),
                            onPressed: () => ref
                                .read(duaSearchQueryProvider.notifier)
                                .state = '',
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                  ),
                ),
              ),
            ),
            actions: [
              // Favorites tab toggle
              IconButton(
                icon: Icon(
                  Icons.bookmark,
                  color: selectedCat == 'favorites'
                      ? AppColors.gold
                      : AppColors.textSecondary,
                ),
                onPressed: () {
                  ref.read(selectedCategoryProvider.notifier).state =
                      selectedCat == 'favorites' ? null : 'favorites';
                },
              ),
            ],
          ),
          // Categories horizontal filter
          if (searchQuery.isEmpty)
            SliverToBoxAdapter(
              child: categoriesAsync.when(
                data: (cats) => SizedBox(
                  height: 48,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: cats.length + 1,
                    itemBuilder: (context, i) {
                      if (i == 0) {
                        final isSelected = selectedCat == null;
                        return _CategoryChip(
                          label: 'All',
                          icon: '🤲',
                          isSelected: isSelected,
                          onTap: () => ref
                              .read(selectedCategoryProvider.notifier)
                              .state = null,
                        );
                      }
                      final cat = cats[i - 1];
                      final isSelected = selectedCat == cat.id;
                      return _CategoryChip(
                        label: cat.name,
                        icon: cat.icon,
                        isSelected: isSelected,
                        onTap: () => ref
                            .read(selectedCategoryProvider.notifier)
                            .state = isSelected ? null : cat.id,
                      );
                    },
                  ),
                ),
                loading: () => const SizedBox(),
                error: (_, __) => const SizedBox(),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
          // Duas list
          if (selectedCat == 'favorites')
            _FavoritesSection(ref: ref)
          else if (filteredDuas.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: 60),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.search_off,
                          size: 48, color: AppColors.textSecondary),
                      SizedBox(height: 12),
                      Text('No duas found',
                          style: TextStyle(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16).copyWith(bottom: 100),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => DuaCard(dua: filteredDuas[i]),
                  childCount: filteredDuas.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FavoritesSection extends ConsumerWidget {
  final WidgetRef ref;

  const _FavoritesSection({required this.ref});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoriteDuasProvider);
    if (favorites.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.only(top: 60),
          child: Center(
            child: Column(
              children: [
                Icon(Icons.bookmark_border, size: 48, color: AppColors.textSecondary),
                SizedBox(height: 12),
                Text('No bookmarked duas yet',
                    style: TextStyle(color: AppColors.textSecondary)),
              ],
            ),
          ),
        ),
      );
    }
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16).copyWith(bottom: 100),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (_, i) => DuaCard(dua: favorites[i]),
          childCount: favorites.length,
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final String icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          gradient: isSelected ? AppColors.primaryGradient : null,
          color: isSelected
              ? null
              : (isDark ? AppColors.darkCard : AppColors.surface),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected
                ? Colors.transparent
                : (isDark ? AppColors.darkDivider : AppColors.divider),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(icon, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.poppins(
                color:
                    isSelected ? Colors.white : AppColors.textSecondary,
                fontSize: 13,
                fontWeight:
                    isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
