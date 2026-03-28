import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/next_prayer_card.dart';
import '../../auth/providers/auth_provider.dart';
import '../../prayer/providers/prayer_provider.dart';
import '../../quran/providers/quran_provider.dart';
import '../../profile/screens/profile_screen.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_helper.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authUser = ref.watch(authStateProvider).value;
    final ayahAsync = ref.watch(ayahOfDayProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final greeting = DateHelper.getGreeting();
    final name = authUser?.displayName?.split(' ').first ?? 'Beloved';

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Header SliverAppBar
          SliverAppBar(
            pinned: false,
            floating: true,
            backgroundColor:
                isDark ? AppColors.darkBackground : AppColors.background,
            toolbarHeight: 70,
            flexibleSpace: FlexibleSpaceBar(
              background: Padding(
                padding: const EdgeInsets.fromLTRB(20, 50, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            greeting,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                          Text(
                            name,
                            style:
                                Theme.of(context).textTheme.headlineMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ProfileScreen()),
                      ),
                      child: CircleAvatar(
                        radius: 22,
                        backgroundColor: AppColors.primary.withOpacity(0.12),
                        backgroundImage: authUser?.photoURL != null
                            ? NetworkImage(authUser!.photoURL!)
                            : null,
                        child: authUser?.photoURL == null
                            ? Text(
                                (authUser?.displayName?.isNotEmpty == true
                                        ? authUser!.displayName![0]
                                        : 'U')
                                    .toUpperCase(),
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Assalamu Alaikum + Hijri date
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.gold.withOpacity(0.15),
                          AppColors.gold.withOpacity(0.05),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppColors.gold.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('☪️', style: TextStyle(fontSize: 16)),
                        const SizedBox(width: 8),
                        Text(
                          'Assalamu Alaikum  •  ${DateHelper.getHijriDateString(DateTime.now())}',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.goldDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Next prayer card
                  const NextPrayerCard(),
                  const SizedBox(height: 28),
                  // Quick actions
                  Text('Quick Access',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _QuickAction(
                        label: 'Quran',
                        icon: '📖',
                        gradient: AppColors.primaryGradient,
                        onTap: () {},
                      ),
                      const SizedBox(width: 12),
                      _QuickAction(
                        label: 'Tasbih',
                        icon: '📿',
                        gradient: AppColors.greenGradient,
                        onTap: () {},
                      ),
                      const SizedBox(width: 12),
                      _QuickAction(
                        label: 'Dua',
                        icon: '🤲',
                        gradient: AppColors.goldGradient,
                        onTap: () {},
                      ),
                      const SizedBox(width: 12),
                      _QuickAction(
                        label: 'Prayer',
                        icon: '🕌',
                        gradient: const LinearGradient(
                          colors: [Color(0xFF7B68EE), Color(0xFF9B88FF)],
                        ),
                        onTap: () {},
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  // Ayah of the day
                  Text("Ayah of the Day",
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 14),
                  ayahAsync.when(
                    data: (ayah) {
                      if (ayah == null) return const SizedBox();
                      return _AyahCard(ayah: ayah, isDark: isDark);
                    },
                    loading: () => _ShimmerBox(height: 160),
                    error: (_, __) => const SizedBox(),
                  ),
                  const SizedBox(height: 28),
                  // Date and daily reminder
                  Text('Today',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 14),
                  _DailyReminderCard(isDark: isDark),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final String label;
  final String icon;
  final LinearGradient gradient;
  final VoidCallback onTap;

  const _QuickAction({
    required this.label,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: gradient.colors.first.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(icon, style: const TextStyle(fontSize: 26)),
              const SizedBox(height: 6),
              Text(
                label,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AyahCard extends StatelessWidget {
  final dynamic ayah;
  final bool isDark;

  const _AyahCard({required this.ayah, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppColors.darkDivider : AppColors.divider,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Gold accent
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  gradient: AppColors.goldGradient,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Surah ${ayah.surahNumber} • Ayah ${ayah.number}',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.gold,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            ayah.arabic,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: GoogleFonts.amiri(
              fontSize: 22,
              height: 1.8,
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 10),
          Text(
            ayah.translation,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.6,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

class _DailyReminderCard extends StatelessWidget {
  final bool isDark;

  const _DailyReminderCard({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
    final reminders = [
      '🌱 Remember Allah in the morning and evening',
      '💫 Read one page of Quran today',
      '🤲 Make dua for your family and friends',
      '📿 Complete your daily tasbih',
      '🌙 Pray Tahajjud tonight if you can',
      '💝 Do one act of kindness today',
      '📖 Learn one new thing about Islam today',
    ];
    final reminder = reminders[dayOfYear % reminders.length];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.green.withOpacity(0.12),
            AppColors.green.withOpacity(0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.green.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.green.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Text('✨', style: TextStyle(fontSize: 22)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Daily Reminder',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.greenDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  reminder,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ShimmerBox extends StatelessWidget {
  final double height;

  const _ShimmerBox({required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: AppColors.divider.withOpacity(0.6),
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}
