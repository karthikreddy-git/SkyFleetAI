import 'package:flutter/foundation.dart';
import '../models/alert_model.dart';
import '../providers/location_provider.dart';
import '../services/geocoding_service.dart';

class AlertProvider extends ChangeNotifier {
  final List<VehicleAlert> _alerts = [];
  final LocationProvider locationProvider;
  
  GpsStatus _lastGpsStatus = GpsStatus.searching;
  double _lastSpeed = 0.0;
  DateTime? _lastOverspeedTime;
  DateTime? _lastMovementTime;

  List<VehicleAlert> get alerts => List.unmodifiable(_alerts);

  AlertProvider({required this.locationProvider}) {
    _seedAlerts();
    _lastGpsStatus = locationProvider.gpsStatus;
    locationProvider.addListener(_onLocationUpdated);
  }

  @override
  void dispose() {
    locationProvider.removeListener(_onLocationUpdated);
    super.dispose();
  }

  void _seedAlerts() {
    final now = DateTime.now();
    _alerts.addAll([
      VehicleAlert(
        id: '1',
        type: 'Overspeed',
        icon: 'speed',
        title: 'Overspeed detected',
        description: 'Vehicle hit 94 km/h on NH-65 (limit 80).',
        timestamp: now.subtract(const Duration(minutes: 2)),
        location: 'NH-65',
        priority: AlertPriority.critical,
        category: AlertCategory.driving,
        isRead: false,
      ),
      VehicleAlert(
        id: '2',
        type: 'Geofence',
        icon: 'fence',
        title: 'Left home geofence',
        description: 'Triber exited \'Home\' radius.',
        timestamp: now.subtract(const Duration(minutes: 18)),
        location: 'Near Home',
        priority: AlertPriority.high,
        category: AlertCategory.gps,
        isRead: false,
      ),
      VehicleAlert(
        id: '3',
        type: 'Battery',
        icon: 'battery_alert',
        title: '12V battery healthy',
        description: 'Auto-diagnostic completed, all systems nominal.',
        timestamp: now.subtract(const Duration(hours: 1)),
        location: 'Ram Nagar, Kurnool',
        priority: AlertPriority.low,
        category: AlertCategory.health,
        isRead: true,
      ),
      VehicleAlert(
        id: '4',
        type: 'Maintenance',
        icon: 'build',
        title: 'Service reminder',
        description: 'Engine oil change due in 1,240 km.',
        timestamp: now.subtract(const Duration(hours: 4)),
        location: 'C Camp, Kurnool',
        priority: AlertPriority.medium,
        category: AlertCategory.health,
        isRead: false,
      ),
      VehicleAlert(
        id: '5',
        type: 'Ignition',
        icon: 'key',
        title: 'Ignition on',
        description: 'Triber started at Banjara Hills.',
        timestamp: now.subtract(const Duration(hours: 10)),
        location: 'Banjara Hills, Hyderabad',
        priority: AlertPriority.medium,
        category: AlertCategory.security,
        isRead: true,
      ),
    ]);
  }

  void _onLocationUpdated() async {
    final loc = locationProvider.currentLocation;
    final gpsStatus = locationProvider.gpsStatus;

    // 1. GPS Status Alerts
    if (gpsStatus != _lastGpsStatus) {
      if (gpsStatus == GpsStatus.lost && _lastGpsStatus != GpsStatus.lost) {
        _generateAlert(
          type: 'GPS',
          icon: 'gps_off',
          title: 'GPS Signal Lost',
          description: 'Vehicle tracker has lost connection with GPS satellites.',
          priority: AlertPriority.critical,
          category: AlertCategory.gps,
        );
      } else if (gpsStatus == GpsStatus.connected && _lastGpsStatus == GpsStatus.lost) {
        _generateAlert(
          type: 'GPS',
          icon: 'gps_fixed',
          title: 'GPS Signal Restored',
          description: 'Tracker successfully re-acquired satellite lock.',
          priority: AlertPriority.low,
          category: AlertCategory.gps,
        );
      }
      _lastGpsStatus = gpsStatus;
    }

    if (loc == null) return;

    // 2. Overspeed Alerts (Speed > 80 km/h)
    if (loc.speed > 80.0) {
      final now = DateTime.now();
      if (_lastOverspeedTime == null || now.difference(_lastOverspeedTime!) > const Duration(minutes: 2)) {
        _lastOverspeedTime = now;
        final locationName = await GeocodingService.reverseGeocode(loc.position);
        _generateAlert(
          type: 'Overspeed',
          icon: 'speed',
          title: 'Overspeed detected',
          description: 'Vehicle is traveling at ${loc.speed.toStringAsFixed(0)} km/h (limit 80).',
          priority: AlertPriority.critical,
          category: AlertCategory.driving,
          customLocation: locationName,
        );
      }
    }

    // 3. Ignition / Movement Alerts (speed transition from <= 2.0 to > 2.0)
    if (loc.speed > 2.0 && _lastSpeed <= 2.0) {
      final now = DateTime.now();
      if (_lastMovementTime == null || now.difference(_lastMovementTime!) > const Duration(minutes: 2)) {
        _lastMovementTime = now;
        final locationName = await GeocodingService.reverseGeocode(loc.position);
        _generateAlert(
          type: 'Ignition',
          icon: 'key',
          title: 'Vehicle started moving',
          description: 'Triber started moving near $locationName.',
          priority: AlertPriority.medium,
          category: AlertCategory.security,
          customLocation: locationName,
        );
      }
    }

    _lastSpeed = loc.speed;
  }

  void _generateAlert({
    required String type,
    required String icon,
    required String title,
    required String description,
    required AlertPriority priority,
    required AlertCategory category,
    String? customLocation,
  }) async {
    final now = DateTime.now();
    String locationName = customLocation ?? 'Location unavailable';

    if (customLocation == null && locationProvider.currentLocation != null) {
      locationName = await GeocodingService.reverseGeocode(
        locationProvider.currentLocation!.position,
      );
    }

    final newAlert = VehicleAlert(
      id: now.millisecondsSinceEpoch.toString(),
      type: type,
      icon: icon,
      title: title,
      description: description,
      timestamp: now,
      location: locationName,
      priority: priority,
      category: category,
      isRead: false,
    );

    _alerts.insert(0, newAlert); // Add to the top of the timeline
    notifyListeners();
  }

  void addAlert(VehicleAlert alert) {
    _alerts.insert(0, alert);
    notifyListeners();
  }

  void markAsRead(String id) {
    final index = _alerts.indexWhere((a) => a.id == id);
    if (index != -1) {
      _alerts[index] = _alerts[index].copyWith(isRead: true);
      notifyListeners();
    }
  }

  void markAllAsRead() {
    for (int i = 0; i < _alerts.length; i++) {
      if (!_alerts[i].isRead) {
        _alerts[i] = _alerts[i].copyWith(isRead: true);
      }
    }
    notifyListeners();
  }

  void deleteAlert(String id) {
    _alerts.removeWhere((a) => a.id == id);
    notifyListeners();
  }

  void clearAll() {
    _alerts.clear();
    notifyListeners();
  }
}
