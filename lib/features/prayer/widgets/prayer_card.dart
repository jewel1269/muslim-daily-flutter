import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_helper.dart';
import '../../../data/models/prayer_model.dart';

class PrayerCard extends StatelessWidget {
  final PrayerEntry prayer;
  final bool isNext;

  const PrayerCard({super.key, required this.prayer, this.isNext = false});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isNext) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          gradient: AppColors.nextPrayerGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: prayer.color.withOpacity(0.25),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: prayer.color.withOpacity(0.5), width: 1.5),
              ),
              child: Center(
                child: Text(prayer.icon, style: const TextStyle(fontSize: 24)),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    prayer.name,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    prayer.arabicName,
                    style: GoogleFonts.amiri(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  DateHelper.formatTime(prayer.time),
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: AppColors.gold.withOpacity(0.5)),
                  ),
                  child: Text(
                    'Next',
                    style: GoogleFonts.poppins(
                      color: AppColors.goldLight,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    // Regular card
    final isPast = prayer.isPast;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkDivider : AppColors.divider,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: prayer.color.withOpacity(isPast ? 0.08 : 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                prayer.icon,
                style: TextStyle(
                  fontSize: 20,
                  color: isPast ? null : null,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  prayer.name,
                  style: GoogleFonts.poppins(
                    color: isDark
                        ? (isPast
                            ? AppColors.darkTextSecondary
                            : AppColors.darkTextPrimary)
                        : (isPast
                            ? AppColors.textSecondary
                            : AppColors.textPrimary),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  prayer.arabicName,
                  style: GoogleFonts.amiri(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                DateHelper.formatTime(prayer.time),
                style: GoogleFonts.poppins(
                  color: isPast
                      ? AppColors.textSecondary
                      : prayer.color,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (isPast)
                Text(
                  'Passed',
                  style: GoogleFonts.poppins(
                    color: AppColors.textHint,
                    fontSize: 11,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
