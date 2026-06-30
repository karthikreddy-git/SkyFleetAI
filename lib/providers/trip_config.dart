import 'trip_provider.dart';
import 'location_config.dart';

class TripConfig {
  static final TripProvider _provider = TripProvider(
    locationProvider: LocationConfig.getProvider(),
  );

  static TripProvider getProvider() {
    return _provider;
  }
}
