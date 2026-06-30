import 'package:latlong2/latlong.dart';
import 'intent_classifier.dart';

class ConversationContextManager {
  static final ConversationContextManager _instance = ConversationContextManager._internal();

  factory ConversationContextManager() {
    return _instance;
  }

  ConversationContextManager._internal();

  // Conversation Memory
  final List<Map<String, String>> _messages = [];

  // Context Variables
  CopilotIntent? lastIntent;
  String? lastDestination;
  Map<String, dynamic>? lastRoute;
  String? lastEta;
  double? lastFuelPercent;
  double? lastRange;
  String? lastWeatherResult;
  List<Map<String, dynamic>>? lastNearbySearch;
  Map<String, dynamic>? lastTelemetrySnapshot;
  List<String>? lastRecommendation;
  LatLng? lastVehicleLocation;
  String? lastReasoningResult;
  int? lastDrivingScore;
  String? lastMaintenanceReport;

  List<Map<String, String>> get messages => List.unmodifiable(_messages);

  void addMessage(String role, String content) {
    _messages.add({'role': role, 'content': content});
    if (_messages.length > 20) {
      _messages.removeAt(0);
    }
  }

  void clear() {
    _messages.clear();
    lastIntent = null;
    lastDestination = null;
    lastRoute = null;
    lastEta = null;
    lastFuelPercent = null;
    lastRange = null;
    lastWeatherResult = null;
    lastNearbySearch = null;
    lastTelemetrySnapshot = null;
    lastRecommendation = null;
    lastVehicleLocation = null;
    lastReasoningResult = null;
    lastDrivingScore = null;
    lastMaintenanceReport = null;
  }
}
