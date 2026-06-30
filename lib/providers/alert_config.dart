import 'alert_provider.dart';
import 'location_config.dart';

class AlertConfig {
  static final AlertProvider _provider = AlertProvider(
    locationProvider: LocationConfig.getProvider(),
  );

  static AlertProvider getProvider() {
    return _provider;
  }
}
