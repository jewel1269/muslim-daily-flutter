import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../prayer/providers/prayer_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_helper.dart';

class NextPrayerCard extends ConsumerWidget {
  const NextPrayerCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prayerAsync = ref.watch(prayerTimesProvider);
    final countdown = ref.watch(prayerCountdownProvider);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.nextPrayerGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.35),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: prayerAsync.when(
        data: (times) {
          if (times == null) return _ErrorContent();
          final next = times.nextPrayer;
          if (next == null) return _ErrorContent();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Islamic pattern decoration
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.location_on,
                                color: Colors.white54, size: 13),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                times.location,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  color: Colors.white54,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateHelper.getHijriDateString(DateTime.now()),
                          style: GoogleFonts.poppins(
                            color: AppColors.goldLight,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Prayer icon
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: next.color.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: next.color.withOpacity(0.4), width: 1.5),
                    ),
                    child: Center(
                      child: Text(next.icon,
                          style: const TextStyle(fontSize: 26)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Next Prayer',
                style: GoogleFonts.poppins(
                  color: Colors.white60,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        next.name,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          height: 1,
                        ),
                      ),
                      Text(
                        next.arabicName,
                        textDirection: TextDirection.rtl,
                        style: GoogleFonts.amiri(
                          color: Colors.white60,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        countdown,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                        ),
                      ),
                      Text(
                        DateHelper.formatTime(next.time),
                        style: GoogleFonts.poppins(
                          color: Colors.white54,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Mini prayer times row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: times.fivePrayers.map((p) {
                  final isNext2 = p.name == next.name;
                  return Column(
                    children: [
                      Text(
                        p.name,
                        style: GoogleFonts.poppins(
                          color: isNext2
                              ? AppColors.goldLight
                              : Colors.white38,
                          fontSize: 10,
                          fontWeight: isNext2
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        DateHelper.formatTime(p.time)
                            .replaceAll(' AM', '')
                            .replaceAll(' PM', ''),
                        style: GoogleFonts.poppins(
                          color: isNext2 ? Colors.white : Colors.white54,
                          fontSize: 11,
                          fontWeight: isNext2
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: isNext2
                              ? AppColors.goldLight
                              : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ],
          );
        },
        loading: () => const _LoadingContent(),
        error: (_, __) => _ErrorContent(),
      ),
    );
  }
}

class _LoadingContent extends StatelessWidget {
  const _LoadingContent();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 100,
      child: Center(
        child: CircularProgressIndicator(color: Colors.white54, strokeWidth: 2),
      ),
    );
  }
}

class _ErrorContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.location_off_outlined,
            color: Colors.white54, size: 32),
        const SizedBox(height: 8),
        Text(
          'Enable location to see prayer times',
          style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14),
        ),
      ],
    );
  }
}
