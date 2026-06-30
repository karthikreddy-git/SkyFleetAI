import 'conversation_context_manager.dart';

enum CopilotIntent {
  vehicleStatus,
  fuel,
  battery,
  mileage,
  vehicleHealth,
  tyrePressure,
  engine,
  ac,
  gps,
  location,
  drivingScore,
  drivingBehaviour,
  tripSummary,
  navigation,
  weather,
  routePlanning,
  nearbyPlaces,
  vehicleMaintenance,
  vehicleKnowledge,
  automotiveEducation,
  generalKnowledge,
  greetings,
  emergency,
  unknown
}

class IntentClassifier {
  static CopilotIntent classify(String text) {
    final clean = text.toLowerCase().trim();
    final words = clean.split(RegExp(r'[^a-zA-Z0-9\u0C00-\u0C7F]+')).where((w) => w.isNotEmpty).toList();

    // Contextual Follow-up Classification
    final context = ConversationContextManager();
    final bool isFollowUp = clean.contains('this') ||
        clean.contains('that') ||
        clean.contains('there') ||
        clean.contains('here') ||
        clean.contains('it') ||
        clean.contains('continue') ||
        clean.contains('again') ||
        clean.contains('from where') ||
        clean.contains('to where') ||
        clean.contains('which one') ||
        clean.contains('closest') ||
        clean.contains('same') ||
        clean.contains('explain') ||
        clean.contains('why') ||
        clean.contains('how much') ||
        clean.contains('what next') ||
        clean.contains('అక్కడ') ||
        clean.contains('ఇక్కడ') ||
        clean.contains('మళ్లీ') ||
        clean.contains('ఎక్కడ నుండి') ||
        clean.contains('ఎక్కడికి') ||
        clean.contains('ఏది') ||
        clean.contains('దగ్గరగా') ||
        clean.contains('అదే') ||
        clean.contains('ఎందుకు') ||
        clean.contains('ఎంత');

    if (isFollowUp) {
      if (clean.contains('fuel') || 
          clean.contains('remain') || 
          clean.contains('reach') || 
          clean.contains('stop') || 
          clean.contains('distance') || 
          clean.contains('far') || 
          clean.contains('ఇంధనం') || 
          clean.contains('చేరుకోగలనా') || 
          clean.contains('దూరం')) {
        return CopilotIntent.routePlanning;
      }
      if (clean.contains('weather') || clean.contains('వాతావరణం')) {
        return CopilotIntent.weather;
      }
      if (clean.contains('closest') || 
          clean.contains('open') || 
          clean.contains('bunk') || 
          clean.contains('station') || 
          clean.contains('దగ్గరగా') || 
          clean.contains('తెరిచి')) {
        return CopilotIntent.nearbyPlaces;
      }
      if (clean.contains('where') || 
          clean.contains('from') || 
          clean.contains('to') || 
          clean.contains('ఎక్కడ') || 
          clean.contains('ఎక్కడికి')) {
        return CopilotIntent.routePlanning;
      }
      
      if (context.lastIntent != null) {
        return context.lastIntent!;
      }
    }

    // 1. Greetings (Exact word match for short words like "hi")
    if (words.contains('hi') ||
        words.contains('hey') ||
        clean.contains('hello') ||
        clean.contains('good morning') ||
        clean.contains('good afternoon') ||
        clean.contains('good evening') ||
        clean.contains('హలో') ||
        clean.contains('నమస్కారం')) {
      return CopilotIntent.greetings;
    }

    // 2. Emergency
    if (clean.contains('emergency') ||
        clean.contains('breakdown') ||
        clean.contains('accident') ||
        clean.contains('help') ||
        clean.contains('సహాయం') ||
        clean.contains('అపాయం')) {
      return CopilotIntent.emergency;
    }

    // 3. Vehicle Knowledge & Automotive Education
    if (words.contains('abs') ||
        words.contains('esp') ||
        clean.contains('traction control') ||
        clean.contains('airbag') ||
        clean.contains('turbo') ||
        clean.contains('engine braking') ||
        clean.contains('అంటే ఏమిటి') ||
        clean.contains('అంటే ఏంటి')) {
      return CopilotIntent.vehicleKnowledge;
    }

    // 4. Nearby Places / Search
    if (clean.contains('nearest') ||
        clean.contains('petrol bunk') ||
        clean.contains('petrol pump') ||
        clean.contains('fuel station') ||
        clean.contains('service centre') ||
        clean.contains('hospital') ||
        clean.contains('charging station') ||
        clean.contains('సమీప') ||
        clean.contains('దగ్గరలోని')) {
      return CopilotIntent.nearbyPlaces;
    }

    // 5. Route Planning / Navigation
    if (clean.contains('plan') ||
        clean.contains('route') ||
        clean.contains('reach') ||
        clean.contains('go to') ||
        clean.contains('drive to') ||
        clean.contains('directions') ||
        clean.contains('hyderabad') ||
        clean.contains('vizag') ||
        clean.contains('vijayawada') ||
        clean.contains('హైదరాబాద్') ||
        clean.contains('విజయవాడ') ||
        clean.contains('వైజాగ్') ||
        clean.contains('వెళ్లొచ్చా') ||
        clean.contains('వెళ్ళొచ్చా') ||
        clean.contains('రూట్')) {
      return CopilotIntent.routePlanning;
    }

    // 6. Weather
    if (clean.contains('weather') ||
        clean.contains('rain') ||
        clean.contains('temperature') ||
        clean.contains('forecast') ||
        clean.contains('వాతావరణం') ||
        clean.contains('ఎండ') ||
        clean.contains('వర్షం')) {
      return CopilotIntent.weather;
    }

    // 7. Mileage
    if (clean.contains('mileage') ||
        clean.contains('efficiency') ||
        clean.contains('save fuel') ||
        clean.contains('economy') ||
        clean.contains('ఇంధనం') ||
        clean.contains('మైలేజ్')) {
      return CopilotIntent.mileage;
    }

    // 8. Tyre Pressure
    if (clean.contains('tyre') ||
        clean.contains('tire') ||
        clean.contains('pressure') ||
        clean.contains('psi') ||
        clean.contains('టైర్') ||
        clean.contains('ప్రెషర్')) {
      return CopilotIntent.tyrePressure;
    }

    // 9. Battery
    if (clean.contains('battery') ||
        clean.contains('charge') ||
        clean.contains('voltage') ||
        clean.contains('బ్యాటరీ')) {
      return CopilotIntent.battery;
    }

    // 10. Fuel
    if (clean.contains('fuel') ||
        clean.contains('gas') ||
        clean.contains('petrol') ||
        clean.contains('diesel') ||
        clean.contains('ఫ్యూయల్') ||
        clean.contains('పెట్రోల్')) {
      return CopilotIntent.fuel;
    }

    // 11. GPS / Location
    if (clean.contains('location') ||
        clean.contains('where') ||
        clean.contains('gps') ||
        clean.contains('address') ||
        clean.contains('coordinates') ||
        clean.contains('ఎక్కడ') ||
        clean.contains('లొకేషన్')) {
      return CopilotIntent.location;
    }

    // 12. Engine / Ignition
    if (clean.contains('engine') ||
        clean.contains('ignition') ||
        clean.contains('rpm') ||
        clean.contains('ఇంజిన్')) {
      return CopilotIntent.engine;
    }

    // 13. AC (Exact word match for short word "ac")
    if (words.contains('ac') ||
        clean.contains('air condition') ||
        clean.contains('climate') ||
        clean.contains('cooling') ||
        clean.contains('కూలింగ్')) {
      return CopilotIntent.ac;
    }

    // 14. Driving Score / Behaviour
    if (clean.contains('score') ||
        clean.contains('behaviour') ||
        clean.contains('braking') ||
        clean.contains('acceleration') ||
        clean.contains('habit') ||
        clean.contains('స్కోరు') ||
        clean.contains('డ్రైవింగ్')) {
      return CopilotIntent.drivingScore;
    }

    // 15. Vehicle Maintenance
    if (clean.contains('maintenance') ||
        clean.contains('service') ||
        clean.contains('schedule') ||
        clean.contains('oil change') ||
        clean.contains('సర్వీస్')) {
      return CopilotIntent.vehicleMaintenance;
    }

    // 16. Vehicle Status / Health
    if (clean.contains('status') ||
        clean.contains('health') ||
        clean.contains('overview') ||
        clean.contains('check') ||
        clean.contains('పరిస్థితి')) {
      return CopilotIntent.vehicleStatus;
    }

    return CopilotIntent.unknown;
  }
}
