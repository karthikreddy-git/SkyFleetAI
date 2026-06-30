import '../language_detector.dart';

class RecommendationEngine {
  static List<String> getRecommendations({
    required double speed,
    required double fuelPercent,
    required double batteryPercent,
    required List<double> tyrePressures,
    required AppLanguage language,
  }) {
    final List<String> recs = [];
    final isTe = language == AppLanguage.telugu;

    if (fuelPercent < 25.0) {
      recs.add(isTe
          ? 'ఇంధన నిల్వ 25% కంటే తక్కువగా ఉంది. సమీపంలోని పెట్రోల్ బంక్ వద్ద రీఫ్యూయల్ చేయించుకోండి.'
          : 'Fuel level is below 25%. Consider refueling soon at the nearest station.');
    }

    if (batteryPercent < 20.0) {
      recs.add(isTe
          ? 'బ్యాటరీ చార్జ్ తక్కువగా ఉంది. అదనపు యాక్సెసరీలను నిలిపివేసి బ్యాటరీని చార్జ్ చేయండి.'
          : 'Battery level is low. Drive the vehicle or connect a charger to avoid drain.');
    }

    bool lowTyre = false;
    for (final p in tyrePressures) {
      if (p < 30.0) lowTyre = true;
    }
    if (lowTyre) {
      recs.add(isTe
          ? 'టైర్ ప్రెషర్ 30 PSI కంటే తక్కువగా ఉంది. టైర్లలో గాలిని 32 PSI కి పెంచండి.'
          : 'Tyre pressure is below 30 PSI. Inflate tyres to 32 PSI for optimal mileage.');
    }

    if (speed > 80.0) {
      recs.add(isTe
          ? 'వేగం గంటకు 80 కిమీ మించిపోయింది. సురక్షితమైన మరియు నియంత్రిత డ్రైవింగ్ కోసం వేగాన్ని తగ్గించండి.'
          : 'Speed is above 80 km/h. Reduce speed to maintain safety and fuel efficiency.');
    }

    if (recs.isEmpty) {
      recs.add(isTe
          ? 'అన్ని వాహన పారామితులు అద్భుతంగా ఉన్నాయి. మీ ప్రయాణం సురక్షితంగా సాగాలని కోరుకుంటున్నాం!'
          : 'All vehicle systems are nominal. Have a safe and smooth drive today!');
    }

    return recs;
  }
}
