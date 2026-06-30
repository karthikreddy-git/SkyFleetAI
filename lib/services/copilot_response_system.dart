import '../providers/location_provider.dart';
import '../providers/location_config.dart';
import 'ai_pipeline/language_detector.dart';
import 'ai_pipeline/intent_classifier.dart';
import 'ai_pipeline/response_router.dart';
import 'ai_pipeline/conversation_context_manager.dart';

class CopilotResponseSystem {
  static Future<String> getResponse({
    required String query,
    required VehicleLocation? currentLocation,
    required GpsStatus gpsStatus,
    required List<Map<String, String>> history,
  }) async {
    // 1. Save User Message to Context
    final context = ConversationContextManager();
    context.addMessage('user', query);

    // 2. Language Detection
    final language = LanguageDetector.detect(query);

    // 3. Intent Classification
    final intent = IntentClassifier.classify(query);

    // 4. Get currentLocationName from the shared provider
    final String? currentLocationName = LocationConfig.getProvider().currentLocationName;

    // 5. Route & Generate Response
    final response = await ResponseRouter.route(
      query: query,
      intent: intent,
      language: language,
      currentLocation: currentLocation,
      currentLocationName: currentLocationName,
      gpsStatus: gpsStatus,
      history: history,
    );

    // 6. Save Assistant Response to Context
    context.addMessage('assistant', response);

    return response;
  }
}
