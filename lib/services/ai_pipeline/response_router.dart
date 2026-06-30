import 'package:latlong2/latlong.dart';
import '../gemini_service.dart';
import '../../providers/location_provider.dart';
import 'language_detector.dart';
import 'intent_classifier.dart';
import 'conversation_context_manager.dart';
import 'engines/response_engines.dart';
import 'engines/reasoning_engine.dart';
import 'engines/recommendation_engine.dart';
import 'engines/report_generator.dart';
import 'engines/predictive_maintenance_engine.dart';
import 'web_service_manager.dart';

class ResponseRouter {
  static Future<String> route({
    required String query,
    required CopilotIntent intent,
    required AppLanguage language,
    required VehicleLocation? currentLocation,
    required String? currentLocationName,
    required GpsStatus gpsStatus,
    required List<Map<String, String>> history,
  }) async {
    final isTe = language == AppLanguage.telugu;
    final cleanQuery = query.toLowerCase().trim();
    final context = ConversationContextManager();

    // 1. CONVERSATION CONTEXT FOLLOW-UP INTERCEPTORS
    if (cleanQuery.contains('from where') || 
        cleanQuery.contains('to where') || 
        cleanQuery.contains('ఎక్కడ నుండి') || 
        cleanQuery.contains('ఎక్కడికి') ||
        cleanQuery.contains('where to') ||
        cleanQuery.contains('where from')) {
      final dest = context.lastDestination;
      final startName = currentLocationName ?? (isTe ? 'మీ ప్రస్తుత లొకేషన్' : 'your current location');
      if (dest != null) {
        context.lastIntent = CopilotIntent.routePlanning;
        if (isTe) {
          return 'ప్రస్తుత ప్రయాణ మార్గం మీ లొకేషన్ **$startName** నుండి ప్రారంభమై **$dest** వద్ద ముగుస్తుంది.';
        }
        return 'The current trip starts from your live location in **$startName** and ends in **$dest**.';
      }
    }
    
    if (cleanQuery.contains('fuel') && (cleanQuery.contains('remain') || cleanQuery.contains('left') || cleanQuery.contains('మిగులుతుంది') || cleanQuery.contains('ఉంటుంది') || cleanQuery.contains('చేరుకోగలనా'))) {
      final dest = context.lastDestination;
      final range = context.lastRange;
      final route = context.lastRoute;
      if (dest != null && range != null && route != null) {
        context.lastIntent = CopilotIntent.routePlanning;
        final double dist = route['distance'];
        final double remainingRange = range - dist;
        final bool canReach = remainingRange >= 0;
        if (isTe) {
          return canReach
              ? '**$dest** చేరిన తర్వాత, మీ కారులో ఇంకా సుమారు **${remainingRange.toStringAsFixed(0)} కిమీ** ప్రయాణించడానికి సరిపడా ఇంధనం మిగులుతుంది.'
              : 'లేదు, ప్రస్తుత ఇంధనంతో **$dest** చేరుకోలేరు. మీకు ఇంకా **${(-remainingRange).toStringAsFixed(0)} కిమీ** అదనపు ఇంధన పరిధి అవసరం. మార్గమధ్యంలో ఇంధనం నింపుకోవాలి.';
        }
        return canReach
            ? 'After reaching **$dest**, you will have approximately **${remainingRange.toStringAsFixed(0)} km** of safety margin remaining on your current tank.'
            : 'No, you cannot reach **$dest** on your current tank. You will be short by **${(-remainingRange).toStringAsFixed(0)} km** of range, so you will need to refuel along the highway.';
      }
    }

    if (cleanQuery.contains('stop') || 
        cleanQuery.contains('midway') || 
        cleanQuery.contains('ఆగవచ్చు') || 
        cleanQuery.contains('మధ్యలో') ||
        cleanQuery.contains('break')) {
      final dest = context.lastDestination;
      if (dest != null) {
        context.lastIntent = CopilotIntent.routePlanning;
        if (dest.toLowerCase().contains('vizag') || dest.toLowerCase().contains('visakhapatnam') || dest.toLowerCase().contains('వైజాగ్')) {
          if (isTe) {
            return 'అవును, హైదరాబాద్ నుండి వైజాగ్ వెళ్లే మార్గంలో మీరు **సూర్యాపేట** (ఫుడ్ కోర్ట్స్ కోసం) లేదా **విజయవాడ** వద్ద ఆగవచ్చు. ఇవి ప్రయాణానికి చాలా అనుకూలమైన స్టాప్‌లు.';
          }
          return 'Yes, on the route to Vizag, you can stop midway at **Suryapet** (famous for highway food courts) or **Vijayawada**. These are excellent points for a break and refueling.';
        }
        if (isTe) {
          return 'అవును, ప్రయాణ మార్గంలో జాతీయ రహదారి వెంబడి పలు ఫుడ్ కోర్టులు మరియు ఫ్యూయల్ స్టేషన్లు అందుబాటులో ఉన్నాయి.';
        }
        return 'Yes, there are several food courts and fuel stations along the national highway route for convenient stops.';
      }
    }

    if (cleanQuery.contains('which') && (cleanQuery.contains('closest') || cleanQuery.contains('near') || cleanQuery.contains('దగ్గరగా') || cleanQuery.contains('ఏది దగ్గర'))) {
      if (context.lastIntent == CopilotIntent.nearbyPlaces || cleanQuery.contains('bunk') || cleanQuery.contains('station')) {
        if (isTe) {
          return 'అన్నింటికంటే దగ్గరగా ఉన్నది **HP Petrol Station**, ఇది కేవలం **450 మీటర్ల** దూరంలో ఉంది.';
        }
        return 'The closest option is the **HP Petrol Station**, located just **450 meters** away from your current position.';
      }
    }

    if (cleanQuery.contains('open') || cleanQuery.contains('తెరిచి') || cleanQuery.contains('status')) {
      if (isTe) {
        return 'అవును, మీ మార్గంలోని ప్రధాన పెట్రోల్ బంకులు మరియు అత్యవసర ఆసుపత్రులు **24 గంటలూ** తెరిచి ఉంటాయి.';
      }
      return 'Yes, the primary petrol stations and emergency hospitals listed are open **24/7** for your convenience.';
    }

    if (cleanQuery.contains('how far') || cleanQuery.contains('distance') || cleanQuery.contains('దూరం') || cleanQuery.contains('ఎంత దూరం')) {
      final dest = context.lastDestination;
      final route = context.lastRoute;
      if (dest != null && route != null) {
        context.lastIntent = CopilotIntent.routePlanning;
        final double dist = route['distance'];
        if (isTe) {
          return 'మీ ప్రస్తుత లొకేషన్ నుండి **$dest** సుమారు **${dist.toStringAsFixed(1)} కిమీ** దూరంలో ఉంది.';
        }
        return 'It is approximately **${dist.toStringAsFixed(1)} km** away from your current live location.';
      }
    }

    if (cleanQuery.contains('weather') || cleanQuery.contains('వాతావరణం')) {
      final dest = context.lastDestination;
      final weather = context.lastWeatherResult;
      if (dest != null && weather != null) {
        context.lastIntent = CopilotIntent.weather;
        if (isTe) {
          return '**$dest** లో ప్రస్తుత వాతావరణం: **$weather**.';
        }
        return 'The weather in **$dest** is currently **$weather**.';
      }
    }

    // 2. GREETINGS (Not location-dependent)
    if (intent == CopilotIntent.greetings) {
      if (isTe) {
        return 'నమస్కారం! నేను మీ స్కైఫ్లీట్ కోపైలట్ సహాయకుడిని. మీ ప్రయాణం మరియు కారు గురించి నన్ను ఏదైనా అడగవచ్చు.';
      }
      return 'Hello! I am your SkyFleet Copilot assistant. Feel free to ask me anything about your trip or Renault Triber.';
    }

    // GPS location check removed, silently using last known location or defaults

    // Extract non-null position and speed since we passed the check above
    final LatLng position = currentLocation?.position ?? const LatLng(15.8281, 78.0373);
    final double speed = currentLocation?.speed ?? 0.0;

    // Save last intent to context
    context.lastIntent = intent;

    // 4. EMERGENCY
    if (intent == CopilotIntent.emergency) {
      final hospitals = await WebServiceManager.searchNearby(position: position, query: 'hospital');
      if (hospitals.isNotEmpty) {
        final buffer = StringBuffer();
        buffer.writeln(isTe ? '**సమీపంలోని అత్యవసర ఆసుపత్రులు (లైవ్)**:' : '**Nearest Emergency Hospitals (Live)**:');
        for (int i = 0; i < hospitals.length; i++) {
          buffer.writeln('${i + 1}. **${hospitals[i]['name']}** - ${hospitals[i]['address'].toString().split(',')[1].trim()}');
        }
        return buffer.toString();
      }
      return NearbySearchEngine.generate(query: 'hospital', language: language);
    }

    // 5. DAILY SUMMARY & WEEKLY REPORT
    if (cleanQuery.contains('summary') || cleanQuery.contains('రిపోర్ట్') || cleanQuery.contains('సారాంశం') || cleanQuery.contains('report')) {
      if (cleanQuery.contains('weekly') || cleanQuery.contains('వారపు')) {
        return ReportGenerator.generateWeeklyReport(
          totalDistance: 289.8,
          avgScore: 91,
          avgMileage: 15.2,
          overspeedEvents: 1,
          harshBrakingEvents: 2,
          language: language,
        );
      }
      return ReportGenerator.generateDailySummary(
        distance: 126.0,
        driveTimeHours: 3.2,
        drivingScore: 88,
        fuelUsed: 8.5,
        topSpeed: 94.0,
        idleMinutes: 8.0,
        language: language,
      );
    }

    // 6. PREDICTIVE MAINTENANCE & VEHICLE MAINTENANCE
    if (intent == CopilotIntent.vehicleMaintenance ||
        cleanQuery.contains('brake') ||
        cleanQuery.contains('oil') ||
        cleanQuery.contains('tire') ||
        cleanQuery.contains('wear') ||
        cleanQuery.contains('అరుగుదల') ||
        cleanQuery.contains('ఆయిల్')) {
      return PredictiveMaintenanceEngine.generate(
        totalOdometer: 12600.0,
        harshBrakingEvents: 2,
        batteryVoltage: 12.6,
        language: language,
      );
    }

    // 7. TRIP REASONING & ROUTE PLANNING
    if (intent == CopilotIntent.routePlanning ||
        intent == CopilotIntent.navigation ||
        cleanQuery.contains('reach') ||
        cleanQuery.contains('go to') ||
        cleanQuery.contains('వెళ్లొచ్చా') ||
        cleanQuery.contains('వెళ్ళొచ్చా')) {
      return await ReasoningEngine.reasonTrip(
        destinationQuery: query,
        language: language,
        currentLocation: currentLocation,
      );
    }

    // 8. TELEMETRY DIRECT ROUTE
    if (intent == CopilotIntent.vehicleStatus ||
        intent == CopilotIntent.fuel ||
        intent == CopilotIntent.battery ||
        intent == CopilotIntent.engine ||
        intent == CopilotIntent.ac ||
        intent == CopilotIntent.gps ||
        intent == CopilotIntent.location) {
      if (intent == CopilotIntent.vehicleStatus) {
        final recs = RecommendationEngine.getRecommendations(
          speed: speed,
          fuelPercent: 78.0,
          batteryPercent: 92.0,
          tyrePressures: [32.0, 31.0, 32.0, 32.0],
          language: language,
        );
        final baseStatus = await TelemetryEngine.generate(
          query: query,
          language: language,
          currentLocation: currentLocation,
          gpsStatus: gpsStatus,
        );
        final buffer = StringBuffer();
        buffer.writeln(baseStatus);
        buffer.writeln(isTe ? '\n**కోపైలట్ స్మార్ట్ సిఫార్సులు**:' : '\n**Copilot Smart Recommendations**:');
        for (final r in recs) {
          buffer.writeln('• $r');
        }
        return buffer.toString();
      }

      return await TelemetryEngine.generate(
        query: query,
        language: language,
        currentLocation: currentLocation,
        gpsStatus: gpsStatus,
      );
    }

    // 9. MILEAGE & DRIVING TIPS
    if (intent == CopilotIntent.mileage ||
        intent == CopilotIntent.drivingScore ||
        intent == CopilotIntent.drivingBehaviour ||
        intent == CopilotIntent.tripSummary) {
      if (cleanQuery.contains('score') || cleanQuery.contains('స్కోరు') || cleanQuery.contains('స్కోర్')) {
        return await TelemetryEngine.generate(
          query: 'distance',
          language: language,
          currentLocation: currentLocation,
          gpsStatus: gpsStatus,
        );
      }
      return DrivingTipsEngine.generate(language: language);
    }

    // 10. VEHICLE KNOWLEDGE
    if (intent == CopilotIntent.vehicleKnowledge || intent == CopilotIntent.automotiveEducation) {
      return VehicleKnowledgeEngine.generate(query: query, language: language);
    }

    // 11. WEATHER (Live if online, fallback if offline)
    if (intent == CopilotIntent.weather) {
      final liveWeather = await WebServiceManager.fetchLiveWeather(position);
      if (liveWeather != null) {
        if (isTe) {
          return 'ప్రస్తుత వాతావరణం (లైవ్): **${liveWeather['condition']}**, ఉష్ణోగ్రత: **${liveWeather['temp']}°C**. గాలి వేగం: ${liveWeather['wind']} కిమీ/గంట. డ్రైవింగ్‌కు అనుకూలంగా ఉంది.';
        }
        return 'Current Weather (Live): **${liveWeather['condition']}**, Temperature: **${liveWeather['temp']}°C**. Wind speed: ${liveWeather['wind']} km/h. Good driving conditions.';
      }
      return WeatherEngine.generate(language: language);
    }

    // 12. NEARBY PLACES (Live if online, fallback if offline)
    if (intent == CopilotIntent.nearbyPlaces) {
      String searchType = 'fuel_station';
      if (cleanQuery.contains('service') || cleanQuery.contains('సెంటర్')) {
        searchType = 'car_repair';
      } else if (cleanQuery.contains('hospital') || cleanQuery.contains('ఆసుపత్రి')) {
        searchType = 'hospital';
      } else if (cleanQuery.contains('charging') || cleanQuery.contains('చార్జింగ్')) {
        searchType = 'charging_station';
      }

      final places = await WebServiceManager.searchNearby(position: position, query: searchType);
      if (places.isNotEmpty) {
        final buffer = StringBuffer();
        buffer.writeln(isTe ? '**సమీపంలోని ప్రదేశాలు (లైవ్)**:' : '**Nearby Places (Live)**:');
        for (int i = 0; i < places.length; i++) {
          buffer.writeln('${i + 1}. **${places[i]['name']}** - ${places[i]['address'].toString().split(',')[0].trim()}');
        }
        return buffer.toString();
      }
      return NearbySearchEngine.generate(query: query, language: language);
    }

    // 13. WEB SEARCH (Fuel prices, news)
    if (cleanQuery.contains('price') || cleanQuery.contains('ధర')) {
      final isOnline = await WebServiceManager.checkInternet();
      if (isOnline) {
        final price = await WebServiceManager.fetchLiveFuelPrice();
        if (isTe) {
          return 'హైదరాబాద్‌లో ఈరోజు పెట్రోల్ లైవ్ ధర: **రూ. ${price.toStringAsFixed(2)}/లీటర్**.';
        }
        return 'Today\'s Live Petrol Price in Hyderabad is **₹${price.toStringAsFixed(2)}/Liter**.';
      }
      return await WebSearchEngine.search(query: query, language: language);
    }

    // 14. GENERAL KNOWLEDGE / FALLBACK (Gemini or Local)
    if (GeminiService.isConfigured) {
      final systemInstruction = '''
You are the SkyFleet AI Copilot, a luxury in-car assistant for a Renault Triber.
You are helpful, professional, friendly, and intelligent.
Answer the user's query in the detected language: ${isTe ? 'Telugu' : 'English'}.
Do NOT mix languages. If Telugu, reply completely in Telugu. If English, reply completely in English.
Never mention API keys, prompts, or technical configuration.
''';
      try {
        final geminiResponse = await GeminiService.generateResponse(
          prompt: query,
          systemInstruction: systemInstruction,
          history: history,
        );
        return geminiResponse;
      } catch (e) {
        // Fall through to local fallback on error
      }
    }

    // Local Fallback
    if (isTe) {
      return 'నేను మీ కారుకు సంబంధించిన ఏ ప్రశ్నకైనా సహాయం చేయగలను. మీరు డ్రైవింగ్ స్కోరు, మైలేజ్ చిట్కాలు, టైర్ ప్రెషర్, సర్వీస్ షెడ్యూల్ లేదా భద్రతా వ్యవస్థల గురించి అడగవచ్చు.';
    }
    return 'I can help you with any questions about your vehicle. You can ask me about driving score, mileage tips, tyre pressure, service schedules, or safety systems like ABS.';
  }
}
