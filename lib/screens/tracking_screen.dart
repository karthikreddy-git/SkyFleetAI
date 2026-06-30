import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../providers/location_config.dart';
import '../providers/location_provider.dart';
import '../services/geocoding_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_gradients.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/app_typography.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/glass_card.dart';
import '../widgets/vehicle_map.dart';

class TrackingScreen extends StatefulWidget {
  final int selectedTab;
  final ValueChanged<int> onTabSelected;

  const TrackingScreen({
    super.key,
    required this.selectedTab,
    required this.onTabSelected,
  });

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> with TickerProviderStateMixin {
  final MapController _mapController = MapController();
  late final LocationProvider _locationProvider;
  
  LatLng _pos = const LatLng(0.0, 0.0);
  double _heading = 0.0;
  double _speed = 0.0;
  bool _follow = true;
  String _layer = 'standard';
  bool _layersOpen = false;
  bool _ignition = true;
  bool _ac = true;
  String _lastUpdatedText = 'Waiting for GPS...';
  String _locationName = 'Waiting for GPS...';
  Timer? _relativeTimeTimer;
  AnimationController? _mapAnimationController;
  bool _isPermissionDialogShowing = false;

  @override
  void initState() {
    super.initState();
    // 5. HARDWARE SWITCH: Retrieve the provider dynamically from the config
    _locationProvider = LocationConfig.getProvider();
    _locationProvider.addListener(_onLocationUpdated);
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _onLocationUpdated();
    });

    // Timer to update "Last Updated" text every second
    _relativeTimeTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _updateRelativeTimeText();
        });
      }
    });
  }

  @override
  void dispose() {
    _relativeTimeTimer?.cancel();
    _locationProvider.removeListener(_onLocationUpdated);
    _mapAnimationController?.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _onLocationUpdated() {
    final loc = _locationProvider.currentLocation;
    if (loc == null) {
      if (_locationProvider.error == 'permission_denied' || 
          _locationProvider.error == 'permission_denied_forever') {
        _showPermissionDeniedDialog();
      }
      return;
    }

    if (!mounted) return;
    setState(() {
      _pos = loc.position;
      _heading = loc.heading;
      _speed = loc.speed;
      _updateRelativeTimeText();
    });

    // 7. LOCATION SMOOTHING: Animated camera follow
    if (_follow) {
      _animatedMapMove(loc.position, _mapController.camera.zoom);
    }

    _updateLocationName(loc.position);
  }

  Future<void> _updateLocationName(LatLng position) async {
    final name = await GeocodingService.reverseGeocode(position);
    if (mounted) {
      setState(() {
        _locationName = name;
      });
    }
  }

  void _updateRelativeTimeText() {
    final loc = _locationProvider.currentLocation;
    if (loc == null) {
      if (_locationProvider.isInitializing) {
        _lastUpdatedText = 'Initializing GPS...';
      } else if (_locationProvider.error != null) {
        _lastUpdatedText = _locationProvider.error == 'permission_denied'
            ? 'Permission Denied'
            : _locationProvider.error!;
      } else {
        _lastUpdatedText = 'Waiting for GPS...';
      }
      return;
    }

    final difference = DateTime.now().difference(loc.lastUpdated).inSeconds;
    if (difference < 2) {
      _lastUpdatedText = 'Last Updated: Just now';
    } else {
      _lastUpdatedText = 'Last Updated: ${difference}s ago';
    }
  }

  void _animatedMapMove(LatLng destLocation, double destZoom) {
    _mapAnimationController?.stop();
    _mapAnimationController?.dispose();

    final camera = _mapController.camera;
    final latTween = Tween<double>(
        begin: camera.center.latitude,
        end: destLocation.latitude);
    final lngTween = Tween<double>(
        begin: camera.center.longitude,
        end: destLocation.longitude);
    final zoomTween = Tween<double>(
        begin: camera.zoom,
        end: destZoom);

    _mapAnimationController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
        
    final Animation<double> animation = CurvedAnimation(
        parent: _mapAnimationController!, curve: Curves.fastOutSlowIn);

    _mapAnimationController!.addListener(() {
      if (!mounted) return;
      _mapController.move(
          LatLng(latTween.evaluate(animation), lngTween.evaluate(animation)),
          zoomTween.evaluate(animation));
    });

    _mapAnimationController!.forward();
  }

  // 3. PERMISSIONS: Beautiful glass permission dialog
  void _showPermissionDeniedDialog() {
    if (_isPermissionDialogShowing) return;
    _isPermissionDialogShowing = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.2),
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400.0),
            child: GlassCard(
              variant: 'strong',
              padding: const EdgeInsets.all(24.0),
              borderRadius: AppRadius.xl,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.location_off_rounded,
                    color: AppColors.primary,
                    size: 48,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Location Permission Required',
                    style: AppTypography.display(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'SkyFleet AI needs access to your device\'s GPS location to display your vehicle\'s position on the map in real-time.',
                    textAlign: TextAlign.center,
                    style: AppTypography.sans(fontSize: 13, color: AppColors.mutedForeground),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () {
                            _isPermissionDialogShowing = false;
                            Navigator.of(context).pop();
                          },
                          child: Text(
                            'Cancel',
                            style: AppTypography.sans(
                              fontWeight: FontWeight.w600,
                              color: AppColors.mutedForeground,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            _isPermissionDialogShowing = false;
                            Navigator.of(context).pop();
                            await Geolocator.openAppSettings();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white.withValues(alpha: 0.1),
                            foregroundColor: AppColors.foreground,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(color: AppColors.glassBorder),
                            ),
                          ),
                          child: Text(
                            'Settings',
                            style: AppTypography.sans(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () {
                      _isPermissionDialogShowing = false;
                      Navigator.of(context).pop();
                      _locationProvider.initialize().then((_) {
                        _locationProvider.startTracking();
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Allow Again',
                      style: AppTypography.sans(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showNotification(String title, String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        content: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448.0),
            child: GlassCard(
              variant: 'strong',
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              borderRadius: AppRadius.md,
              child: Row(
                children: [
                  const Icon(Icons.info_rounded, color: AppColors.primary, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: AppTypography.sans(fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          message,
                          style: AppTypography.sans(fontSize: 11, color: AppColors.mutedForeground),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showPremiumBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.1),
      builder: (context) {
        return Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448.0),
            child: GlassCard(
              variant: 'strong',
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppRadius.xlVal),
                topRight: Radius.circular(AppRadius.xlVal),
              ),
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.foreground.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Telemetry details',
                    style: AppTypography.display(fontSize: 20, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'This metric is updated in real-time by the active tracking source. Detailed historical analytics will be available in the next version.',
                    textAlign: TextAlign.center,
                    style: AppTypography.sans(fontSize: 14, color: AppColors.mutedForeground),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Close',
                      style: AppTypography.sans(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // 1. LOCATION SOURCE INDICATOR & 2. GPS STATUS helpers
  Widget _buildStatusBadge(String text, IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: AppShadows.soft,
        borderRadius: BorderRadius.circular(100),
      ),
      child: GlassCard(
        variant: 'strong',
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        borderRadius: BorderRadius.circular(100),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
            Text(
              text,
              style: AppTypography.sans(
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double topSafeArea = MediaQuery.of(context).padding.top;
    final double bottomSafeArea = MediaQuery.of(context).padding.bottom;

    // 8. PERFORMANCE: ListenableBuilder to rebuild only the map, badges, and card on location updates
    return Scaffold(
      body: MeshBackground(
        child: Stack(
          children: [
            // 1. Background Map Layer (rebuilds only when location changes)
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 12.0,
                  right: 12.0,
                  top: topSafeArea + 12.0,
                  bottom: bottomSafeArea > 0 ? bottomSafeArea + 100.0 : 116.0,
                ),
                child: ListenableBuilder(
                  listenable: _locationProvider,
                  builder: (context, child) {
                    return VehicleMap(
                      mapController: _mapController,
                      position: _pos,
                      heading: _heading,
                      follow: _follow,
                      layer: _layer,
                      onUserInteract: () {
                        if (_follow) {
                          setState(() {
                            _follow = false;
                          });
                        }
                      },
                    );
                  },
                ),
              ),
            ),

            // Centered Controls and Cards (constrained to 448px)
            Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 448.0),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // 2. Top Floating Header Controls
                    Positioned(
                      left: 16,
                      right: 16,
                      top: topSafeArea + 24,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // GPS Badge
                              Expanded(
                                child: ListenableBuilder(
                                  listenable: _locationProvider,
                                  builder: (context, child) {
                                    return Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: [
                                        _buildStatusBadge(
                                          _locationProvider.sourceName,
                                          Icons.sensors_rounded,
                                          AppColors.primary,
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                              // Map layers and Locate buttons
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _buildRoundFloatingButton(
                                    icon: Icons.layers_rounded,
                                    active: _layersOpen,
                                    onTap: () {
                                      setState(() {
                                        _layersOpen = !_layersOpen;
                                      });
                                    },
                                  ),
                                  const SizedBox(width: 8),
                                  _buildRoundFloatingButton(
                                    icon: Icons.my_location_rounded,
                                    active: _follow,
                                    onTap: () {
                                      setState(() {
                                        _follow = true;
                                      });
                                      final loc = _locationProvider.currentLocation;
                                      if (loc != null) {
                                        _animatedMapMove(loc.position, 16.0);
                                      } else {
                                        _animatedMapMove(_pos, 16.0);
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),

                          // Layer switcher panel
                          AnimatedSize(
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeInOut,
                            child: _layersOpen
                                ? Container(
                                    margin: const EdgeInsets.only(top: 12),
                                    decoration: BoxDecoration(
                                      boxShadow: AppShadows.float,
                                      borderRadius: AppRadius.xl,
                                    ),
                                    child: GlassCard(
                                      variant: 'strong',
                                      padding: const EdgeInsets.all(8),
                                      borderRadius: AppRadius.xl,
                                      child: Row(
                                        children: [
                                          _buildLayerOption('standard', 'Standard', Icons.map_rounded),
                                          _buildLayerOption('satellite', 'Satellite', Icons.satellite_alt_rounded),
                                          _buildLayerOption('terrain', 'Terrain', Icons.terrain_rounded),
                                          _buildLayerOption('hybrid', 'Hybrid', Icons.layers_rounded),
                                        ],
                                      ),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),

                    // 3. Side Zoom and Recenter Controls
                    Positioned(
                      right: 16,
                      top: MediaQuery.of(context).size.height * 0.3,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              boxShadow: AppShadows.soft,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: GlassCard(
                              variant: 'strong',
                              padding: const EdgeInsets.all(4),
                              borderRadius: BorderRadius.circular(16),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _buildSideIconButton(
                                    icon: Icons.add_rounded,
                                    onTap: () {
                                      _animatedMapMove(_mapController.camera.center, _mapController.camera.zoom + 1);
                                    },
                                  ),
                                  Container(
                                    width: 24,
                                    height: 1,
                                    color: AppColors.foreground.withValues(alpha: 0.1),
                                  ),
                                  _buildSideIconButton(
                                    icon: Icons.remove_rounded,
                                    onTap: () {
                                      _animatedMapMove(_mapController.camera.center, _mapController.camera.zoom - 1);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _follow = !_follow;
                              });
                            },
                            child: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: _follow ? AppColors.primary.withValues(alpha: 0.15) : AppColors.glassStrong,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _follow ? AppColors.primary.withValues(alpha: 0.4) : AppColors.glassBorder,
                                  width: 1,
                                ),
                                boxShadow: AppShadows.soft,
                              ),
                              child: Center(
                                child: Icon(
                                  _follow ? Icons.lock_rounded : Icons.lock_open_rounded,
                                  color: _follow ? AppColors.primary : AppColors.foreground,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _follow = true;
                              });
                              final loc = _locationProvider.currentLocation;
                              if (loc != null) {
                                _animatedMapMove(loc.position, 16.0);
                              } else {
                                _animatedMapMove(_pos, 16.0);
                              }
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
                              child: Center(
                                child: Transform.rotate(
                                  angle: _heading * pi / 180,
                                  child: const Icon(
                                    Icons.navigation_rounded,
                                    color: AppColors.primary,
                                    size: 22,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 4. Floating Vehicle Card
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: bottomSafeArea > 0 ? bottomSafeArea + 92.0 : 108.0,
                      child: Container(
                        decoration: BoxDecoration(
                          boxShadow: AppShadows.float,
                          borderRadius: AppRadius.xl,
                        ),
                        child: ListenableBuilder(
                          listenable: _locationProvider,
                          builder: (context, child) {
                            return GlassCard(
                              variant: 'strong',
                              padding: const EdgeInsets.all(20),
                              borderRadius: AppRadius.xl,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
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
                                                const SizedBox(width: 6),
                                                Text(
                                                  'Engine on'.toUpperCase(),
                                                  style: AppTypography.sans(
                                                    fontSize: 10,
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
                                                fontSize: 18,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              'AP40 MA 0321 · $_locationName',
                                              style: AppTypography.sans(
                                                fontSize: 11,
                                                color: AppColors.mutedForeground,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              _lastUpdatedText,
                                              style: AppTypography.sans(
                                                fontSize: 10,
                                                color: AppColors.mutedForeground,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            'Speed'.toUpperCase(),
                                            style: AppTypography.sans(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.mutedForeground,
                                            ).copyWith(letterSpacing: 1.2),
                                          ),
                                          const SizedBox(height: 2),
                                          ShaderMask(
                                            shaderCallback: (bounds) => AppGradients.primary.createShader(bounds),
                                            child: Text(
                                              '${_speed.round()}',
                                              style: AppTypography.display(
                                                fontSize: 32,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            'km/h',
                                            style: AppTypography.sans(
                                              fontSize: 10,
                                              color: AppColors.mutedForeground,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Container(
                                    height: 1,
                                    color: AppColors.border,
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      _buildMetric(
                                        icon: Icons.local_gas_station_rounded,
                                        label: 'Fuel',
                                        value: '78%',
                                        color: AppColors.primary,
                                      ),
                                      _buildMetric(
                                        icon: Icons.battery_charging_full_rounded,
                                        label: 'Battery',
                                        value: '92%',
                                        color: AppColors.success,
                                      ),
                                      _buildToggleMetric(
                                        icon: Icons.key_rounded,
                                        label: 'Ignition',
                                        on: _ignition,
                                        onTap: () {
                                          setState(() {
                                            _ignition = !_ignition;
                                          });
                                          _showNotification(
                                            'Ignition Toggle',
                                            'Ignition has been turned ${_ignition ? "ON" : "OFF"}.',
                                          );
                                        },
                                      ),
                                      _buildToggleMetric(
                                        icon: Icons.ac_unit_rounded,
                                        label: 'AC',
                                        on: _ac,
                                        onTap: () {
                                          setState(() {
                                            _ac = !_ac;
                                          });
                                          _showNotification(
                                            'AC Toggle',
                                            'AC has been turned ${_ac ? "ON" : "OFF"}.',
                                          );
                                        },
                                      ),
                                      _buildMetric(
                                        icon: Icons.wifi_rounded,
                                        label: 'Status',
                                        value: 'OK',
                                        color: AppColors.success,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // 5. Floating Bottom Navigation Bar
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: BottomNav(
                selectedIndex: widget.selectedTab,
                onTap: widget.onTabSelected,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoundFloatingButton({
    required IconData icon,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: active ? AppGradients.primary : null,
          color: active ? null : AppColors.glassStrong,
          border: Border.all(
            color: active ? Colors.transparent : AppColors.glassBorder,
            width: 1,
          ),
          boxShadow: active ? AppShadows.glow : AppShadows.soft,
        ),
        child: Icon(
          icon,
          size: 20,
          color: active ? AppColors.primaryForeground : AppColors.foreground,
        ),
      ),
    );
  }

  Widget _buildLayerOption(String id, String label, IconData icon) {
    final bool active = _layer == id;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _layer = id;
            _layersOpen = false;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            gradient: active ? AppGradients.primary : null,
            borderRadius: BorderRadius.circular(16),
            boxShadow: active ? AppShadows.glow : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 20,
                color: active ? AppColors.primaryForeground : AppColors.foreground,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: AppTypography.sans(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: active ? AppColors.primaryForeground : AppColors.foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSideIconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        color: Colors.transparent,
        child: Icon(
          icon,
          size: 20,
          color: AppColors.foreground,
        ),
      ),
    );
  }

  Widget _buildMetric({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: _showPremiumBottomSheet,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(height: 2),
            Text(
              value,
              style: AppTypography.sans(fontSize: 11, fontWeight: FontWeight.w600),
            ),
            Text(
              label.toUpperCase(),
              style: AppTypography.sans(fontSize: 9, color: AppColors.mutedForeground).copyWith(letterSpacing: 0.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleMetric({
    required IconData icon,
    required String label,
    required bool on,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: on ? AppColors.primary : AppColors.mutedForeground,
            ),
            const SizedBox(height: 2),
            Text(
              on ? 'ON' : 'OFF',
              style: AppTypography.sans(fontSize: 11, fontWeight: FontWeight.w600),
            ),
            Text(
              label.toUpperCase(),
              style: AppTypography.sans(fontSize: 9, color: AppColors.mutedForeground).copyWith(letterSpacing: 0.5),
            ),
          ],
        ),
      ),
    );
  }

  // 9. FUTURE READY ARCHITECTURE: Isolated Extension Points (Comments only)
  /*
  void _integrateOBD2DiagnosticTelemetry() {
    // TODO: Initialize ELM327 Bluetooth/Wi-Fi adapter listener.
    // Stream real-time Engine RPM, Coolant Temperature, Throttle Position, and DTC trouble codes.
  }

  void _scanAndConnectBleBeaconTracker() {
    // TODO: Start flutter_blue_plus scan filtering for SkyFleet beacons.
    // Monitor RSSI signal strength to calculate proximity and notify on anti-theft boundary breach.
  }

  void _initializeGsmFallbackCommandStream() {
    // TODO: Configure SMS listener for remote command triggers (e.g. engine cut-off, sirens).
    // Extract base64 encrypted payloads from incoming gateway SMS.
  }

  void _configureMqttBrokerSubscription() {
    // TODO: Open persistent TCP connection to EMQX or AWS IoT Core broker.
    // Publish telemetry to 'vehicles/AP40MA0321/telemetry' and subscribe to 'vehicles/AP40MA0321/commands'.
  }

  void _synchronizeFirebaseCloudRealtimeDb() {
    // TODO: Bind local LocationProvider stream to Firebase DatabaseReference.
    // Sync telemetry to '/active_trips/AP40MA0321' for multi-tenant web dispatchers.
  }
  */
}
