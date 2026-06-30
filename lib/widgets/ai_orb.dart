import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_gradients.dart';
import '../theme/app_shadows.dart';

class AIOrb extends StatefulWidget {
  final double size;

  const AIOrb({super.key, this.size = 96.0});

  @override
  State<AIOrb> createState() => _AIOrbState();
}

class _AIOrbState extends State<AIOrb> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 42), // 42 seconds for a common multiple of periods
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          // We map the 0..1 controller value to 2 * pi * frequency * t
          final elapsedSeconds = _controller.value * 42.0;

          // Layer 1 (Outer): period 3.5s, scale 1.0 to 1.15, opacity 0.6 to 0.9
          final t1 = (2 * pi / 3.5) * elapsedSeconds;
          final scale1 = 1.0 + 0.075 + 0.075 * sin(t1); // oscillates between 1.0 and 1.15
          final opacity1 = 0.75 + 0.15 * sin(t1);       // oscillates between 0.6 and 0.9

          // Layer 2 (Middle): period 2.4s, scale 1.0 to 1.05
          final t2 = (2 * pi / 2.4) * elapsedSeconds;
          final scale2 = 1.0 + 0.025 + 0.025 * sin(t2); // oscillates between 1.0 and 1.05

          // Layer 3 (Inner): period 2.0s, opacity 0.6 to 1.0
          final t3 = (2 * pi / 2.0) * elapsedSeconds;
          final opacity3 = 0.8 + 0.2 * sin(t3);         // oscillates between 0.6 and 1.0

          return Stack(
            alignment: Alignment.center,
            children: [
              // Layer 1: Outer glowing blur
              Transform.scale(
                scale: scale1,
                child: Opacity(
                  opacity: opacity1.clamp(0.0, 1.0),
                  child: Container(
                    width: widget.size,
                    height: widget.size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppGradients.primary,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.4),
                          blurRadius: widget.size * 0.25,
                          spreadRadius: widget.size * 0.05,
                        )
                      ],
                    ),
                  ),
                ),
              ),
              // Layer 2: Middle solid orb with glow shadow
              Transform.scale(
                scale: scale2,
                child: Container(
                  width: widget.size - 8,
                  height: widget.size - 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppGradients.primary,
                    boxShadow: AppShadows.glow,
                  ),
                ),
              ),
              // Layer 3: Inner white reflection/highlight
              Opacity(
                opacity: opacity3.clamp(0.0, 1.0),
                child: Container(
                  width: widget.size - 20,
                  height: widget.size - 20,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      center: Alignment(-0.35, -0.35),
                      radius: 0.7,
                      colors: [
                        Colors.white,
                        Colors.transparent,
                      ],
                      stops: [0.0, 0.7],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
