import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary - Deep Navy
  static const Color primary = Color(0xFF1B2B4B);
  static const Color primaryLight = Color(0xFF2D4270);
  static const Color primaryDark = Color(0xFF0F1C33);

  // Gold Accent
  static const Color gold = Color(0xFFC9A84C);
  static const Color goldLight = Color(0xFFE8C96A);
  static const Color goldDark = Color(0xFFA88530);

  // Islamic Green
  static const Color green = Color(0xFF2EAF7D);
  static const Color greenLight = Color(0xFF4CC99A);
  static const Color greenDark = Color(0xFF1D8F63);

  // Light surfaces
  static const Color background = Color(0xFFF7F8FC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color divider = Color(0xFFECEFF4);

  // Light text
  static const Color textPrimary = Color(0xFF1B2B4B);
  static const Color textSecondary = Color(0xFF8892A4);
  static const Color textHint = Color(0xFFB5BECA);

  // Dark surfaces
  static const Color darkBackground = Color(0xFF0D1421);
  static const Color darkSurface = Color(0xFF1A2540);
  static const Color darkCard = Color(0xFF243059);
  static const Color darkDivider = Color(0xFF2D3B5A);

  // Dark text
  static const Color darkTextPrimary = Color(0xFFF0F4FF);
  static const Color darkTextSecondary = Color(0xFF8892A4);

  // Semantic
  static const Color error = Color(0xFFE74C3C);
  static const Color warning = Color(0xFFF39C12);
  static const Color success = Color(0xFF2EAF7D);
  static const Color info = Color(0xFF3498DB);

  // Prayer specific
  static const Color fajrColor = Color(0xFF5B7DB1);
  static const Color sunriseColor = Color(0xFFE8A838);
  static const Color dhuhrColor = Color(0xFFF4C430);
  static const Color asrColor = Color(0xFF3498DB);
  static const Color maghribColor = Color(0xFFE96060);
  static const Color ishaColor = Color(0xFF7B68EE);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF1B2B4B), Color(0xFF2D4270)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient headerGradient = LinearGradient(
    colors: [Color(0xFF1B2B4B), Color(0xFF1D3461)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFBD9433), Color(0xFFE8C96A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient greenGradient = LinearGradient(
    colors: [Color(0xFF1D8F63), Color(0xFF2EAF7D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient nextPrayerGradient = LinearGradient(
    colors: [Color(0xFF1B2B4B), Color(0xFF243059), Color(0xFF1D3461)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
