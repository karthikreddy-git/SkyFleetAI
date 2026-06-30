import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'ping_animation.dart';

class LatLngTween extends Tween<LatLng> {
  LatLngTween({super.begin, super.end});

  @override
  LatLng lerp(double t) {
    if (begin == null || end == null) return const LatLng(0, 0);
    return LatLng(
      begin!.latitude + (end!.latitude - begin!.latitude) * t,
      begin!.longitude + (end!.longitude - begin!.longitude) * t,
    );
  }
}

class VehicleMap extends StatefulWidget {
  final MapController mapController;
  final LatLng position;
  final double heading;
  final bool follow;
  final String layer; // 'standard' | 'satellite' | 'terrain' | 'hybrid'
  final VoidCallback onUserInteract;

  const VehicleMap({
    super.key,
    required this.mapController,
    required this.position,
    required this.heading,
    required this.follow,
    required this.layer,
    required this.onUserInteract,
  });

  @override
  State<VehicleMap> createState() => _VehicleMapState();
}

class _VehicleMapState extends State<VehicleMap> with TickerProviderStateMixin {
  List<TileLayer>? _cachedTileLayers;
  String? _lastLayer;

  @override
  void initState() {
    super.initState();
    _lastLayer = widget.layer;
    _cachedTileLayers = _buildTileLayers();
  }

  @override
  void didUpdateWidget(VehicleMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (widget.layer != _lastLayer) {
      _lastLayer = widget.layer;
      _cachedTileLayers = _buildTileLayers();
    }

    if (widget.follow && widget.position != oldWidget.position) {
      _animatedMapMove(widget.position, widget.mapController.camera.zoom);
    }
  }

  void _animatedMapMove(LatLng destLocation, double destZoom) {
    final camera = widget.mapController.camera;
    final latTween = Tween<double>(begin: camera.center.latitude, end: destLocation.latitude);
    final lngTween = Tween<double>(begin: camera.center.longitude, end: destLocation.longitude);
    final zoomTween = Tween<double>(begin: camera.zoom, end: destZoom);

    final controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    final animation = CurvedAnimation(parent: controller, curve: Curves.easeOutCubic);

    controller.addListener(() {
      if (mounted) {
        widget.mapController.move(
          LatLng(latTween.evaluate(animation), lngTween.evaluate(animation)),
          zoomTween.evaluate(animation),
        );
      }
    });

    controller.forward().then((_) => controller.dispose());
  }

  List<TileLayer> _buildTileLayers() {
    switch (widget.layer) {
      case 'satellite':
        return [
          TileLayer(
            urlTemplate: 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
            userAgentPackageName: 'com.skyfleet.ai.v9',
          ),
          TileLayer(
            urlTemplate: 'https://{s}.basemaps.cartocdn.com/light_only_labels/{z}/{x}/{y}{r}.png',
            subdomains: const ['a', 'b', 'c', 'd'],
            userAgentPackageName: 'com.skyfleet.ai.v9',
          ),
        ];
      case 'terrain':
        return [
          TileLayer(
            urlTemplate: 'https://{s}.tile.opentopomap.org/{z}/{x}/{y}.png',
            subdomains: const ['a', 'b', 'c'],
            userAgentPackageName: 'com.skyfleet.ai.v9',
          ),
        ];
      case 'hybrid':
        return [
          TileLayer(
            urlTemplate: 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
            userAgentPackageName: 'com.skyfleet.ai.v9',
          ),
          TileLayer(
            urlTemplate: 'https://{s}.basemaps.cartocdn.com/light_only_labels/{z}/{x}/{y}{r}.png',
            subdomains: const ['a', 'b', 'c', 'd'],
            userAgentPackageName: 'com.skyfleet.ai.v9',
          ),
        ];
      case 'standard':
      default:
        return [
          TileLayer(
            urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
            subdomains: const ['a', 'b', 'c'],
            userAgentPackageName: 'com.skyfleet.ai.v9',
          ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.follow) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Fallback standard move on build if not animated
        widget.mapController.move(widget.position, widget.mapController.camera.zoom);
      });
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(24.0),
      child: FlutterMap(
        mapController: widget.mapController,
        options: MapOptions(
          initialCenter: widget.position,
          initialZoom: 16.0,
          minZoom: 3.0,
          maxZoom: 18.0,
          onPositionChanged: (pos, hasGesture) {
            if (hasGesture) {
              widget.onUserInteract();
            }
          },
        ),
        children: [
          ...?_cachedTileLayers,
          TweenAnimationBuilder<LatLng>(
            tween: LatLngTween(begin: widget.position, end: widget.position),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
            builder: (context, animPosition, child) {
              return MarkerLayer(
                markers: [
                  Marker(
                    point: animPosition,
                    width: 56.0,
                    height: 56.0,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        const PingAnimation(size: 56.0, color: Color(0xFF2F6BFF)),
                        Transform.rotate(
                          angle: widget.heading * pi / 180,
                          child: Container(
                            width: 38.0,
                            height: 38.0,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF141E50).withValues(alpha: 0.25),
                                  offset: const Offset(0, 8),
                                  blurRadius: 24,
                                ),
                              ],
                              border: Border.all(
                                color: const Color(0xFF2F6BFF),
                                width: 3,
                              ),
                            ),
                            child: const Icon(
                              Icons.navigation_rounded,
                              size: 20,
                              color: Color(0xFF2F6BFF),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
