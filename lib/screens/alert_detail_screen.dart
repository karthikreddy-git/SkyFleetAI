import 'package:flutter/material.dart';
import '../models/alert_model.dart';
import '../providers/alert_config.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/app_typography.dart';
import '../widgets/glass_card.dart';

class AlertDetailScreen extends StatelessWidget {
  final VehicleAlert alert;

  const AlertDetailScreen({super.key, required this.alert});

  Color _getPriorityColor(AlertPriority priority) {
    switch (priority) {
      case AlertPriority.critical:
        return AppColors.destructive;
      case AlertPriority.high:
        return AppColors.warning;
      case AlertPriority.medium:
        return AppColors.primary;
      case AlertPriority.low:
        return AppColors.success;
    }
  }

  String _getPriorityText(AlertPriority priority) {
    switch (priority) {
      case AlertPriority.critical:
        return 'Critical';
      case AlertPriority.high:
        return 'High';
      case AlertPriority.medium:
        return 'Medium';
      case AlertPriority.low:
        return 'Low';
    }
  }

  String _getSuggestedAction(String type, AlertPriority priority) {
    final cleanType = type.toLowerCase();
    if (cleanType.contains('overspeed')) {
      return 'Reduce your speed immediately. Keep the vehicle below the local limit (80 km/h) to ensure safety and avoid traffic penalties.';
    }
    if (cleanType.contains('geofence')) {
      return 'Check the live map under the "Track" tab to verify the vehicle\'s path. Contact the driver to confirm if this exit was planned.';
    }
    if (cleanType.contains('battery')) {
      return 'If battery is low, start the engine and drive for at least 20 minutes to allow the alternator to recharge. Minimize electrical usage while parked.';
    }
    if (cleanType.contains('maintenance') || cleanType.contains('service')) {
      return 'Schedule a routine maintenance appointment at your nearest Renault service center. Regular oil and filter changes prolong engine life.';
    }
    if (cleanType.contains('ignition')) {
      return 'Verify if this engine startup was authorized. If you suspect unauthorized access, use the tracking screen to monitor location and contact authorities.';
    }
    if (cleanType.contains('gps')) {
      return 'If GPS signal is lost, ensure the vehicle is not parked in an underground garage or area with high metallic interference. Move to an open area.';
    }
    return 'Perform a standard system check on the vehicle. If the alert remains active, contact SkyFleet technical support for diagnostics.';
  }

  @override
  Widget build(BuildContext context) {
    final priorityColor = _getPriorityColor(alert.priority);
    final suggestedAction = _getSuggestedAction(alert.type, alert.priority);

    // Automatically mark the alert as read when opened
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AlertConfig.getProvider().markAsRead(alert.id);
    });

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.foreground),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Alert Details',
          style: AppTypography.display(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF0F4FF),
              Color(0xFFF9FAFC),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Priority & Category Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: priorityColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: priorityColor.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: priorityColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _getPriorityText(alert.priority).toUpperCase(),
                            style: AppTypography.sans(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: priorityColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      alert.category.name.toUpperCase(),
                      style: AppTypography.uppercaseLabel.copyWith(
                        fontSize: 10,
                        color: AppColors.mutedForeground,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Alert Title & Icon
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: priorityColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: priorityColor.withValues(alpha: 0.2)),
                      ),
                      child: Center(
                        child: Icon(
                          _getIconData(alert.icon),
                          color: priorityColor,
                          size: 24,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            alert.title,
                            style: AppTypography.display(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatDateTime(alert.timestamp),
                            style: AppTypography.sans(
                              fontSize: 12,
                              color: AppColors.mutedForeground,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Description Card
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    boxShadow: AppShadows.soft,
                    borderRadius: AppRadius.lg,
                  ),
                  child: GlassCard(
                    variant: 'strong',
                    padding: const EdgeInsets.all(18),
                    borderRadius: AppRadius.lg,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'EVENT DESCRIPTION',
                          style: AppTypography.uppercaseLabel.copyWith(
                            fontSize: 9,
                            color: AppColors.mutedForeground,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          alert.description,
                          style: AppTypography.sans(
                            fontSize: 14,
                            color: AppColors.foreground,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_rounded,
                              color: AppColors.mutedForeground,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                alert.location,
                                style: AppTypography.sans(
                                  fontSize: 13,
                                  color: AppColors.foreground,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Telemetry Snapshot
                Text(
                  'TELEMETRY SNAPSHOT',
                  style: AppTypography.uppercaseLabel.copyWith(
                    fontSize: 10,
                    color: AppColors.mutedForeground,
                  ),
                ),
                const SizedBox(height: 8),
                _buildTelemetryGrid(),

                const SizedBox(height: 24),

                // Suggested Action
                Text(
                  'RECOMMENDED ACTION',
                  style: AppTypography.uppercaseLabel.copyWith(
                    fontSize: 10,
                    color: AppColors.mutedForeground,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    boxShadow: AppShadows.soft,
                    borderRadius: AppRadius.lg,
                  ),
                  child: GlassCard(
                    variant: 'strong',
                    padding: const EdgeInsets.all(18),
                    borderRadius: AppRadius.lg,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.check_circle_outline_rounded,
                              color: AppColors.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Suggested Next Step',
                              style: AppTypography.sans(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          suggestedAction,
                          style: AppTypography.sans(
                            fontSize: 13,
                            color: AppColors.foreground,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          AlertConfig.getProvider().deleteAlert(alert.id);
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.8),
                          foregroundColor: AppColors.destructive,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(color: AppColors.destructive.withValues(alpha: 0.2)),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text(
                          'Delete Alert',
                          style: AppTypography.sans(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text(
                          'Acknowledge',
                          style: AppTypography.sans(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTelemetryGrid() {
    return Container(
      decoration: BoxDecoration(
        boxShadow: AppShadows.soft,
        borderRadius: AppRadius.lg,
      ),
      child: GlassCard(
        variant: 'strong',
        padding: const EdgeInsets.all(16),
        borderRadius: AppRadius.lg,
        child: GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          crossAxisSpacing: 8,
          mainAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: [
            _buildTelemetryItem('Engine', 'ON', Icons.key_rounded),
            _buildTelemetryItem('AC', 'ON', Icons.ac_unit_rounded),
            _buildTelemetryItem('Battery', '92%', Icons.battery_charging_full_rounded),
            _buildTelemetryItem('Fuel', '78%', Icons.local_gas_station_rounded),
            _buildTelemetryItem('Tyres', '32 PSI', Icons.trip_origin_rounded),
            _buildTelemetryItem('Status', 'Secure', Icons.security_rounded),
          ],
        ),
      ),
    );
  }

  Widget _buildTelemetryItem(String label, String value, IconData icon) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 16, color: AppColors.mutedForeground),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTypography.sans(fontSize: 12, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: AppTypography.sans(fontSize: 9, color: AppColors.mutedForeground),
        ),
      ],
    );
  }

  IconData _getIconData(String name) {
    switch (name.toLowerCase()) {
      case 'speed':
        return Icons.speed_rounded;
      case 'fence':
        return Icons.fence_rounded;
      case 'battery_alert':
        return Icons.battery_alert_rounded;
      case 'build':
        return Icons.build_rounded;
      case 'key':
        return Icons.vpn_key_rounded;
      case 'gps_off':
        return Icons.gps_off_rounded;
      case 'gps_fixed':
        return Icons.gps_fixed_rounded;
      default:
        return Icons.info_rounded;
    }
  }

  String _formatDateTime(DateTime dt) {
    final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    final min = dt.minute < 10 ? '0${dt.minute}' : dt.minute.toString();
    
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[dt.month - 1]} ${dt.day}, $hour:$min $ampm';
  }
}
