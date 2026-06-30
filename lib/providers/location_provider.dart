import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'gps_status.dart';
export 'gps_status.dart';

class VehicleLocation {
  final LatLng position;
  final double heading;
  final double speed; // in km/h
  final DateTime lastUpdated;

  VehicleLocation({
    required this.position,
    required this.heading,
    required this.speed,
    required this.lastUpdated,
  });
}

abstract class LocationProvider extends ChangeNotifier {
  VehicleLocation? get currentLocation;
  bool get isInitializing;
  String? get error;
  String get sourceName;
  GpsStatus get gpsStatus;
  String? get currentLocationName;
  
  Future<void> initialize();
  void startTracking();
  void stopTracking();
}
