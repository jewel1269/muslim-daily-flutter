import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/quran_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/dua_model.dart';

class SurahDetailScreen extends ConsumerStatefulWidget {
  final int surahId;

  const SurahDetailScreen({super.key, required this.surahId});

  @override
  ConsumerState<SurahDetailScreen> createState() =>
      _SurahDetailScreenState();
}

class _SurahDetailScreenState extends ConsumerState<SurahDetailScreen> {
  bool _showTranslation = true;
  bool _showTransliteration = false;
  double _fontSize = 26;

  @override
  Widget build(BuildContext context) {
    final ayahsAsync = ref.watch(surahAyahsProvider(widget.surahId));
    final surahsAsync = ref.watch(surahListProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    SurahModel? surah;
    surahsAsync.whenData((surahs) {
      surah = surahs.firstWhere((s) => s.number == widget.surahId,
          orElse: () => surahs.first);
    });

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              surah?.name ?? 'Surah ${widget.surahId}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            if (surah != null)
              Text(
                '${surah!.numberOfAyahs} Ayahs • ${surah!.isMeccan ? "Meccan" : "Medinan"}',
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textSecondary),
              ),
          ],
        ),
        actions: [
          // Font size toggle
          IconButton(
            icon: const Icon(Icons.text_fields_rounded),
            onPressed: () => _showFontSettings(context),
          ),
          // Translation toggle
          IconButton(
            icon: Icon(
              Icons.translate_rounded,
              color: _showTranslation ? AppColors.primary : AppColors.textSecondary,
            ),
            onPressed: () =>
                setState(() => _showTranslation = !_showTranslation),
          ),
        ],
      ),
      body: ayahsAsync.when(
        data: (ayahs) => ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: ayahs.length + 1,
          itemBuilder: (context, i) {
            // Bismillah header
            if (i == 0) {
              return Column(
                children: [
                  // Surah header card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.3),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          surah?.arabicName ?? '',
                          style: GoogleFonts.amiri(
                            fontSize: 36,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          surah?.englishName ?? '',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                        ),
                        if (widget.surahId != 1 && widget.surahId != 9) ...[
                          const SizedBox(height: 16),
                          Text(
                            'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.rtl,
                            style: GoogleFonts.amiri(
                              fontSize: 22,
                              color: Colors.white.withOpacity(0.85),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              );
            }

            final ayah = ayahs[i - 1];
            return _AyahCard(
              ayah: ayah,
              showTranslation: _showTranslation,
              fontSize: _fontSize,
              isDark: isDark,
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline,
                  size: 48, color: AppColors.textSecondary),
              const SizedBox(height: 12),
              Text('Failed to load surah',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () =>
                    ref.invalidate(surahAyahsProvider(widget.surahId)),
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showFontSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 20),
              Text('Reading Settings',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 20),
              Text('Arabic Font Size',
                  style: Theme.of(context).textTheme.labelLarge),
              Slider(
                value: _fontSize,
                min: 18,
                max: 40,
                divisions: 11,
                label: _fontSize.round().toString(),
                onChanged: (v) {
                  setModalState(() => _fontSize = v);
                  setState(() => _fontSize = v);
                },
              ),
              SwitchListTile(
                title: const Text('Show Translation'),
                value: _showTranslation,
                onChanged: (v) {
                  setModalState(() => _showTranslation = v);
                  setState(() => _showTranslation = v);
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _AyahCard extends StatelessWidget {
  final AyahModel ayah;
  final bool showTranslation;
  final double fontSize;
  final bool isDark;

  const _AyahCard({
    required this.ayah,
    required this.showTranslation,
    required this.fontSize,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkDivider : AppColors.divider,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Ayah number
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  gradient: AppColors.goldGradient,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${ayah.number}',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Arabic text
          Text(
            ayah.arabic,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: GoogleFonts.amiri(
              fontSize: fontSize,
              height: 1.8,
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
          // Translation
          if (showTranslation && ayah.translation.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            Text(
              ayah.translation,
              textAlign: TextAlign.left,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.6,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
