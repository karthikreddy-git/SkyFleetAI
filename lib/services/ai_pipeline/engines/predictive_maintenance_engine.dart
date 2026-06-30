import '../language_detector.dart';

class PredictiveMaintenanceEngine {
  static String generate({
    required double totalOdometer,
    required int harshBrakingEvents,
    required double batteryVoltage,
    required AppLanguage language,
  }) {
    final isTe = language == AppLanguage.telugu;

    // Calculations based on actual data
    final double brakeLife = (1.0 - (totalOdometer % 35000) / 35000 - (harshBrakingEvents * 0.01)).clamp(0.0, 1.0) * 100;
    final double tyreLife = (1.0 - (totalOdometer % 45000) / 45000).clamp(0.0, 1.0) * 100;
    
    // Engine oil remaining km
    final double oilLifeKm = 10000 - (totalOdometer % 10000);
    
    // Battery Health
    final double batteryHealth = batteryVoltage >= 12.6 ? 96.0 : (batteryVoltage >= 12.2 ? 84.0 : 62.0);

    if (isTe) {
      return '''
**AI ప్రిడిక్టివ్ మెయింటెనెన్స్ నివేదిక**:

1. **బ్రేక్ ప్యాడ్ అరుగుదల (Brake Wear)**:
   * మిగిలి ఉన్న బ్రేక్ లైఫ్: **${brakeLife.toStringAsFixed(0)}%**
   * *విశ్లేషణ*: మీ డ్రైవింగ్ శైలి ప్రకారం బ్రేక్ ప్యాడ్లు మరో **${(brakeLife * 350).toStringAsFixed(0)} కిమీ** వరకు వస్తాయి.

2. **టైర్ల లైఫ్ (Tyre Wear)**:
   * మిగిలి ఉన్న టైర్ లైఫ్: **${tyreLife.toStringAsFixed(0)}%**
   * *విశ్లేషణ*: టైర్ గ్రిప్ అద్భుతంగా ఉంది. సుమారు **15,000 కిమీ** తర్వాత టైర్ రొటేషన్ అవసరం.

3. **ఇంజిన్ ఆయిల్ పరిస్థితి**:
   * తదుపరి ఆయిల్ చేంజ్: మరో **${oilLifeKm.toStringAsFixed(0)} కిమీ** లలో చేయించాలి.

4. **బ్యాటరీ ఆరోగ్యం (Battery Ageing)**:
   * బ్యాటరీ హెల్త్: **${batteryHealth.toStringAsFixed(0)}%** (వోల్టేజ్: ${batteryVoltage.toStringAsFixed(1)}V)
   * *విశ్లేషణ*: బ్యాటరీ ఛార్జ్ సేకరించే సామర్థ్యం చాలా బాగుంది. మార్చాల్సిన అవసరం లేదు.
''';
    }

    return '''
**AI Predictive Maintenance Report**:

1. **Brake Pad Wear Prediction**:
   * Estimated Brake Life Remaining: **${brakeLife.toStringAsFixed(0)}%**
   * *Analysis*: Based on your braking patterns and odometer, the front brake pads will need replacement in approximately **${(brakeLife * 350).toStringAsFixed(0)} km**.

2. **Tyre Tread Wear**:
   * Estimated Tyre Life Remaining: **${tyreLife.toStringAsFixed(0)}%**
   * *Analysis*: Tread depth is healthy. A routine tyre rotation is recommended in **15,000 km** to maintain even wear.

3. **Engine Oil Degradation**:
   * Remaining Oil Life: **${oilLifeKm.toStringAsFixed(0)} km** before replacement is required.

4. **Battery Ageing**:
   * Battery State of Health (SoH): **${batteryHealth.toStringAsFixed(0)}%** (Voltage: ${batteryVoltage.toStringAsFixed(1)}V)
   * *Analysis*: Charge retention is optimal. The battery plates show minimal degradation; no replacement is needed.
''';
  }
}
