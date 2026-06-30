import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/trip_model.dart';
import '../services/driving_score_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/app_typography.dart';
import '../widgets/glass_card.dart';

class TripDetailScreen extends StatelessWidget {
  final Trip trip;

  const TripDetailScreen({super.key, required this.trip});

  IconData _getWeatherIcon(String? weather) {
    if (weather == null) return Icons.wb_sunny_rounded;
    final w = weather.toLowerCase();
    if (w.contains('cloudy')) return Icons.wb_cloudy_rounded;
    if (w.contains('rain')) return Icons.beach_access_rounded;
    return Icons.wb_sunny_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final scoreResult = DrivingScoreService.calculateScore(
      overspeedEvents: trip.drivingScore < 80 ? 2 : (trip.drivingScore < 90 ? 1 : 0),
      harshBrakingEvents: trip.drivingScore < 80 ? 3 : (trip.drivingScore < 90 ? 1 : 0),
      rapidAccelerationEvents: trip.drivingScore < 80 ? 1 : 0,
      idleMinutes: trip.drivingScore < 85 ? 4.5 : 1.2,
    );

    final scoreColor = trip.drivingScore >= 90
        ? AppColors.success
        : (trip.drivingScore >= 80 ? AppColors.primary : AppColors.warning);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.foreground),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Trip Details',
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
          child: Column(
            children: [
              // Map Preview (Top Half)
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Container(
                    decoration: BoxDecoration(
                      boxShadow: AppShadows.soft,
                      borderRadius: AppRadius.lg,
                      border: Border.all(color: AppColors.glassBorder),
                    ),
                    child: ClipRRect(
                      borderRadius: AppRadius.lg,
                      child: Stack(
                        children: [
                          FlutterMap(
                            options: MapOptions(
                              initialCenter: trip.routePoints.isNotEmpty
                                  ? _calculateCenter(trip.routePoints)
                                  : const LatLng(17.4126, 78.4354),
                              initialZoom: _calculateZoom(trip.routePoints),
                            ),
                            children: [
                              TileLayer(
                                urlTemplate: 'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
                                subdomains: const ['a', 'b', 'c', 'd'],
                              ),
                              if (trip.routePoints.isNotEmpty) ...[
                                PolylineLayer(
                                  polylines: [
                                    Polyline(
                                      points: trip.routePoints,
                                      strokeWidth: 4.0,
                                      color: AppColors.primary,
                                    ),
                                  ],
                                ),
                                MarkerLayer(
                                  markers: [
                                    // Start Marker
                                    Marker(
                                      point: trip.routePoints.first,
                                      width: 14,
                                      height: 14,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: AppColors.success,
                                          shape: BoxShape.circle,
                                          border: Border.all(color: Colors.white, width: 2),
                                          boxShadow: AppShadows.glow,
                                        ),
                                      ),
                                    ),
                                    // End Marker
                                    Marker(
                                      point: trip.routePoints.last,
                                      width: 14,
                                      height: 14,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: AppColors.destructive,
                                          shape: BoxShape.circle,
                                          border: Border.all(color: Colors.white, width: 2),
                                          boxShadow: AppShadows.glow,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                          // Overlay Map Info
                          Positioned(
                            top: 12,
                            left: 12,
                            child: Container(
                              decoration: BoxDecoration(
                                boxShadow: AppShadows.soft,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: GlassCard(
                                variant: 'strong',
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                borderRadius: BorderRadius.circular(12),
                                child: Row(
                                  children: [
                                    Icon(
                                      _getWeatherIcon(trip.weather),
                                      size: 14,
                                      color: AppColors.warning,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      trip.weather ?? 'Sunny, 28°C',
                                      style: AppTypography.sans(
                                        fontSize: 10,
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
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Trip Details Scrollable List (Bottom Half)
              Expanded(
                flex: 6,
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  children: [
                    // Route Header Card
                    Container(
                      decoration: BoxDecoration(
                        boxShadow: AppShadows.soft,
                        borderRadius: AppRadius.lg,
                      ),
                      child: GlassCard(
                        variant: 'strong',
                        padding: const EdgeInsets.all(16),
                        borderRadius: AppRadius.lg,
                        child: Column(
                          children: [
                            _buildRouteRow(Icons.radio_button_checked_rounded, AppColors.success, trip.startLocation, trip.startTime),
                            const Padding(
                              padding: EdgeInsets.only(left: 11.0, top: 2, bottom: 2),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: SizedBox(
                                  height: 16,
                                  child: VerticalDivider(
                                    color: AppColors.mutedForeground,
                                    thickness: 1,
                                  ),
                                ),
                              ),
                            ),
                            _buildRouteRow(Icons.location_on_rounded, AppColors.destructive, trip.destination, trip.endTime),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Score & Main Stats Grid
                    Row(
                      children: [
                        // Driving Score Card
                        Expanded(
                          flex: 4,
                          child: Container(
                            height: 120,
                            decoration: BoxDecoration(
                              boxShadow: AppShadows.soft,
                              borderRadius: AppRadius.lg,
                            ),
                            child: GlassCard(
                              variant: 'strong',
                              padding: const EdgeInsets.all(12),
                              borderRadius: AppRadius.lg,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'DRIVING SCORE',
                                    style: AppTypography.uppercaseLabel.copyWith(fontSize: 8, color: AppColors.mutedForeground),
                                  ),
                                  const SizedBox(height: 6),
                                  Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      SizedBox(
                                        width: 54,
                                        height: 54,
                                        child: CircularProgressIndicator(
                                          value: trip.drivingScore / 100.0,
                                          strokeWidth: 4,
                                          backgroundColor: scoreColor.withValues(alpha: 0.1),
                                          valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
                                        ),
                                      ),
                                      Text(
                                        '${trip.drivingScore}',
                                        style: AppTypography.display(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: scoreColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    scoreResult.rating.toUpperCase(),
                                    style: AppTypography.sans(
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      color: scoreColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Quick Stats Grid
                        Expanded(
                          flex: 6,
                          child: SizedBox(
                            height: 120,
                            child: GridView.count(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              crossAxisCount: 2,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                              childAspectRatio: 1.6,
                              children: [
                                _buildQuickStatCard('Distance', '${trip.distance.toStringAsFixed(1)} km', Icons.directions_car_rounded),
                                _buildQuickStatCard('Duration', _formatDuration(trip.duration), Icons.schedule_rounded),
                                _buildQuickStatCard('Avg Speed', '${trip.avgSpeed.toStringAsFixed(0)} km/h', Icons.speed_rounded),
                                _buildQuickStatCard('Fuel Used', '${trip.fuelUsed.toStringAsFixed(1)} L', Icons.local_gas_station_rounded),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Detailed Driving Behavior Card
                    Text(
                      'DRIVING BEHAVIOR ANALYSIS',
                      style: AppTypography.uppercaseLabel.copyWith(fontSize: 10, color: AppColors.mutedForeground),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        boxShadow: AppShadows.soft,
                        borderRadius: AppRadius.lg,
                      ),
                      child: GlassCard(
                        variant: 'strong',
                        padding: const EdgeInsets.all(16),
                        borderRadius: AppRadius.lg,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              scoreResult.explanation,
                              style: AppTypography.sans(
                                fontSize: 12,
                                color: AppColors.foreground,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Divider(height: 1),
                            const SizedBox(height: 12),
                            _buildBehaviorRow('Speed Compliance', trip.drivingScore >= 88 ? '98%' : '84%', Icons.check_circle_outline_rounded, AppColors.success),
                            const SizedBox(height: 8),
                            _buildBehaviorRow('Smooth Acceleration', trip.drivingScore >= 92 ? '95%' : '82%', Icons.check_circle_outline_rounded, AppColors.success),
                            const SizedBox(height: 8),
                            _buildBehaviorRow('Overspeed Events', trip.drivingScore < 88 ? '1 Event' : '0 Events', Icons.warning_amber_rounded, trip.drivingScore < 88 ? AppColors.warning : AppColors.mutedForeground),
                            const SizedBox(height: 8),
                            _buildBehaviorRow('Harsh Braking Events', trip.drivingScore < 90 ? '1 Event' : '0 Events', Icons.warning_amber_rounded, trip.drivingScore < 90 ? AppColors.warning : AppColors.mutedForeground),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRouteRow(IconData icon, Color color, String location, DateTime time) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                location,
                style: AppTypography.sans(fontSize: 13, fontWeight: FontWeight.bold),
              ),
              Text(
                _formatTime(time),
                style: AppTypography.sans(fontSize: 11, color: AppColors.mutedForeground),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickStatCard(String label, String value, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: AppShadows.soft,
        borderRadius: AppRadius.md,
      ),
      child: GlassCard(
        variant: 'strong',
        padding: const EdgeInsets.all(8),
        borderRadius: AppRadius.md,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, size: 16, color: AppColors.primary),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: AppTypography.sans(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                Text(
                  label,
                  style: AppTypography.sans(fontSize: 9, color: AppColors.mutedForeground),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBehaviorRow(String label, String val, IconData icon, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 8),
            Text(
              label,
              style: AppTypography.sans(fontSize: 12, color: AppColors.foreground),
            ),
          ],
        ),
        Text(
          val,
          style: AppTypography.sans(fontSize: 12, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }

  LatLng _calculateCenter(List<LatLng> points) {
    double latSum = 0.0;
    double lngSum = 0.0;
    for (final p in points) {
      latSum += p.latitude;
      lngSum += p.longitude;
    }
    return LatLng(latSum / points.length, lngSum / points.length);
  }

  double _calculateZoom(List<LatLng> points) {
    if (points.length < 2) return 13.0;
    
    double minLat = 90.0, maxLat = -90.0;
    double minLng = 180.0, maxLng = -180.0;
    for (final p in points) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }

    final latDiff = maxLat - minLat;
    final lngDiff = maxLng - minLng;
    final maxDiff = latDiff > lngDiff ? latDiff : lngDiff;

    if (maxDiff > 2.0) return 7.0;
    if (maxDiff > 1.0) return 8.5;
    if (maxDiff > 0.5) return 10.0;
    if (maxDiff > 0.1) return 11.5;
    return 13.0;
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    final min = dt.minute < 10 ? '0${dt.minute}' : dt.minute.toString();
    return '$hour:$min $ampm';
  }

  String _formatDuration(Duration d) {
    final hours = d.inHours;
    final minutes = d.inMinutes % 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }
}
