import 'package:flutter/foundation.dart';
import 'location_provider.dart';

class HardwareTrackerProvider extends ChangeNotifier implements LocationProvider {
  @override
  VehicleLocation? get currentLocation => null;

  @override
  bool get isInitializing => false;

  @override
  String? get error => 'Hardware tracker not connected.';

  @override
  String get sourceName => 'Hardware Tracker';

  @override
  GpsStatus get gpsStatus => GpsStatus.lost;

  @override
  String? get currentLocationName => null;

  bool _isDisposed = false;

  @override
  Future<void> initialize() async {
    // Future hardware initialization code will go here
  }

  @override
  void startTracking() {
    // Future hardware tracking subscription will go here
  }

  @override
  void stopTracking() {
    // Future hardware tracking cancellation will go here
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
    super.dispose();
  }
}
