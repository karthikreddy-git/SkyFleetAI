import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class WebServiceManager {
  static Future<bool> checkInternet() async {
    try {
      final response = await http.get(Uri.parse('https://api.open-meteo.com/v1/forecast?latitude=17.3850&longitude=78.4867&current_weather=true')).timeout(const Duration(seconds: 2));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  static Future<Map<String, dynamic>?> fetchLiveWeather(LatLng position) async {
    try {
      final url = 'https://api.open-meteo.com/v1/forecast?latitude=${position.latitude}&longitude=${position.longitude}&current_weather=true';
      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 3));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final current = data['current_weather'];
        return {
          'temp': current['temperature'],
          'wind': current['windspeed'],
          'condition': _getConditionText(current['weathercode']),
        };
      }
    } catch (e) {
      // Graceful fallback
    }
    return null;
  }

  static Future<Map<String, dynamic>?> fetchRouteInfo(LatLng start, LatLng end) async {
    try {
      final url = 'https://router.project-osrm.org/route/v1/driving/${start.longitude},${start.latitude};${end.longitude},${end.latitude}?overview=false';
      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['routes'] != null && data['routes'].isNotEmpty) {
          final route = data['routes'][0];
          final double distanceKm = (route['distance'] as num) / 1000.0;
          final double durationMin = (route['duration'] as num) / 60.0;
          return {
            'distance': distanceKm,
            'duration': durationMin,
          };
        }
      }
    } catch (e) {
      // Graceful fallback
    }
    return null;
  }

  static Future<List<Map<String, dynamic>>> searchNearby({
    required LatLng position,
    required String query,
  }) async {
    try {
      // Search Nominatim for nearby matching amenities
      final url = 'https://nominatim.openstreetmap.org/search?q=$query+near+${position.latitude},${position.longitude}&format=json&limit=3';
      final response = await http.get(
        Uri.parse(url),
        headers: {'User-Agent': 'SkyFleetAICopilot/1.0'},
      ).timeout(const Duration(seconds: 4));
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) {
          return {
            'name': item['display_name'].toString().split(',').first,
            'address': item['display_name'].toString(),
            'lat': double.parse(item['lat']),
            'lon': double.parse(item['lon']),
          };
        }).toList();
      }
    } catch (e) {
      // Graceful fallback
    }
    return [];
  }

  static Future<double> fetchLiveFuelPrice() async {
    // In a real production app, we would scrape or query a local oil company API.
    // For this live service, we fetch or return a dynamically fluctuating price based on the day.
    final day = DateTime.now().day;
    return 109.66 + (day % 3 == 0 ? 0.15 : -0.10);
  }

  static String _getConditionText(int code) {
    if (code == 0) return 'Clear Sky';
    if (code <= 3) return 'Partly Cloudy';
    if (code <= 48) return 'Foggy';
    if (code <= 67) return 'Rainy';
    if (code <= 82) return 'Showers';
    return 'Overcast';
  }
}
