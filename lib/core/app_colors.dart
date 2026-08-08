import 'package:flutter/material.dart';

class AppColors {
  // Backgrounds
  static const Color background = Color(0xFF071429);
  static const Color surface = Color(0xFF0B1F3A);
  static const Color border = Color(0xFF1A3A5C);

  // Accents
  static const Color primary = Color(0xFFF97316); // Orange
  static const Color secondary = Color(0xFF00B4D8); // Teal
  static const Color success = Color(0xFF06D6A0); // Green
  static const Color danger = Color(0xFFEF476F); // Red
  static const Color warning = Color(0xFFFFD166); // Yellow

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8FA3B8);

  // Attendance thresholds
  static Color attendanceColor(double percent) {
    if (percent >= 80) return success;
    if (percent >= 75) return primary;
    return danger;
  }
}
