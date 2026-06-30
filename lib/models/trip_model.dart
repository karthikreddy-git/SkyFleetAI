import 'package:latlong2/latlong.dart';

class Trip {
  final String id;
  final String startLocation;
  final String destination;
  final DateTime startTime;
  final DateTime endTime;
  final Duration duration;
  final double distance; // in km
  final double avgSpeed; // in km/h
  final double maxSpeed; // in km/h
  final int drivingScore;
  final double fuelUsed; // in Liters
  final String? weather;
  final List<LatLng> routePoints;

  Trip({
    required this.id,
    required this.startLocation,
    required this.destination,
    required this.startTime,
    required this.endTime,
    required this.duration,
    required this.distance,
    required this.avgSpeed,
    required this.maxSpeed,
    required this.drivingScore,
    required this.fuelUsed,
    this.weather,
    required this.routePoints,
  });

  Trip copyWith({
    String? id,
    String? startLocation,
    String? destination,
    DateTime? startTime,
    DateTime? endTime,
    Duration? duration,
    double? distance,
    double? avgSpeed,
    double? maxSpeed,
    int? drivingScore,
    double? fuelUsed,
    String? weather,
    List<LatLng>? routePoints,
  }) {
    return Trip(
      id: id ?? this.id,
      startLocation: startLocation ?? this.startLocation,
      destination: destination ?? this.destination,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      duration: duration ?? this.duration,
      distance: distance ?? this.distance,
      avgSpeed: avgSpeed ?? this.avgSpeed,
      maxSpeed: maxSpeed ?? this.maxSpeed,
      drivingScore: drivingScore ?? this.drivingScore,
      fuelUsed: fuelUsed ?? this.fuelUsed,
      weather: weather ?? this.weather,
      routePoints: routePoints ?? this.routePoints,
    );
  }
}
