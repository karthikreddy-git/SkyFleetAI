import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class GeocodingService {
  static String? _cachedLocation;
  static LatLng? _cachedPosition;

  static Future<String> reverseGeocode(LatLng position) async {
    // 6. PERFORMANCE: Cache results. Only refresh when moved > 50 meters.
    if (_cachedLocation != null && _cachedPosition != null) {
      final double distance = const Distance().distance(_cachedPosition!, position);
      if (distance < 50) {
        return _cachedLocation!;
      }
    }

    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=json&lat=${position.latitude}&lon=${position.longitude}&zoom=18&addressdetails=1'
      );
      final response = await http.get(url, headers: {
        'User-Agent': 'SkyFleetAI/9.0 (com.skyfleet.ai.v9)',
      });

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final address = data['address'];
        if (address != null) {
          final road = address['road'];
          final suburb = address['suburb'] ?? address['neighbourhood'];
          final city = address['city'] ?? address['town'] ?? address['village'] ?? address['county'];
          
          final List<String> parts = [];
          if (road != null) parts.add(road);
          if (suburb != null) parts.add(suburb);
          if (city != null) parts.add(city);

          if (parts.isNotEmpty) {
            final result = parts.take(2).join(', '); // Show best 2 details (e.g. Road, Suburb or Suburb, City)
            _cachedLocation = result;
            _cachedPosition = position;
            return result;
          }
        }
        final displayName = data['display_name'];
        if (displayName != null) {
          final result = displayName.toString().split(',').take(2).join(',').trim();
          _cachedLocation = result;
          _cachedPosition = position;
          return result;
        }
      }
      return 'Location unavailable';
    } catch (e) {
      return _cachedLocation ?? 'Location unavailable';
    }
  }
}
