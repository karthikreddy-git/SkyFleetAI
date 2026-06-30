import 'package:flutter/material.dart';

class AppColors {
  static const Color background = Color(0xFFF8F9FC); // oklch(0.985 0.003 250)
  static const Color foreground = Color(0xFF1F242D); // oklch(0.18 0.02 260)
  
  static const Color card = Color(0xFFFFFFFF);
  static const Color cardForeground = Color(0xFF1F242D);
  
  static const Color primary = Color(0xFF2563EB); // oklch(0.62 0.22 256)
  static const Color primaryForeground = Color(0xFFFFFFFF);
  static const Color primaryGlow = Color(0xFF60A5FA); // oklch(0.74 0.18 256)
  
  static const Color accentPurple = Color(0xFF8B5CF6); // oklch(0.62 0.22 300)
  
  static const Color success = Color(0xFF10B981); // oklch(0.72 0.18 152)
  static const Color warning = Color(0xFFF59E0B); // oklch(0.78 0.17 70)
  static const Color danger = Color(0xFFEF4444); // oklch(0.63 0.24 27)
  static const Color destructive = Color(0xFFEF4444);
  
  static const Color secondary = Color(0xFFF1F5F9);
  static const Color secondaryForeground = Color(0xFF22252A);
  
  static const Color muted = Color(0xFFE2E8F0);
  static const Color mutedForeground = Color(0xFF64748B);
  
  static const Color accent = Color(0xFFE2E8F0);
  static const Color accentForeground = Color(0xFF1F242D);
  
  static const Color border = Color(0xFFE2E8F0);
  static const Color input = Color(0xFFF1F5F9);
  static const Color ring = Color(0x802563EB); // oklch(0.62 0.22 256 / 0.5)

  // Glass tokens
  static final Color glass = Colors.white.withValues(alpha: 0.62);
  static final Color glassStrong = Colors.white.withValues(alpha: 0.82);
  static final Color glassBorder = Colors.white.withValues(alpha: 0.85);
}
