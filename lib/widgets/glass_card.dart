import 'package:flutter/material.dart';
import '../theme/glass_theme.dart';
import '../theme/app_radius.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final String variant; // 'default' | 'strong'
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final BoxDecoration? customDecoration;

  const GlassCard({
    super.key,
    required this.child,
    this.variant = 'default',
    this.padding = const EdgeInsets.all(20.0),
    this.borderRadius,
    this.customDecoration,
  });

  @override
  Widget build(BuildContext context) {
    return GlassTheme.wrap(
      strong: variant == 'strong',
      borderRadius: borderRadius ?? AppRadius.xl,
      padding: padding,
      customDecoration: customDecoration,
      child: child,
    );
  }
}
