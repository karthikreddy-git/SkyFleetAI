import 'location_provider.dart';
import 'phone_location_provider.dart';
// import 'hardware_tracker_provider.dart';

class LocationConfig {
  static LocationProvider? _instance;

  static LocationProvider getProvider() {
    _instance ??= PhoneLocationProvider();
    return _instance!;
  }
}
