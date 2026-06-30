import 'package:flutter/material.dart';
import '../providers/location_config.dart';
import '../providers/location_provider.dart';
import '../services/geocoding_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/app_typography.dart';
import '../widgets/ai_orb.dart';
import '../widgets/glass_card.dart';
import '../widgets/sparkline.dart';
import '../widgets/vehicle_card.dart';
import 'page_shell.dart';
import 'trips_analytics_screen.dart';

class DashboardScreen extends StatefulWidget {
  final int selectedTab;
  final ValueChanged<int> onTabSelected;

  const DashboardScreen({
    super.key,
    required this.selectedTab,
    required this.onTabSelected,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _statusMessage = 'Waiting for live vehicle location...';
  late final LocationProvider _locationProvider;

  @override
  void initState() {
    super.initState();
    _locationProvider = LocationConfig.getProvider();
    _locationProvider.addListener(_onLocationUpdated);
    _updateStatusMessage();
  }

  @override
  void dispose() {
    _locationProvider.removeListener(_onLocationUpdated);
    super.dispose();
  }

  void _onLocationUpdated() {
    _updateStatusMessage();
  }

  Future<void> _updateStatusMessage() async {
    final loc = _locationProvider.currentLocation;
    if (loc == null) {
      if (mounted && _statusMessage != 'Waiting for live vehicle location...') {
        setState(() {
          _statusMessage = 'Waiting for live vehicle location...';
        });
      }
      return;
    }

    final locationName = await GeocodingService.reverseGeocode(loc.position);
    final String newMessage;
    if (loc.speed <= 2.0) {
      newMessage = 'Your Triber is parked at $locationName';
    } else {
      newMessage = 'Your Triber is moving near $locationName';
    }

    if (mounted && _statusMessage != newMessage) {
      setState(() {
        _statusMessage = newMessage;
      });
    }
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 17) {
      return 'Good Afternoon';
    } else {
      return 'Good Evening';
    }
  }

  final List<Map<String, dynamic>> _stats = [
    {
      'label': 'Distance',
      'value': '126',
      'unit': 'km',
      'icon': Icons.route_rounded,
      'color': AppColors.primary
    },
    {
      'label': 'Drive time',
      'value': '3h 12m',
      'unit': '',
      'icon': Icons.schedule_rounded,
      'color': AppColors.accentPurple
    },
    {
      'label': 'Trips',
      'value': '08',
      'unit': '',
      'icon': Icons.trip_origin_rounded,
      'color': AppColors.success
    },
    {
      'label': 'Fuel used',
      'value': '9.4',
      'unit': 'L',
      'icon': Icons.local_gas_station_rounded,
      'color': AppColors.warning
    },
  ];

  final List<Map<String, dynamic>> _quickActions = [
    {'icon': Icons.lock_rounded, 'label': 'Lock', 'color': AppColors.primary},
    {'icon': Icons.ac_unit_rounded, 'label': 'AC', 'color': AppColors.accentPurple},
    {'icon': Icons.volume_up_rounded, 'label': 'Horn', 'color': AppColors.warning},
    {'icon': Icons.emergency_rounded, 'label': 'SOS', 'color': AppColors.danger},
  ];

  void _showNotification(String message, String description) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        content: GlassCard(
          variant: 'strong',
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          borderRadius: AppRadius.md,
          child: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      message,
                      style: AppTypography.sans(fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      description,
                      style: AppTypography.sans(fontSize: 11, color: AppColors.mutedForeground),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageShell(
      title: '${_getGreeting()}, Raghu',
      subtitle: _statusMessage,
      selectedIndex: widget.selectedTab,
      onTabSelected: widget.onTabSelected,
      action: TactileButton(
        onTap: () {
          _showNotification('Notifications', 'No new alerts at this moment.');
        },
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.glassStrong,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.glassBorder, width: 1),
            boxShadow: AppShadows.soft,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(
                Icons.notifications_rounded,
                color: AppColors.foreground,
                size: 22,
              ),
              Positioned(
                right: 13,
                top: 13,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.danger,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Vehicle Card
          TactileButton(
            onTap: () {
              _showNotification('Renault Triber', 'Opening vehicle details...');
            },
            child: const VehicleCard(),
          ),

          // 2. Today's Overview
          const SectionTitle("Today's overview"),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.4,
            ),
            itemCount: _stats.length,
            itemBuilder: (context, index) {
              final stat = _stats[index];
              return TactileButton(
                onTap: () {
                  if (stat['label'] == 'Distance' || stat['label'] == 'Driving Score') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => TripsAnalyticsScreen(
                          selectedTab: widget.selectedTab,
                          onTabSelected: widget.onTabSelected,
                        ),
                      ),
                    );
                  } else {
                    _showNotification(stat['label'], 'Navigating to ${stat['label']} details...');
                  }
                },
                child: GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(
                            stat['icon'] as IconData,
                            color: stat['color'] as Color,
                            size: 20,
                          ),
                          Text(
                            (stat['label'] as String).toUpperCase(),
                            style: AppTypography.uppercaseLabel.copyWith(fontSize: 9),
                          ),
                        ],
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            stat['value'] as String,
                            style: AppTypography.display(fontSize: 24, fontWeight: FontWeight.w600),
                          ),
                          if ((stat['unit'] as String).isNotEmpty) ...[
                            const SizedBox(width: 4),
                            Text(
                              stat['unit'] as String,
                              style: AppTypography.sans(fontSize: 12, color: AppColors.mutedForeground),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // 3. Driving Trend
          const SectionTitle("Driving trend · 7 days"),
          TactileButton(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TripsAnalyticsScreen(
                    selectedTab: widget.selectedTab,
                    onTabSelected: widget.onTabSelected,
                  ),
                ),
              );
            },
            child: GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Daily distance',
                            style: AppTypography.sans(fontSize: 12, color: AppColors.mutedForeground, fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '842 km',
                            style: AppTypography.display(fontSize: 24, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text(
                          '+12.4%',
                          style: AppTypography.sans(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.success,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Sparkline(
                    data: [40.0, 65.0, 50.0, 90.0, 70.0, 110.0, 126.0],
                    color: AppColors.primary,
                    height: 56,
                  ),
                ],
              ),
            ),
          ),

          // 4. AI Recommendation
          const SectionTitle("AI recommendation"),
          TactileButton(
            onTap: () {
              _showNotification('SkyFleet Copilot', 'Opening AI Copilot...');
            },
            child: GlassCard(
              padding: const EdgeInsets.all(20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AIOrb(size: 56),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SkyFleet Copilot'.toUpperCase(),
                          style: AppTypography.uppercaseLabel.copyWith(
                            color: AppColors.primary,
                            fontSize: 9,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Tyre pressure on the front-left has dropped 3 PSI this week. Consider a refill before tomorrow's drive to Hyderabad.",
                          style: AppTypography.sans(fontSize: 13, height: 1.45),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Open copilot',
                              style: AppTypography.sans(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              size: 14,
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 5. Quick Actions
          const SectionTitle("Quick actions"),
          Row(
            children: List.generate(_quickActions.length, (index) {
              final action = _quickActions[index];
              return Expanded(
                child: Row(
                  children: [
                    if (index > 0) const SizedBox(width: 12),
                    Expanded(
                      child: TactileButton(
                        onTap: () {
                          _showNotification(
                            '${action['label']} triggered',
                            'Command sent to AP40 MA 0321',
                          );
                        },
                        child: GlassCard(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          borderRadius: AppRadius.lg,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                action['icon'] as IconData,
                                color: action['color'] as Color,
                                size: 24,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                action['label'] as String,
                                style: AppTypography.sans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),

          // 6. Vehicle Health
          const SectionTitle("Vehicle health"),
          GlassCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: const [
                HealthBar(
                  label: 'Engine',
                  status: 'Optimal',
                  percentage: 0.96,
                  color: AppColors.success,
                ),
                Divider(height: 12, color: Colors.transparent),
                HealthBar(
                  label: 'Brakes',
                  status: 'Service in 1,240 km',
                  percentage: 0.72,
                  color: AppColors.warning,
                ),
                Divider(height: 12, color: Colors.transparent),
                HealthBar(
                  label: 'Tyres',
                  status: 'Front-left low',
                  percentage: 0.58,
                  color: AppColors.danger,
                ),
                Divider(height: 12, color: Colors.transparent),
                HealthBar(
                  label: 'Battery',
                  status: 'Healthy',
                  percentage: 0.92,
                  color: AppColors.success,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Tactile Button Helper
class TactileButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const TactileButton({super.key, required this.child, required this.onTap});

  @override
  State<TactileButton> createState() => _TactileButtonState();
}

class _TactileButtonState extends State<TactileButton> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.96),
      onTapUp: (_) => setState(() => _scale = 1.0),
      onTapCancel: () => setState(() => _scale = 1.0),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 100),
        child: widget.child,
      ),
    );
  }
}

// Health Bar Row Helper
class HealthBar extends StatelessWidget {
  final String label;
  final String status;
  final double percentage; // 0.0 to 1.0
  final Color color;

  const HealthBar({
    super.key,
    required this.label,
    required this.status,
    required this.percentage,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: AppTypography.sans(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            Text(
              status,
              style: AppTypography.sans(fontSize: 11, color: AppColors.mutedForeground),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 6,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.foreground.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(100),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.0, end: percentage),
                duration: const Duration(milliseconds: 1000),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: constraints.maxWidth * value,
                      height: 6,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(100),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
