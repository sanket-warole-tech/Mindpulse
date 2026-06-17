// ============================================================
// MindPulse - Mental Health Monitoring App
// Module: App Theme
// This file defines all colors, text styles and theme data
// used throughout the MindPulse app for consistent design.
// Author: Sanket
// ============================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ── Main Colors ──────────────────────────────────────────
  static const Color primaryColor = Color(0xFF6C63FF);
  static const Color secondaryColor = Color(0xFF03DAC6);
  static const Color backgroundColor = Color(0xFF0F0F1A);
  static const Color cardColor = Color(0xFF1E1E2E);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B0C0);
  static const Color positiveColor = Color(0xFF4CAF50);
  static const Color warningColor = Color(0xFFFF9800);
  static const Color dangerColor = Color(0xFFE53935);
  static const Color mildColor = Color(0xFFFFEB3B);

  // ── Mood Colors ───────────────────────────────────────────
  static const Color moodPositive = Color(0xFF4CAF50);
  static const Color moodStable = Color(0xFF2196F3);
  static const Color moodUnsettled = Color(0xFFFF9800);
  static const Color moodDistressed = Color(0xFFE53935);
  static const Color moodCritical = Color(0xFF9C27B0);

  // ── Get color based on mood label ─────────────────────────
  static Color getMoodColor(String mood) {
    switch (mood.toLowerCase()) {
      case 'positive':
        return moodPositive;
      case 'stable':
        return moodStable;
      case 'unsettled':
        return moodUnsettled;
      case 'distressed':
        return moodDistressed;
      case 'critical':
        return moodCritical;
      default:
        return moodStable;
    }
  }

  // ── Get color based on severity label ─────────────────────
  static Color getSeverityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'minimal':
      case 'low':
      case 'positive':
        return positiveColor;
      case 'mild':
      case 'neutral':
        return mildColor;
      case 'moderate':
        return warningColor;
      case 'severe':
      case 'very high':
      case 'very low':
        return dangerColor;
      default:
        return textSecondary;
    }
  }

  // ── Main App Theme ────────────────────────────────────────
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      colorScheme: const ColorScheme.dark(
        primary: primaryColor,
        secondary: secondaryColor,
        surface: cardColor,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(const TextTheme(
        displayLarge: TextStyle(
            color: textPrimary, fontSize: 32, fontWeight: FontWeight.bold),
        displayMedium: TextStyle(
            color: textPrimary, fontSize: 24, fontWeight: FontWeight.bold),
        bodyLarge: TextStyle(color: textPrimary, fontSize: 16),
        bodyMedium: TextStyle(color: textSecondary, fontSize: 14),
      )),
      cardTheme: CardTheme(
          color: cardColor,
          elevation: 4,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
      elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: textPrimary,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)))),
      appBarTheme: const AppBarTheme(
          backgroundColor: backgroundColor,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
              color: textPrimary, fontSize: 20, fontWeight: FontWeight.bold),
          iconTheme: IconThemeData(color: textPrimary)),
    );
  }
}
