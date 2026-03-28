import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/prayer_provider.dart';
import '../widgets/prayer_card.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_helper.dart';

class PrayerScreen extends ConsumerWidget {
  const PrayerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prayerAsync = ref.watch(prayerTimesProvider);
    final countdown = ref.watch(prayerCountdownProvider);
    final notifEnabled = ref.watch(notificationsEnabledProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: AppColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.headerGradient,
                ),
                child: SafeArea(
                  child: prayerAsync.when(
                    data: (times) {
                      if (times == null) return const SizedBox();
                      final next = times.nextPrayer;
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.location_on_outlined,
                                  color: Colors.white54, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                times.location,
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 13),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            DateHelper.getHijriDateString(DateTime.now()),
                            style: GoogleFonts.poppins(
                              color: AppColors.goldLight,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (next != null) ...[
                            Text(
                              'Next: ${next.name}',
                              style: GoogleFonts.poppins(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              countdown,
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 38,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 2,
                              ),
                            ),
                          ],
                        ],
                      );
                    },
                    loading: () => const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                    error: (_, __) => Center(
                      child: Text('Could not load prayer times',
                          style: GoogleFonts.poppins(color: Colors.white70)),
                    ),
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  notifEnabled
                      ? Icons.notifications_active
                      : Icons.notifications_off_outlined,
                  color: notifEnabled ? AppColors.goldLight : Colors.white54,
                ),
                onPressed: () =>
                    ref.read(notificationsEnabledProvider.notifier).toggle(),
              ),
              IconButton(
                icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                onPressed: () =>
                    ref.read(prayerTimesProvider.notifier).refresh(),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: prayerAsync.when(
              data: (times) {
                if (times == null) {
                  return _ErrorState(
                    onRetry: () =>
                        ref.read(prayerTimesProvider.notifier).refresh(),
                  );
                }
                final next = times.nextPrayer;
                return Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Next prayer highlight
                      if (next != null) ...[
                        PrayerCard(prayer: next, isNext: true),
                        const SizedBox(height: 24),
                      ],
                      Text(
                        "Today's Prayer Times",
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        DateHelper.formatDate(DateTime.now()),
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 16),
                      ...times.allPrayers.map(
                        (p) => PrayerCard(
                          prayer: p,
                          isNext: next?.name == p.name,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Calculation info
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkCard
                              : AppColors.primary.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.primary.withOpacity(0.1),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline,
                                color: AppColors.textSecondary, size: 18),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Times calculated using ISNA method based on your current location',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 100),
                    ],
                  ),
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.only(top: 60),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => _ErrorState(
                message: e.toString(),
                onRetry: () =>
                    ref.read(prayerTimesProvider.notifier).refresh(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String? message;
  final VoidCallback onRetry;

  const _ErrorState({this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.location_off_outlined,
                color: AppColors.textSecondary, size: 56),
            const SizedBox(height: 16),
            Text(
              'Could not load prayer times',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Please enable location access and try again.',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
