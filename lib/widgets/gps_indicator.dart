import 'package:flutter/material.dart';
import '../providers/location_provider.dart';
import '../providers/location_config.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class GpsIndicator extends StatefulWidget {
  const GpsIndicator({super.key});

  @override
  State<GpsIndicator> createState() => _GpsIndicatorState();
}

class _GpsIndicatorState extends State<GpsIndicator> with SingleTickerProviderStateMixin {
  late final LocationProvider _locationProvider;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _locationProvider = LocationConfig.getProvider();
    _locationProvider.addListener(_onLocationUpdated);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _locationProvider.removeListener(_onLocationUpdated);
    _pulseController.dispose();
    super.dispose();
  }

  void _onLocationUpdated() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = _locationProvider.gpsStatus;
    final isSearching = _locationProvider.isInitializing || status == GpsStatus.searching;
    final error = _locationProvider.error;
    final isPermissionRequired = error == 'permission_denied' || error == 'permission_denied_forever';

    Color dotColor = const Color(0xFF10B981);
    String text = 'GPS';

    if (isPermissionRequired) {
      dotColor = Colors.redAccent;
      text = 'GPS';
    } else if (isSearching) {
      dotColor = Colors.amber;
      text = 'GPS';
    } else if (status == GpsStatus.connected) {
      dotColor = const Color(0xFF10B981);
      text = 'GPS';
    } else if (status == GpsStatus.lost) {
      dotColor = const Color(0xFF10B981); // Keep it green/emerald silently using last known location
      text = 'GPS';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.18),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Pulsing Dot
            AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Opacity(
                  opacity: _pulseAnimation.value,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: dotColor.withValues(alpha: 0.6),
                          blurRadius: 6,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(width: 8),
            Text(
              text,
              style: AppTypography.sans(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.foreground.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
