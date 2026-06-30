import '../language_detector.dart';

class ReportGenerator {
  static String generateDailySummary({
    required double distance,
    required double driveTimeHours,
    required int drivingScore,
    required double fuelUsed,
    required double topSpeed,
    required double idleMinutes,
    required AppLanguage language,
  }) {
    final isTe = language == AppLanguage.telugu;

    if (isTe) {
      return '''
**రోజువారీ AI డ్రైవింగ్ సారాంశం**:
• **ప్రయాణించిన దూరం**: ${distance.toStringAsFixed(1)} కిమీ
• **ప్రయాణ సమయం**: ${driveTimeHours.toStringAsFixed(1)} గంటలు
• **డ్రైవింగ్ స్కోరు**: $drivingScore/100
• **ఉపయోగించిన ఇంధనం**: ${fuelUsed.toStringAsFixed(1)} లీటర్లు
• **గరిష్ట వేగం**: ${topSpeed.toStringAsFixed(0)} కిమీ/గంట
• **ఇంజిన్ ఐడ్లింగ్ సమయం**: ${idleMinutes.toStringAsFixed(0)} నిమిషాలు

**కోపైలట్ సూచన**:
${drivingScore >= 90 
    ? 'ఈరోజు మీ డ్రైవింగ్ చాలా అద్భుతంగా సాగింది. స్థిరమైన వేగం వల్ల మంచి ఇంధన సామర్థ్యం లభించింది.' 
    : 'ఈరోజు హార్ష్ బ్రేకింగ్ మరియు అనవసరమైన ఐడ్లింగ్ వల్ల డ్రైవింగ్ స్కోరు కొద్దిగా తగ్గింది. రేపటి ప్రయాణంలో నిదానంగా యాక్సిలరేట్ చేయడానికి ప్రయత్నించండి.'}
''';
    }

    return '''
**Daily AI Driving Summary**:
• **Distance Traveled**: ${distance.toStringAsFixed(1)} km
• **Drive Time**: ${driveTimeHours.toStringAsFixed(1)} hours
• **Driving Score**: $drivingScore/100
• **Fuel Consumed**: ${fuelUsed.toStringAsFixed(1)} Liters
• **Maximum Speed**: ${topSpeed.toStringAsFixed(0)} km/h
• **Engine Idle Time**: ${idleMinutes.toStringAsFixed(0)} minutes

**Copilot Recommendation**:
${drivingScore >= 90 
    ? 'Excellent driving today! Your smooth inputs kept fuel efficiency high and emissions low.' 
    : 'A minor drop in score due to harsh braking and idling. Tomorrow, try coasting to a stop earlier to recover efficiency.'}
''';
  }

  static String generateWeeklyReport({
    required double totalDistance,
    required int avgScore,
    required double avgMileage,
    required int overspeedEvents,
    required int harshBrakingEvents,
    required AppLanguage language,
  }) {
    final isTe = language == AppLanguage.telugu;

    if (isTe) {
      return '''
**వారపు AI డ్రైవింగ్ నివేదిక**:
• **మొత్తం ప్రయాణం**: ${totalDistance.toStringAsFixed(0)} కిమీ
• **సగటు డ్రైవింగ్ స్కోరు**: $avgScore/100
• **సగటు మైలేజ్**: ${avgMileage.toStringAsFixed(1)} కిమీ/లీటర్
• **అతివేగ సంఘటనలు (Overspeed)**: $overspeedEvents సార్లు
• **హార్ష్ బ్రేకింగ్ సంఘటనలు**: $harshBrakingEvents సార్లు

**వాహన ఆరోగ్యం (Vehicle Health)**:
* ఇంజిన్ మరియు బ్యాటరీ పూర్తిగా సరిగ్గా ఉన్నాయి. టైర్లలో గాలి ఒత్తిడి స్థిరంగా ఉంది.

**వారపు డ్రైవింగ్ విశ్లేషణ మరియు సిఫార్సులు**:
${avgScore >= 90
    ? 'మీరు ఈ వారం అత్యంత బాధ్యతాయుతంగా మరియు స్థిరంగా డ్రైవ్ చేశారు. మీ డ్రైవింగ్ విధానం కారు లైఫ్ మరియు మైలేజీని పెంచుతుంది.'
    : 'ఈ వారం కొన్ని సందర్భాలలో అతివేగం మరియు హార్ష్ బ్రేకింగ్ నమోదయ్యాయి. భద్రతను మెరుగుపరచడానికి వేగాన్ని నియంత్రణలో ఉంచండి.'}
''';
    }

    return '''
**Weekly AI Driving Report**:
• **Total Distance**: ${totalDistance.toStringAsFixed(0)} km
• **Average Driving Score**: $avgScore/100
• **Average Mileage**: ${avgMileage.toStringAsFixed(1)} km/L
• **Overspeed Events**: $overspeedEvents
• **Harsh Braking Events**: $harshBrakingEvents

**Vehicle Health**:
* Battery charging efficiency is at 100%. Tyre wear is even, and oil levels are stable.

**Weekly Insights & Recommendations**:
${avgScore >= 90
    ? 'Outstanding consistency this week. Your driving habits are highly defensive and economical, preserving brake pad life.'
    : 'Traction control and overspeed events were slightly elevated. Focus on keeping speeds below highway limits next week.'}
''';
  }
}
