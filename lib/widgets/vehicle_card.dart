import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/app_typography.dart';
import 'glass_card.dart';
import 'progress_ring.dart';

class VehicleCard extends StatefulWidget {
  const VehicleCard({super.key});

  @override
  State<VehicleCard> createState() => _VehicleCardState();
}

class _VehicleCardState extends State<VehicleCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _floatAnimation;
  late Animation<double> _breatheAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: 0.0, end: -8.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _breatheAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: AppRadius.xxl,
        boxShadow: AppShadows.float,
      ),
      child: GlassCard(
        variant: 'strong',
        padding: const EdgeInsets.all(20.0),
        borderRadius: AppRadius.xxl,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Top-right gradient glow matching the CSS absolute -right-10 -top-10
            Positioned(
              right: -50,
              top: -50,
              child: Container(
                width: 192,
                height: 192,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primary.withValues(alpha: 0.22),
                      AppColors.accentPurple.withValues(alpha: 0.12),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.5, 1.0],
                  ),
                ),
              ),
            ),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Live status indicator
                        Row(
                          children: [
                            AnimatedBuilder(
                              animation: _breatheAnimation,
                              builder: (context, child) {
                                return Opacity(
                                  opacity: _breatheAnimation.value,
                                  child: Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: AppColors.success,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Live · Engine on',
                              style: AppTypography.sans(
                                fontSize: 10.0,
                                fontWeight: FontWeight.w600,
                                color: AppColors.success,
                              ).copyWith(letterSpacing: 1.2),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Renault Triber',
                          style: AppTypography.display(
                            fontSize: 24.0,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.foreground.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            'AP40 MA 0321',
                            style: AppTypography.sans(
                              fontSize: 11.0,
                              fontWeight: FontWeight.w500,
                              color: AppColors.mutedForeground,
                            ).copyWith(letterSpacing: 0.5),
                          ),
                        ),
                      ],
                    ),
                    // Tune button
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.glass,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.glassBorder, width: 1),
                        boxShadow: AppShadows.soft,
                      ),
                      child: const Icon(
                        Icons.tune_rounded,
                        size: 20,
                        color: AppColors.foreground,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Floating Car Image with shadow
                SizedBox(
                  height: 156,
                  width: double.infinity,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Animated shadow under the car
                      AnimatedBuilder(
                        animation: _controller,
                        builder: (context, child) {
                          final scale = 1.0 - (_floatAnimation.value / -8.0) * 0.15;
                          final opacity = 0.2 - (_floatAnimation.value / -8.0) * 0.08;
                          return Positioned(
                            bottom: 8,
                            child: Opacity(
                              opacity: opacity.clamp(0.0, 1.0),
                              child: Transform.scale(
                                scale: scale,
                                child: Container(
                                  width: 170,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.25),
                                    borderRadius: const BorderRadius.all(Radius.elliptical(170, 12)),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.4),
                                        blurRadius: 10,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      // Floating Car Image
                      AnimatedBuilder(
                        animation: _floatAnimation,
                        builder: (context, child) {
                          return Transform.translate(
                            offset: Offset(0, _floatAnimation.value),
                            child: child,
                          );
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Image.asset(
                            'assets/images/triber.png',
                            width: 230,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Progress Rings Row
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 1),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          ProgressRing(
                            value: 78,
                            size: 68,
                            label: 'Fuel',
                            color: AppColors.primary,
                            sublabel: '%',
                          ),
                          ProgressRing(
                            value: 92,
                            size: 68,
                            label: 'Battery',
                            color: AppColors.success,
                            sublabel: '%',
                          ),
                          ProgressRing(
                            value: 62,
                            size: 68,
                            label: 'Speed',
                            color: AppColors.accentPurple,
                            sublabel: 'KMPH',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
