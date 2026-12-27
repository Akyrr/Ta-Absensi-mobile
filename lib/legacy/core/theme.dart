import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  AppColors._();

  static const ink = Color(0xFF26222E);
  static const inkSoft = Color(0xFF38323F);
  static const bg = Color(0xFFF5F0EF);
  static const line = Color(0xFFE6E0DF);
  static const muted = Color(0xFF6E6A75);
  static const blush = Color(0xFFF1E6E6);

  static const green = Color(0xFF2F7D52);
  static const greenSoft = Color(0xFFE4F2E9);

  static const red = Color(0xFFB3413B);
  static const redSoft = Color(0xFFF6E3E1);
  static const toastRed = Color(0xFFB5524C);

  static const amber = Color(0xFFB9852B);

  static const sand = Color(0xFFF1E8DC);
  static const sandIcon = Color(0xFF8A6A3B);

  /// Latar di luar "bingkai HP" saat dibuka di browser desktop.
  static const outside = Color(0xFFE9E2E1);
}

class AppTheme {
  AppTheme._();

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.ink,
        surface: Colors.white,
      ),
    );
    return base.copyWith(
      textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme)
          .apply(bodyColor: AppColors.ink, displayColor: AppColors.ink),
    );
  }
}
