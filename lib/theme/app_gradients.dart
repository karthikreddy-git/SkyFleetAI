import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppGradients {
  static const LinearGradient primary = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.primary,
      AppColors.accentPurple,
    ],
  );
}

class MeshBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Fill background
    final paintBg = Paint()..color = AppColors.background;
    canvas.drawRect(Offset.zero & size, paintBg);

    // 1. Radial gradient at 20% 10%
    // oklch(0.85 0.12 256 / 0.45) -> Soft bright blue
    final rect1 = Rect.fromCircle(
      center: Offset(size.width * 0.2, size.height * 0.1),
      radius: size.width * 0.7,
    );
    final paint1 = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF3B82F6).withValues(alpha: 0.18),
          const Color(0xFF3B82F6).withValues(alpha: 0.0),
        ],
      ).createShader(rect1);
    canvas.drawRect(Offset.zero & size, paint1);

    // 2. Radial gradient at 80% 0%
    // oklch(0.88 0.1 300 / 0.4) -> Soft bright purple
    final rect2 = Rect.fromCircle(
      center: Offset(size.width * 0.8, 0),
      radius: size.width * 0.7,
    );
    final paint2 = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFA855F7).withValues(alpha: 0.16),
          const Color(0xFFA855F7).withValues(alpha: 0.0),
        ],
      ).createShader(rect2);
    canvas.drawRect(Offset.zero & size, paint2);

    // 3. Radial gradient at 0% 100%
    // oklch(0.9 0.09 200 / 0.35) -> Soft bright cyan/teal
    final rect3 = Rect.fromCircle(
      center: Offset(0, size.height),
      radius: size.width * 0.7,
    );
    final paint3 = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF06B6D4).withValues(alpha: 0.12),
          const Color(0xFF06B6D4).withValues(alpha: 0.0),
        ],
      ).createShader(rect3);
    canvas.drawRect(Offset.zero & size, paint3);

    // 4. Radial gradient at 100% 90%
    // oklch(0.88 0.1 320 / 0.35) -> Soft bright pink/magenta
    final rect4 = Rect.fromCircle(
      center: Offset(size.width, size.height * 0.9),
      radius: size.width * 0.7,
    );
    final paint4 = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFEC4899).withValues(alpha: 0.12),
          const Color(0xFFEC4899).withValues(alpha: 0.0),
        ],
      ).createShader(rect4);
    canvas.drawRect(Offset.zero & size, paint4);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class MeshBackground extends StatelessWidget {
  final Widget child;

  const MeshBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: MeshBackgroundPainter(),
      child: child,
    );
  }
}
