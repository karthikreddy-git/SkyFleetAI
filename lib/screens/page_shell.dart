import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_gradients.dart';
import '../theme/app_typography.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/gps_indicator.dart';

class PageShell extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? action;
  final int selectedIndex;
  final ValueChanged<int>? onTabSelected;

  const PageShell({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
    this.action,
    this.selectedIndex = 0,
    this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MeshBackground(
        child: Stack(
          children: [
            // Scrollable Content
            Positioned.fill(
              child: SafeArea(
                bottom: false, // Bottom padding is handled by the floating bottom nav
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.only(
                    left: 20.0,
                    right: 20.0,
                    top: 20.0,
                    bottom: 120.0, // Extra space at the bottom for floating nav
                  ),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 448.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header Section
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      title,
                                      style: AppTypography.h1,
                                    ),
                                    if (subtitle != null) ...[
                                      const SizedBox(height: 6),
                                      Text(
                                        subtitle!,
                                        style: AppTypography.bodyMedium.copyWith(
                                          color: AppColors.mutedForeground,
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 10),
                                    const GpsIndicator(),
                                  ],
                                ),
                              ),
                              if (action != null) ...[
                                const SizedBox(width: 12),
                                action!,
                              ],
                            ],
                          ),
                          const SizedBox(height: 20),
                          
                          // Body with Entrance Animation (Fade + Slide Up)
                          TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0.0, end: 1.0),
                            duration: const Duration(milliseconds: 400),
                            curve: Curves.easeOutCubic,
                            builder: (context, val, childWidget) {
                              return Opacity(
                                opacity: val,
                                child: Transform.translate(
                                  offset: Offset(0, 12 * (1.0 - val)),
                                  child: childWidget,
                                ),
                              );
                            },
                            child: child,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Floating Bottom Navigation Bar
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: BottomNav(
                selectedIndex: selectedIndex,
                onTap: onTabSelected ?? (index) {},
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  final EdgeInsetsGeometry margin;

  const SectionTitle(
    this.text, {
    super.key,
    this.margin = const EdgeInsets.only(top: 24.0, bottom: 12.0),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin,
      child: Text(
        text.toUpperCase(),
        style: AppTypography.uppercaseLabel,
      ),
    );
  }
}
