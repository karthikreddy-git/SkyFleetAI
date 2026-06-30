import 'package:flutter/material.dart';

class AppShadows {
  // oklch(0.2 0.04 260 / 0.04) and oklch(0.2 0.04 260 / 0.06)
  static final List<BoxShadow> soft = [
    BoxShadow(
      color: const Color(0xFF2B2D31).withValues(alpha: 0.04),
      offset: const Offset(0, 1),
      blurRadius: 2,
    ),
    BoxShadow(
      color: const Color(0xFF2B2D31).withValues(alpha: 0.06),
      offset: const Offset(0, 8),
      blurRadius: 24,
    ),
  ];

  // 0 8px 32px oklch(0.2 0.04 260 / 0.08)
  static final List<BoxShadow> glass = [
    BoxShadow(
      color: const Color(0xFF2B2D31).withValues(alpha: 0.08),
      offset: const Offset(0, 8),
      blurRadius: 32,
    ),
  ];

  // 0 30px 60px -20px oklch(0.2 0.04 260 / 0.18)
  static final List<BoxShadow> float = [
    BoxShadow(
      color: const Color(0xFF2B2D31).withValues(alpha: 0.18),
      offset: const Offset(0, 30),
      blurRadius: 60,
      spreadRadius: -20,
    ),
  ];

  // 0 10px 40px oklch(0.62 0.22 256 / 0.35)
  static final List<BoxShadow> glow = [
    BoxShadow(
      color: const Color(0xFF2563EB).withValues(alpha: 0.35),
      offset: const Offset(0, 10),
      blurRadius: 40,
    ),
  ];
}
