import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_gradients.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/app_typography.dart';
import 'glass_card.dart';

class BottomNavItem {
  final String label;
  final IconData icon;
  
  const BottomNavItem({required this.label, required this.icon});
}

class BottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  static const List<BottomNavItem> items = [
    BottomNavItem(label: 'Home', icon: Icons.home_rounded),
    BottomNavItem(label: 'Track', icon: Icons.near_me_rounded),
    BottomNavItem(label: 'AI', icon: Icons.auto_awesome_rounded),
    BottomNavItem(label: 'Alerts', icon: Icons.notifications_rounded),
    BottomNavItem(label: 'Profile', icon: Icons.person_rounded),
  ];

  const BottomNav({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 448.0),
        child: Container(
          margin: EdgeInsets.only(
            left: 16.0,
            right: 16.0,
            bottom: MediaQuery.of(context).padding.bottom > 0
                ? MediaQuery.of(context).padding.bottom + 4
                : 16.0,
          ),
          child: GlassCard(
            variant: 'strong',
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
            borderRadius: AppRadius.xxxl,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(items.length, (index) {
                final item = items[index];
                final isActive = index == selectedIndex;

                return Expanded(
                  child: GestureDetector(
                    onTap: () => onTap(index),
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeInOut,
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      decoration: isActive
                          ? BoxDecoration(
                              gradient: AppGradients.primary,
                              borderRadius: BorderRadius.circular(100),
                              boxShadow: AppShadows.glow,
                            )
                          : const BoxDecoration(),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            item.icon,
                            size: 22,
                            color: isActive
                                ? AppColors.primaryForeground
                                : AppColors.mutedForeground,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.label,
                            style: AppTypography.sans(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: isActive
                                  ? AppColors.primaryForeground
                                  : AppColors.mutedForeground,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
