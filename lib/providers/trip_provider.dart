import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import '../models/trip_model.dart';
import '../providers/location_provider.dart';
import '../services/geocoding_service.dart';

class TripProvider extends ChangeNotifier {
  final List<Trip> _trips = [];
  final LocationProvider locationProvider;

  // Live Trip State
  bool _isLiveTripActive = false;
  DateTime? _liveTripStartTime;
  String _liveTripStartLocation = 'Unknown Location';
  double _liveTripDistance = 0.0;
  double _liveTripMaxSpeed = 0.0;
  List<LatLng> _liveTripRoutePoints = [];
  List<double> _liveTripSpeeds = [];

  Timer? _idleTimer;

  List<Trip> get trips => List.unmodifiable(_trips);

  // Live Trip Getters
  bool get isLiveTripActive => _isLiveTripActive;
  DateTime? get liveTripStartTime => _liveTripStartTime;
  String get liveTripStartLocation => _liveTripStartLocation;
  double get liveTripDistance => _liveTripDistance;
  double get liveTripMaxSpeed => _liveTripMaxSpeed;
  List<LatLng> get liveTripRoutePoints => _liveTripRoutePoints;

  double get liveTripCurrentSpeed => locationProvider.currentLocation?.speed ?? 0.0;

  double get liveTripAvgSpeed {
    if (_liveTripSpeeds.isEmpty) return 0.0;
    return _liveTripSpeeds.reduce((a, b) => a + b) / _liveTripSpeeds.length;
  }

  double get liveTripFuelUsed {
    // Estimate: 14.8 km/L average = ~0.067 Liters per km
    return _liveTripDistance * 0.067;
  }

  Duration get liveTripDuration {
    if (_liveTripStartTime == null) return Duration.zero;
    return DateTime.now().difference(_liveTripStartTime!);
  }

  TripProvider({required this.locationProvider}) {
    _seedTrips();
    locationProvider.addListener(_onLocationUpdated);
  }

  @override
  void dispose() {
    locationProvider.removeListener(_onLocationUpdated);
    _idleTimer?.cancel();
    super.dispose();
  }

  void _seedTrips() {
    final now = DateTime.now();
    _trips.addAll([
      Trip(
        id: '1',
        startLocation: 'Banjara Hills, Hyderabad',
        destination: 'Ram Nagar, Kurnool',
        startTime: now.subtract(const Duration(days: 1, hours: 5)),
        endTime: now.subtract(const Duration(days: 1, hours: 2)),
        duration: const Duration(hours: 3, minutes: 10),
        distance: 210.0,
        avgSpeed: 66.3,
        maxSpeed: 94.0,
        drivingScore: 88,
        fuelUsed: 14.2,
        weather: 'Sunny, 32°C',
        routePoints: [
          const LatLng(17.4126, 78.4354), // Banjara Hills
          const LatLng(17.2403, 78.4294), // Shamshabad
          const LatLng(16.7324, 77.9890), // Jadcherla
          const LatLng(15.8281, 78.0373), // Kurnool
        ],
      ),
      Trip(
        id: '2',
        startLocation: 'Kurnool Bypass, Kurnool',
        destination: 'Nandyal Road, Nandyal',
        startTime: now.subtract(const Duration(days: 2, hours: 4)),
        endTime: now.subtract(const Duration(days: 2, hours: 2, minutes: 45)),
        duration: const Duration(hours: 1, minutes: 15),
        distance: 75.0,
        avgSpeed: 60.0,
        maxSpeed: 82.0,
        drivingScore: 92,
        fuelUsed: 5.1,
        weather: 'Cloudy, 28°C',
        routePoints: [
          const LatLng(15.8281, 78.0373), // Kurnool
          const LatLng(15.4842, 78.4872), // Nandyal
        ],
      ),
      Trip(
        id: '3',
        startLocation: 'Ram Nagar, Kurnool',
        destination: 'C Camp, Kurnool',
        startTime: now.subtract(const Duration(hours: 4)),
        endTime: now.subtract(const Duration(hours: 3, minutes: 45)),
        duration: const Duration(minutes: 15),
        distance: 4.8,
        avgSpeed: 19.2,
        maxSpeed: 38.0,
        drivingScore: 96,
        fuelUsed: 0.4,
        weather: 'Clear, 27°C',
        routePoints: [
          const LatLng(15.8324, 78.0412),
          const LatLng(15.8210, 78.0289),
        ],
      ),
    ]);
  }

  void _onLocationUpdated() async {
    final loc = locationProvider.currentLocation;
    if (loc == null) return;

    final speed = loc.speed;
    final pos = loc.position;

    if (speed > 2.0) {
      // Cancel idle timer since vehicle is moving
      _idleTimer?.cancel();

      if (!_isLiveTripActive) {
        // Start a new live trip!
        _isLiveTripActive = true;
        _liveTripStartTime = DateTime.now();
        _liveTripDistance = 0.0;
        _liveTripMaxSpeed = speed;
        _liveTripRoutePoints = [pos];
        _liveTripSpeeds = [speed];
        
        notifyListeners();

        // Reverse geocode start location
        _liveTripStartLocation = await GeocodingService.reverseGeocode(pos);
        notifyListeners();
      } else {
        // Update active live trip
        final lastPos = _liveTripRoutePoints.last;
        final distanceDelta = const Distance().as(
          LengthUnit.Kilometer,
          lastPos,
          pos,
        );

        _liveTripRoutePoints.add(pos);
        _liveTripDistance += distanceDelta;
        _liveTripSpeeds.add(speed);
        if (speed > _liveTripMaxSpeed) {
          _liveTripMaxSpeed = speed;
        }

        notifyListeners();
      }
    } else {
      // Vehicle is stopped (speed <= 2.0)
      if (_isLiveTripActive && _idleTimer == null) {
        // Start idle timer: if stopped for 20 seconds, finalize the trip.
        // (Shortened for quick testing/simulation in the browser!)
        _idleTimer = Timer(const Duration(seconds: 20), () {
          _finalizeLiveTrip();
        });
      }
    }
  }

  void _finalizeLiveTrip() async {
    if (!_isLiveTripActive) return;

    final now = DateTime.now();
    final endLoc = _liveTripRoutePoints.isNotEmpty
        ? await GeocodingService.reverseGeocode(_liveTripRoutePoints.last)
        : 'Unknown Destination';

    final duration = now.difference(_liveTripStartTime!);
    final avgSpeedVal = liveTripAvgSpeed;

    // Calculate a dynamic driving score based on speeds
    int overspeedEvents = 0;
    for (final s in _liveTripSpeeds) {
      if (s > 80.0) overspeedEvents++;
    }
    int score = 100 - (overspeedEvents * 5);
    if (score < 60) score = 60;

    final newTrip = Trip(
      id: now.millisecondsSinceEpoch.toString(),
      startLocation: _liveTripStartLocation,
      destination: endLoc,
      startTime: _liveTripStartTime!,
      endTime: now,
      duration: duration,
      distance: _liveTripDistance,
      avgSpeed: avgSpeedVal,
      maxSpeed: _liveTripMaxSpeed,
      drivingScore: score,
      fuelUsed: liveTripFuelUsed,
      weather: 'Clear, 28°C',
      routePoints: List.from(_liveTripRoutePoints),
    );

    _trips.insert(0, newTrip);

    // Reset Live Trip State
    _isLiveTripActive = false;
    _liveTripStartTime = null;
    _liveTripStartLocation = 'Unknown Location';
    _liveTripDistance = 0.0;
    _liveTripMaxSpeed = 0.0;
    _liveTripRoutePoints = [];
    _liveTripSpeeds = [];
    _idleTimer = null;

    notifyListeners();
  }

  // Force finalize (e.g. manually clicking "Stop Trip")
  void stopLiveTrip() {
    _finalizeLiveTrip();
  }

  // Statistics Getters
  double get totalDistance => _trips.isEmpty ? 0.0 : _trips.map((t) => t.distance).reduce((a, b) => a + b);
  int get totalTrips => _trips.length;
  
  Duration get totalDriveTime {
    if (_trips.isEmpty) return Duration.zero;
    return _trips.map((t) => t.duration).reduce((a, b) => a + b);
  }

  double get totalFuelConsumed => _trips.isEmpty ? 0.0 : _trips.map((t) => t.fuelUsed).reduce((a, b) => a + b);
  
  double get averageMileage {
    if (totalFuelConsumed == 0.0) return 0.0;
    return totalDistance / totalFuelConsumed;
  }

  double get longestTripDistance => _trips.isEmpty ? 0.0 : _trips.map((t) => t.distance).reduce((a, b) => a > b ? a : b);

  double get todayDistance {
    final today = DateTime.now();
    return _trips
        .where((t) => t.startTime.day == today.day && t.startTime.month == today.month && t.startTime.year == today.year)
        .fold(0.0, (sum, t) => sum + t.distance);
  }

  double get thisWeekDistance {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    return _trips
        .where((t) => t.startTime.isAfter(startOfWeek))
        .fold(0.0, (sum, t) => sum + t.distance);
  }

  double get thisMonthDistance {
    final now = DateTime.now();
    return _trips
        .where((t) => t.startTime.month == now.month && t.startTime.year == now.year)
        .fold(0.0, (sum, t) => sum + t.distance);
  }
}
