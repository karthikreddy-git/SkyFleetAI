import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'location_provider.dart';
import '../services/geocoding_service.dart';

class PhoneLocationProvider extends ChangeNotifier implements LocationProvider {
  VehicleLocation? _currentLocation;
  bool _isInitializing = false;
  String? _error;
  late GpsStatus _gpsStatus;
  String? _currentLocationName;
  StreamSubscription<Position>? _positionStreamSubscription;
  Timer? _gpsTimeoutTimer;
  bool _isDisposed = false;

  PhoneLocationProvider() {
    _gpsStatus = GpsStatus.searching;
  }

  @override
  VehicleLocation? get currentLocation => _currentLocation;

  @override
  bool get isInitializing => _isInitializing;

  @override
  String? get error => _error;

  @override
  String? get currentLocationName => _currentLocationName;

  @override
  String get sourceName => 'GPS';

  @override
  GpsStatus get gpsStatus => _gpsStatus;

  @override
  Future<void> initialize() async {
    _isInitializing = true;
    _error = null;
    _gpsStatus = GpsStatus.searching;
    notifyListeners();

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _error = 'Location services are disabled.';
        _gpsStatus = GpsStatus.lost;
        _isInitializing = false;
        notifyListeners();
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _error = 'permission_denied';
          _gpsStatus = GpsStatus.lost;
          _isInitializing = false;
          notifyListeners();
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _error = 'permission_denied_forever';
        _gpsStatus = GpsStatus.lost;
        _isInitializing = false;
        notifyListeners();
        return;
      }

      final Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 5),
      );
      _updatePosition(position);
    } catch (e) {
      _error = 'Failed to initialize location: $e';
      _gpsStatus = GpsStatus.lost;
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  @override
  void startTracking() {
    if (_positionStreamSubscription != null) return;

    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 1, // Update every 1 meter
    );

    _positionStreamSubscription = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen(
      (Position position) {
        _updatePosition(position);
      },
      onError: (dynamic err) {
        _error = 'Error tracking location: $err';
        _gpsStatus = GpsStatus.lost;
        notifyListeners();
      },
    );

    _resetTimeoutTimer();
  }

  @override
  void stopTracking() {
    _positionStreamSubscription?.cancel();
    _positionStreamSubscription = null;
    _gpsTimeoutTimer?.cancel();
    _gpsTimeoutTimer = null;
  }

  void _updatePosition(Position position) async {
    final double speedKmH = position.speed * 3.6;
    final latLng = LatLng(position.latitude, position.longitude);
    
    _currentLocation = VehicleLocation(
      position: latLng,
      heading: position.heading,
      speed: speedKmH > 0 ? speedKmH : 0.0,
      lastUpdated: DateTime.now(),
    );
    _error = null;
    _gpsStatus = GpsStatus.connected;
    notifyListeners();

    _resetTimeoutTimer();

    try {
      final name = await GeocodingService.reverseGeocode(latLng);
      _currentLocationName = name;
      notifyListeners();
    } catch (_) {}
  }

  void _resetTimeoutTimer() {
    _gpsTimeoutTimer?.cancel();
    _gpsTimeoutTimer = Timer(const Duration(seconds: 10), () {
      if (_gpsStatus == GpsStatus.connected) {
        _gpsStatus = GpsStatus.lost;
        notifyListeners();
      }
    });
  }

  @override
  void notifyListeners() {
    if (!_isDisposed) {
      super.notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    stopTracking();
    super.dispose();
  }
}
