import 'package:flutter/material.dart';
import '../providers/trip_config.dart';
import '../providers/trip_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_gradients.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/app_typography.dart';
import '../widgets/glass_card.dart';
import 'page_shell.dart';
import 'trip_detail_screen.dart';

class TripsAnalyticsScreen extends StatefulWidget {
  final int selectedTab;
  final ValueChanged<int> onTabSelected;

  const TripsAnalyticsScreen({
    super.key,
    required this.selectedTab,
    required this.onTabSelected,
  });

  @override
  State<TripsAnalyticsScreen> createState() => _TripsAnalyticsScreenState();
}

class _TripsAnalyticsScreenState extends State<TripsAnalyticsScreen> with SingleTickerProviderStateMixin {
  late final TripProvider _tripProvider;
  late final TabController _tabController;
  
  String _activeFilter = '7days';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, String>> _filters = [
    {'key': 'today', 'label': 'Today'},
    {'key': 'yesterday', 'label': 'Yesterday'},
    {'key': '7days', 'label': 'Last 7 Days'},
    {'key': '30days', 'label': 'Last 30 Days'},
  ];

  @override
  void initState() {
    super.initState();
    _tripProvider = TripConfig.getProvider();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _showExportBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFFF8FAFC),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.mutedForeground.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Export Trip Data',
                  style: AppTypography.display(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Choose your preferred format to share or back up',
                  style: AppTypography.sans(fontSize: 12, color: AppColors.mutedForeground),
                ),
                const SizedBox(height: 20),
                _buildExportOption(
                  icon: Icons.picture_as_pdf_rounded,
                  title: 'Export as PDF Report',
                  subtitle: 'Includes maps, scores, and detailed telemetry charts.',
                  color: AppColors.destructive,
                  onTap: () {
                    Navigator.pop(context);
                    _showSuccessSnackBar('PDF Report exported successfully.');
                  },
                ),
                const SizedBox(height: 12),
                _buildExportOption(
                  icon: Icons.grid_on_rounded,
                  title: 'Export as CSV Spreadsheet',
                  subtitle: 'Raw GPS points, speed, and fuel data for Excel/Numbers.',
                  color: AppColors.success,
                  onTap: () {
                    Navigator.pop(context);
                    _showSuccessSnackBar('CSV Spreadsheet exported successfully.');
                  },
                ),
                const SizedBox(height: 12),
                _buildExportOption(
                  icon: Icons.share_rounded,
                  title: 'Share Trip Link',
                  subtitle: 'Generates a public web link to share with others.',
                  color: AppColors.primary,
                  onTap: () {
                    Navigator.pop(context);
                    _showSuccessSnackBar('Trip sharing link copied to clipboard.');
                  },
                ),
                const SizedBox(height: 12),
                _buildExportOption(
                  icon: Icons.cloud_upload_rounded,
                  title: 'Cloud Backup',
                  subtitle: 'Syncs all historical trips with your secure cloud profile.',
                  color: AppColors.primary,
                  onTap: () {
                    Navigator.pop(context);
                    _showSuccessSnackBar('All trip data backed up to cloud.');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildExportOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.soft,
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTypography.sans(fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        subtitle,
                        style: AppTypography.sans(fontSize: 11, color: AppColors.mutedForeground),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.mutedForeground),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: AppTypography.sans(fontSize: 12)),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  String _formatDuration(Duration d) {
    final hours = d.inHours;
    final minutes = d.inMinutes % 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _tripProvider,
      builder: (context, child) {
        return PageShell(
          title: 'Trips & Analytics',
          subtitle: 'Analyze your Renault Triber performance',
          selectedIndex: widget.selectedTab,
          onTabSelected: widget.onTabSelected,
          action: IconButton(
            icon: const Icon(Icons.ios_share_rounded, color: AppColors.foreground),
            onPressed: _showExportBottomSheet,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Sliding Segment Selector for Tabs
              Container(
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.glassBorder),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  indicator: BoxDecoration(
                    gradient: AppGradients.primary,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: AppShadows.soft,
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: AppColors.mutedForeground,
                  labelStyle: AppTypography.sans(fontSize: 13, fontWeight: FontWeight.bold),
                  unselectedLabelStyle: AppTypography.sans(fontSize: 13, fontWeight: FontWeight.w500),
                  tabs: const [
                    Tab(text: 'Trips'),
                    Tab(text: 'Analytics'),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Tab Views
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _buildTripsTab(),
                    _buildAnalyticsTab(),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTripsTab() {
    final allTrips = _tripProvider.trips;

    // Filter trips
    final filteredTrips = allTrips.where((t) {
      // Filter by range
      final now = DateTime.now();
      if (_activeFilter == 'today') {
        if (t.startTime.day != now.day || t.startTime.month != now.month || t.startTime.year != now.year) return false;
      } else if (_activeFilter == 'yesterday') {
        final yesterday = now.subtract(const Duration(days: 1));
        if (t.startTime.day != yesterday.day || t.startTime.month != yesterday.month || t.startTime.year != yesterday.year) return false;
      } else if (_activeFilter == '7days') {
        if (now.difference(t.startTime).inDays > 7) return false;
      } else if (_activeFilter == '30days') {
        if (now.difference(t.startTime).inDays > 30) return false;
      }

      // Filter by search query
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matchesStart = t.startLocation.toLowerCase().contains(q);
        final matchesDest = t.destination.toLowerCase().contains(q);
        final matchesDate = _formatDateTime(t.startTime).toLowerCase().contains(q);
        if (!matchesStart && !matchesDest && !matchesDate) return false;
      }
      return true;
    }).toList();

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.zero,
      children: [
        // Live Trip Card (Displays at the top if moving!)
        if (_tripProvider.isLiveTripActive) ...[
          _buildLiveTripCard(),
          const SizedBox(height: 16),
        ],

        // Search Bar
        Container(
          decoration: BoxDecoration(
            boxShadow: AppShadows.soft,
            borderRadius: BorderRadius.circular(30),
          ),
          child: GlassCard(
            variant: 'strong',
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
            borderRadius: BorderRadius.circular(30),
            child: Row(
              children: [
                const Icon(Icons.search_rounded, color: AppColors.mutedForeground, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    style: AppTypography.sans(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Search trips by location, date...',
                      hintStyle: AppTypography.sans(
                        fontSize: 13,
                        color: AppColors.mutedForeground,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val;
                      });
                    },
                  ),
                ),
                if (_searchQuery.isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      _searchController.clear();
                      setState(() {
                        _searchQuery = '';
                      });
                    },
                    child: const Icon(Icons.close_rounded, color: AppColors.mutedForeground, size: 18),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: _filters.map((f) {
              final isSelected = _activeFilter == f['key'];
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _activeFilter = f['key']!;
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      boxShadow: isSelected ? AppShadows.soft : null,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: isSelected ? AppGradients.primary : null,
                        color: isSelected ? null : Colors.white.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? Colors.transparent
                              : AppColors.glassBorder,
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      child: Text(
                        f['label']!,
                        style: AppTypography.sans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? Colors.white : AppColors.foreground,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),

        // Historical Trips Timeline
        filteredTrips.isEmpty
            ? _buildEmptyState()
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredTrips.length,
                itemBuilder: (context, index) {
                  final t = filteredTrips[index];
                  final scoreColor = t.drivingScore >= 90
                      ? AppColors.success
                      : (t.drivingScore >= 80 ? AppColors.primary : AppColors.warning);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12.0),
                    decoration: BoxDecoration(
                      boxShadow: AppShadows.soft,
                      borderRadius: AppRadius.lg,
                    ),
                    child: GlassCard(
                      variant: 'strong',
                      padding: EdgeInsets.zero,
                      borderRadius: AppRadius.lg,
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => TripDetailScreen(trip: t),
                            ),
                          );
                        },
                        borderRadius: AppRadius.lg,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Top Info Row
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _formatDateTime(t.startTime),
                                    style: AppTypography.sans(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.mutedForeground,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: scoreColor.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(Icons.star_rounded, color: scoreColor, size: 12),
                                        const SizedBox(width: 4),
                                        Text(
                                          'Score: ${t.drivingScore}',
                                          style: AppTypography.sans(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: scoreColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),

                              // Route Names
                              Text(
                                '${t.startLocation.split(',').first} → ${t.destination.split(',').first}',
                                style: AppTypography.sans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.foreground,
                                ),
                              ),
                              const SizedBox(height: 10),
                              const Divider(height: 1),
                              const SizedBox(height: 10),

                              // Basic Stats Row
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _buildTripStatItem(Icons.directions_car_rounded, '${t.distance.toStringAsFixed(1)} km'),
                                  _buildTripStatItem(Icons.schedule_rounded, _formatDuration(t.duration)),
                                  _buildTripStatItem(Icons.speed_rounded, '${t.avgSpeed.toStringAsFixed(0)} km/h'),
                                  _buildTripStatItem(Icons.local_gas_station_rounded, '${t.fuelUsed.toStringAsFixed(1)} L'),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
      ],
    );
  }

  Widget _buildLiveTripCard() {
    return Container(
      decoration: BoxDecoration(
        boxShadow: AppShadows.glow,
        borderRadius: AppRadius.lg,
      ),
      child: GlassCard(
        variant: 'strong',
        padding: const EdgeInsets.all(16),
        borderRadius: AppRadius.lg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'LIVE TRIP ACTIVE',
                      style: AppTypography.uppercaseLabel.copyWith(
                        fontSize: 9,
                        color: AppColors.success,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
                Text(
                  _formatDuration(_tripProvider.liveTripDuration),
                  style: AppTypography.sans(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'From: ${_tripProvider.liveTripStartLocation.split(',').first}',
              style: AppTypography.sans(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildLiveStatItem('Distance', '${_tripProvider.liveTripDistance.toStringAsFixed(2)} km'),
                _buildLiveStatItem('Current Speed', '${_tripProvider.liveTripCurrentSpeed.toStringAsFixed(0)} km/h'),
                _buildLiveStatItem('Avg Speed', '${_tripProvider.liveTripAvgSpeed.toStringAsFixed(0)} km/h'),
                _buildLiveStatItem('Fuel Est.', '${_tripProvider.liveTripFuelUsed.toStringAsFixed(2)} L'),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  _tripProvider.stopLiveTrip();
                  _showSuccessSnackBar('Live trip finalized and saved to history.');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
                child: Text(
                  'Complete Trip',
                  style: AppTypography.sans(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveStatItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: AppTypography.sans(fontSize: 13, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: AppTypography.sans(fontSize: 9, color: AppColors.mutedForeground),
        ),
      ],
    );
  }

  Widget _buildTripStatItem(IconData icon, String val) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.primary),
        const SizedBox(width: 4),
        Text(
          val,
          style: AppTypography.sans(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.foreground,
          ),
        ),
      ],
    );
  }

  Widget _buildAnalyticsTab() {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.zero,
      children: [
        // Circular Progress Driving Score
        _buildOverallDrivingScoreCard(),
        const SizedBox(height: 16),

        // Premium Custom Bar Chart for Daily Distance
        Text(
          'DAILY DISTANCE (LAST 7 DAYS)',
          style: AppTypography.uppercaseLabel.copyWith(fontSize: 10, color: AppColors.mutedForeground),
        ),
        const SizedBox(height: 8),
        _buildDistanceBarChart(),
        const SizedBox(height: 20),

        // Statistics Grid
        Text(
          'VEHICLE PERFORMANCE STATISTICS',
          style: AppTypography.uppercaseLabel.copyWith(fontSize: 10, color: AppColors.mutedForeground),
        ),
        const SizedBox(height: 8),
        _buildStatsGrid(),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildOverallDrivingScoreCard() {
    // Average score of all trips, default 88
    final avgScore = _tripProvider.trips.isEmpty
        ? 88
        : (_tripProvider.trips.map((t) => t.drivingScore).reduce((a, b) => a + b) / _tripProvider.trips.length).round();

    final scoreColor = avgScore >= 90
        ? AppColors.success
        : (avgScore >= 80 ? AppColors.primary : AppColors.warning);

    return Container(
      decoration: BoxDecoration(
        boxShadow: AppShadows.soft,
        borderRadius: AppRadius.lg,
      ),
      child: GlassCard(
        variant: 'strong',
        padding: const EdgeInsets.all(16),
        borderRadius: AppRadius.lg,
        child: Row(
          children: [
            // Circular Indicator
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 72,
                  height: 72,
                  child: CircularProgressIndicator(
                    value: avgScore / 100.0,
                    strokeWidth: 5,
                    backgroundColor: scoreColor.withValues(alpha: 0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
                  ),
                ),
                Text(
                  '$avgScore',
                  style: AppTypography.display(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: scoreColor,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'OVERALL DRIVING SCORE',
                    style: AppTypography.uppercaseLabel.copyWith(fontSize: 9, color: AppColors.mutedForeground),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    avgScore >= 90 ? 'Excellent Habit' : (avgScore >= 80 ? 'Good Habit' : 'Needs Care'),
                    style: AppTypography.sans(fontSize: 14, fontWeight: FontWeight.bold, color: scoreColor),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Based on overspeed events, harsh braking, and smooth highway cruise score.',
                    style: AppTypography.sans(fontSize: 11, color: AppColors.mutedForeground),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDistanceBarChart() {
    // Simulated last 7 days distance
    final List<double> distances = [45.2, 12.0, 82.5, 35.0, 95.8, 110.2, _tripProvider.todayDistance];
    final List<String> days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final double maxVal = distances.reduce((a, b) => a > b ? a : b);

    return Container(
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (index) {
                final dist = distances[index];
                final day = days[index];
                
                // Calculate height factor (max 100px)
                final double height = maxVal == 0 ? 0 : (dist / maxVal) * 90;

                return Column(
                  children: [
                    Text(
                      '${dist.toStringAsFixed(0)}k',
                      style: AppTypography.sans(fontSize: 8, color: AppColors.mutedForeground),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 16,
                      height: height < 8 ? 8 : height,
                      decoration: BoxDecoration(
                        gradient: AppGradients.primary,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(8),
                          topRight: Radius.circular(8),
                        ),
                        boxShadow: AppShadows.soft,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      day,
                      style: AppTypography.sans(fontSize: 9, fontWeight: FontWeight.bold),
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid() {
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
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.6,
          children: [
            _buildStatItem('Total Distance', '${_tripProvider.totalDistance.toStringAsFixed(0)} km', Icons.directions_car_rounded),
            _buildStatItem('Total Trips', '${_tripProvider.totalTrips}', Icons.map_rounded),
            _buildStatItem('Drive Time', _formatDuration(_tripProvider.totalDriveTime), Icons.schedule_rounded),
            _buildStatItem('Fuel Consumed', '${_tripProvider.totalFuelConsumed.toStringAsFixed(1)} L', Icons.local_gas_station_rounded),
            _buildStatItem('Avg Mileage', '${_tripProvider.averageMileage.toStringAsFixed(1)} km/L', Icons.eco_rounded),
            _buildStatItem('Longest Trip', '${_tripProvider.longestTripDistance.toStringAsFixed(0)} km', Icons.straighten_rounded),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: AppColors.primary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: AppTypography.sans(fontSize: 10, color: AppColors.mutedForeground),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: AppTypography.display(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 60),
          Icon(
            Icons.map_outlined,
            size: 64,
            color: AppColors.mutedForeground.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No trips found',
            style: AppTypography.display(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Try adjusting your filter or search query',
            textAlign: TextAlign.center,
            style: AppTypography.sans(
              fontSize: 13,
              color: AppColors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}
