import 'dart:ui';
import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_shadows.dart';
import 'app_radius.dart';

class GlassTheme {
  static double getBlurSigma(bool strong) => strong ? 28.0 : 24.0;
  
  static BoxDecoration decoration({bool strong = false, BorderRadius? borderRadius}) {
    return BoxDecoration(
      color: strong ? AppColors.glassStrong : AppColors.glass,
      borderRadius: borderRadius ?? AppRadius.xl,
      border: Border.all(
        color: AppColors.glassBorder,
        width: 1.0,
      ),
      boxShadow: AppShadows.glass,
    );
  }

  static Widget wrap({
    required Widget child,
    bool strong = false,
    BorderRadius? borderRadius,
    EdgeInsetsGeometry? padding,
    BoxDecoration? customDecoration,
  }) {
    final r = borderRadius ?? AppRadius.xl;
    return Container(
      decoration: customDecoration ?? decoration(strong: strong, borderRadius: r),
      child: ClipRRect(
        borderRadius: r,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: getBlurSigma(strong),
            sigmaY: getBlurSigma(strong),
          ),
          child: Padding(
            padding: padding ?? EdgeInsets.zero,
            child: child,
          ),
        ),
      ),
    );
  }
}
