import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTypography {
  // Display Font (Outfit)
  static TextStyle display({
    double fontSize = 24.0,
    FontWeight fontWeight = FontWeight.w600,
    Color color = AppColors.foreground,
    double? height,
  }) {
    return GoogleFonts.outfit(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: -0.02 * fontSize,
      height: height,
    );
  }

  // Sans Font (Inter)
  static TextStyle sans({
    double fontSize = 14.0,
    FontWeight fontWeight = FontWeight.normal,
    Color color = AppColors.foreground,
    double? height,
  }) {
    return GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }

  // Presets
  static TextStyle get h1 => display(fontSize: 30.0, fontWeight: FontWeight.w600, height: 1.2);
  static TextStyle get h2 => display(fontSize: 24.0, fontWeight: FontWeight.w600, height: 1.25);
  static TextStyle get h3 => display(fontSize: 20.0, fontWeight: FontWeight.w600, height: 1.3);
  
  static TextStyle get bodyLarge => sans(fontSize: 16.0, fontWeight: FontWeight.normal, height: 1.5);
  static TextStyle get bodyMedium => sans(fontSize: 14.0, fontWeight: FontWeight.normal, height: 1.5);
  static TextStyle get bodySmall => sans(fontSize: 12.0, fontWeight: FontWeight.normal, color: AppColors.mutedForeground, height: 1.4);
  
  static TextStyle get labelLarge => sans(fontSize: 14.0, fontWeight: FontWeight.w500);
  static TextStyle get labelMedium => sans(fontSize: 12.0, fontWeight: FontWeight.w500);
  static TextStyle get labelSmall => sans(fontSize: 11.0, fontWeight: FontWeight.w500);
  
  static TextStyle get uppercaseLabel => sans(
    fontSize: 10.0,
    fontWeight: FontWeight.w600,
    color: AppColors.mutedForeground,
  ).copyWith(letterSpacing: 1.6);
}

