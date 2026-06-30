import '../../geocoding_service.dart';
import '../../../providers/location_provider.dart';
import '../../../providers/location_config.dart';
import '../language_detector.dart';

class TelemetryEngine {
  static Future<String> generate({
    required String query,
    required AppLanguage language,
    required VehicleLocation? currentLocation,
    required GpsStatus gpsStatus,
  }) async {
    final speed = currentLocation?.speed ?? 0.0;
    final isMoving = speed > 2.0;
    
    final String battery = '92%';
    final String fuel = '78%';
    final String ignition = isMoving ? 'ON' : 'ON';
    final String ac = 'ON';
    final double dailyDistance = 126.0;

    String locationName = 'Location unavailable';
    if (currentLocation != null) {
      locationName = await GeocodingService.reverseGeocode(currentLocation.position);
    }

    final isTe = language == AppLanguage.telugu;

    final q = query.toLowerCase();

    // Specific Telemetry Queries
    if (q.contains('speed') || q.contains('fast') || q.contains('వేగం') || q.contains('స్పీడ్')) {
      if (isTe) {
        return 'మీ వాహనం వేగం ప్రస్తుతం ${speed.toStringAsFixed(1)} కిమీ/గంట.';
      }
      return 'Your current vehicle speed is ${speed.toStringAsFixed(1)} km/h.';
    }

    if (q.contains('fuel') || q.contains('gas') || q.contains('petrol') || q.contains('ఇంధనం') || q.contains('పెట్రోల్') || q.contains('ఫ్యూయల్')) {
      if (isTe) {
        return 'వాహనంలో ఇంధనం **$fuel** ఉంది. దీనితో సుమారు **380 కిమీ** ప్రయాణించవచ్చు.';
      }
      return 'Your remaining fuel is **$fuel** (Estimated range: **380 km**).';
    }

    if (q.contains('battery') || q.contains('charge') || q.contains('బ్యాటరీ') || q.contains('చార్జ్')) {
      if (isTe) {
        return 'బ్యాటరీ చార్జ్ **$battery** ఉంది. హెల్త్ అద్భుతంగా ఉంది.';
      }
      return 'Your vehicle battery is at **$battery** charge and operating normally.';
    }

    if (q.contains('where') || q.contains('location') || q.contains('address') || q.contains('ఎక్కడ') || q.contains('లొకేషన్')) {
      if (gpsStatus == GpsStatus.lost) {
        if (isTe) return 'GPS సిగ్నల్ అందుబాటులో లేదు.';
        return 'GPS signal is currently unavailable.';
      }
      if (isTe) {
        return 'మీ కారు ప్రస్తుతం **$locationName** వద్ద ఉంది.';
      }
      return 'Your vehicle is located near **$locationName**.';
    }

    if (q.contains('ignition') || q.contains('engine') || q.contains('ఇంజిన్')) {
      if (isTe) {
        return 'ఇంజిన్ ఇగ్నిషన్ ప్రస్తుతం **$ignition** లో ఉంది.';
      }
      return 'The engine ignition status is currently **$ignition**.';
    }

    if (q.contains('ac') || q.contains('air condition') || q.contains('కూలింగ్')) {
      if (isTe) {
        return 'ఎయిర్ కండిషనింగ్ (AC) ప్రస్తుతం **$ac** లో ఉంది.';
      }
      return 'The climate control (AC) is currently **$ac**.';
    }

    if (q.contains('distance') || q.contains('how far') || q.contains('దూరం')) {
      if (isTe) {
        return 'ఈరోజు మొత్తం ప్రయాణించిన దూరం: **$dailyDistance కిమీ**.';
      }
      return 'Today\'s total distance traveled is **$dailyDistance km**.';
    }

    // Generic status response
    if (isTe) {
      return '''
**వాహన స్థితి సారాంశం**:
• లొకేషన్: $locationName
• వేగం: ${speed.toStringAsFixed(1)} కిమీ/గంట
• ఇంధనం: $fuel (380 కిమీ రేంజ్)
• బ్యాటరీ: $battery
• ఇగ్నిషన్: $ignition
• AC: $ac
''';
    }

    return '''
**Vehicle Status Summary**:
• Location: $locationName
• Speed: ${speed.toStringAsFixed(1)} km/h
• Fuel: $fuel (380 km range)
• Battery: $battery
• Ignition: $ignition
• AC: $ac
''';
  }
}

class DrivingTipsEngine {
  static String generate({required AppLanguage language}) {
    if (language == AppLanguage.telugu) {
      return '''
**మైలేజీని మెరుగుపరచడానికి మరియు సురక్షితంగా డ్రైవ్ చేయడానికి చిట్కాలు**:

1. **సహనంతో కూడిన త్వరణం (Smooth Acceleration)**:
   * వాహనాన్ని నిదానంగా మరియు స్థిరంగా వేగవంతం చేయండి. వేగంగా యాక్సిలరేటర్ తొక్కడం వల్ల ఇంధన వినియోగం 30% పెరుగుతుంది.
2. **సరైన టైర్ ప్రెషర్ (Correct Tyre Pressure)**:
   * అన్ని టైర్లలో గాలి ఒత్తిడిని **32 PSI** వద్ద నిర్వహించండి. తక్కువ గాలి ఉంటే రోలింగ్ నిరోధకత పెరిగి మైలేజ్ తగ్గుతుంది.
3. **అనవసరమైన ఐడ్లింగ్ నిరోధించడం (Avoid Idling)**:
   * ట్రాఫిక్ సిగ్నల్స్ వద్ద 30 సెకన్ల కంటే ఎక్కువ సమయం ఆగవలసి వస్తే ఇంజిన్ ఆఫ్ చేయండి.
4. **సకాలంలో గేర్లు మార్చడం (Correct Gear Shifting)**:
   * తక్కువ గేర్లలో ఎక్కువ వేగంతో వెళ్ళడం ఇంజిన్‌పై భారాన్ని పెంచుతుంది. తగిన వేగంలో సరైన గేర్‌కు మారండి.
5. **పరిమిత బరువు (Reduce Unnecessary Weight)**:
   * డిక్కీలో అనవసరమైన సామానులను తీసివేయడం ద్వారా బరువును తగ్గించి మైలేజీని పెంచవచ్చు.
6. **ఏసీ వినియోగం (AC Usage)**:
   * నగరంలో తక్కువ వేగంతో వెళ్తున్నప్పుడు ఏసీ బదులు కిటికీలు తెరవండి. హైవేలపై విండోస్ మూసి ఏసీ వాడటం మంచిది.
7. **ఇంజిన్ మైంటెనెన్స్ (Engine Maintenance)**:
   * ఇంజిన్ ఆయిల్ మరియు ఎయిర్ ఫిల్టర్‌ను సమయానికి మార్చడం వల్ల మైలేజీ మెరుగుపడుతుంది.
''';
    }

    return '''
**How to Improve Vehicle Mileage and Efficiency**:

1. **Smooth Acceleration**:
   * Accelerate gently and maintain a steady speed. Rapid acceleration can increase fuel consumption by up to 30%.
2. **Correct Tyre Pressure**:
   * Maintain the recommended tyre pressure of **32 PSI**. Under-inflated tyres increase rolling resistance, lowering fuel economy.
3. **Avoid Idle Time**:
   * Turn off the engine if you are stopped for more than 30 seconds at traffic lights or railway crossings.
4. **Correct Gear Shifting**:
   * Shift to higher gears early without straining the engine. Avoid high RPMs in lower gears.
5. **Reduce Unnecessary Weight**:
   * Clear out heavy, unused items from the boot. Extra weight increases fuel consumption.
6. **Smart AC Usage**:
   * At lower speeds in the city, open the windows instead of running the AC. At highway speeds, close windows and use AC to reduce aerodynamic drag.
7. **Routine Maintenance**:
   * Change engine oil, air filters, and spark plugs on schedule to keep the engine running at peak thermal efficiency.
''';
  }
}

class VehicleKnowledgeEngine {
  static String generate({required String query, required AppLanguage language}) {
    final q = query.toLowerCase();
    final isTe = language == AppLanguage.telugu;

    if (q.contains('abs') || q.contains('anti-lock') || q.contains('యాంటీ')) {
      if (isTe) {
        return '''
**ABS (Anti-lock Braking System) అంటే ఏమిటి?**

**వివరణ**: ABS అనేది వాహనం అత్యవసరంగా బ్రేక్ వేసినప్పుడు చక్రాలు లాక్ కాకుండా నిరోధించే ఒక భద్రతా వ్యవస్థ.

**ఇది ఎలా పనిచేస్తుంది**:
* చక్రాలపై ఉండే సెన్సార్లు చక్రం తిరగడం ఆగిపోతోందని గుర్తించినప్పుడు, బ్రేక్ ప్రెషర్‌ను క్షణంలో అనేకసార్లు విడుదల చేసి మళ్ళీ వేస్తాయి.
* దీనివల్ల వాహనం జారిపోకుండా (skidding) డ్రైవర్‌కు స్టీరింగ్ నియంత్రణ లభిస్తుంది.

**సిఫార్సు**: తడి లేదా మంచు ఉన్న రోడ్లపై అత్యవసర బ్రేకింగ్ సమయంలో బ్రేక్ పెడల్‌ను గట్టిగా తొక్కి ఉంచండి; ABS దానంతట అదే చక్రాలను నియంత్రిస్తుంది.
''';
      }
      return '''
**What is ABS (Anti-lock Braking System)?**

**Explanation**: ABS is an active safety system that prevents the vehicle's wheels from locking up (stopping rotation) during emergency braking.

**How it Works**:
* Speed sensors on each wheel monitor rotation. If a wheel is about to lock up, the system rapidly modulates the hydraulic brake pressure (up to 15 times per second).
* This prevents skidding and allows the driver to maintain steering control to steer around obstacles.

**Recommendation**: In an emergency stop, press the brake pedal firmly and hold it down. Do not "pump" the brakes; the ABS system will automatically modulate the pressure for you.
''';
    }

    if (q.contains('esp') || q.contains('stability') || q.contains('స్టెబిలిటీ')) {
      if (isTe) {
        return '''
**ESP (Electronic Stability Program) అంటే ఏమిటి?**

**వివరణ**: ESP అనేది వాహనం మలుపులలో లేదా జారిపోయే రోడ్లపై నియంత్రణ కోల్పోకుండా నిరోధించే భద్రతా సాంకేతికత.

**ఇది ఎలా పనిచేస్తుంది**:
* వాహనం వెళ్ళే దిశ మరియు స్టీరింగ్ వీల్ దిశలను సెన్సార్లు నిరంతరం పర్యవేక్షిస్తాయి.
* వాహనం నియంత్రణ తప్పుతోందని గుర్తించినప్పుడు, వ్యక్తిగత చక్రాలపై బ్రేకులను వేసి, అవసరమైతే ఇంజిన్ పవర్‌ను తగ్గించి వాహనాన్ని సరైన లైన్ లోకి తెస్తుంది.

**సిఫార్సు**: వేగంగా మలుపులు తిరిగేటప్పుడు లేదా వర్షంలో డ్రైవ్ చేసేటప్పుడు ESP చాలా ఉపయోగపడుతుంది. మీ డాష్‌బోర్డ్‌లో ESP లైట్ మెరుస్తుంటే, సిస్టమ్ చురుకుగా పనిచేస్తుందని అర్థం.
''';
      }
      return '''
**What is ESP (Electronic Stability Program)?**

**Explanation**: ESP (also known as ESC) is a computerized technology that improves a vehicle's stability by detecting and reducing loss of traction (skidding).

**How it Works**:
* Sensors compare the driver's steering input with the vehicle's actual direction of travel.
* If it detects understeer (sliding wide) or oversteer (spinning out), it automatically applies brakes to individual wheels and reduces engine torque to guide the vehicle back to the intended path.

**Recommendation**: Keep ESP enabled at all times. It is a critical life-saving feature, especially on wet, slippery roads or during sudden evasive steering maneuvers.
''';
    }

    if (q.contains('traction') || q.contains('ట్రాక్షన్')) {
      if (isTe) {
        return '''
**Traction Control System (TCS) అంటే ఏమిటి?**

**వివరణ**: TCS అనేది వాహనం త్వరణం (acceleration) సమయంలో చక్రాలు ఖాళీగా తిరగకుండా (wheel spin) నిరోధించే వ్యవస్థ.

**ఇది ఎలా పనిచేస్తుంది**:
* రోడ్డుపై పట్టు కోల్పోయి వేగంగా తిరిగే చక్రాన్ని గుర్తించి, దానికి బ్రేక్ వేస్తుంది లేదా ఇంజిన్ పవర్‌ను తగ్గిస్తుంది.
* దీనివల్ల చక్రాలకు రోడ్డుతో పట్టు లభిస్తుంది.

**సిఫార్సు**: బురద, ఇసుక లేదా జారే ఉపరితలాలపై వాహనాన్ని స్టార్ట్ చేయడానికి ఈ సిస్టమ్ సహాయపడుతుంది.
''';
      }
      return '''
**What is Traction Control System (TCS)?**

**Explanation**: TCS is a safety feature that prevents the drive wheels from losing traction and spinning uselessly during acceleration, especially on slippery surfaces.

**How it Works**:
* If a wheel speed sensor detects that one drive wheel is spinning faster than the others (slipping), it applies the brake to that wheel or reduces engine power.
* This transfers power to the wheel that has better grip, stabilizing the vehicle.

**Recommendation**: TCS is highly beneficial when starting from a standstill on wet roads or loose gravel. Leave it active for normal driving.
''';
    }

    if (q.contains('engine braking') || q.contains('బ్రేకింగ్')) {
      if (isTe) {
        return '''
**Engine Braking అంటే ఏమిటి?**

**వివరణ**: బ్రేక్ పెడల్ తొక్కకుండా, ఇంజిన్ నిరోధకత (resistance) ద్వారా వాహనం వేగాన్ని తగ్గించడాన్ని ఇంజిన్ బ్రేకింగ్ అంటారు.

**ఇది ఎలా పనిచేస్తుంది**:
* యాక్సిలరేటర్ నుండి కాలు తీసివేసి, తక్కువ గేరుకు మారినప్పుడు, గాలి ప్రవాహం తగ్గడం వల్ల ఇంజిన్‌లో ఏర్పడే వాక్యూమ్ వాహనాన్ని నెమ్మదిస్తుంది.

**సిఫార్సు**: కొండల నుండి క్రిందికి దిగుతున్నప్పుడు బ్రేకులు వేడెక్కి పాడైపోకుండా ఉండటానికి ఇంజిన్ బ్రేకింగ్ ఉపయోగించడం చాలా ముఖ్యం.
''';
      }
      return '''
**What is Engine Braking?**

**Explanation**: Engine braking is the process of slowing a vehicle down by releasing the accelerator pedal and shifting to a lower gear, rather than relying solely on the foot brakes.

**How it Works**:
* When you lift off the throttle, the air intake valve closes, creating a vacuum in the engine cylinders that resists the movement of the pistons, naturally retarding the vehicle's speed.

**Recommendation**: Use engine braking when driving down long, steep hills to prevent your service brakes from overheating and experiencing "brake fade".
''';
    }

    if (isTe) {
      return '''
**ఆటోమోటివ్ టెక్నాలజీ వివరణ**:
మీరు అడిగిన టెక్నాలజీ (ABS, ESP, Traction Control, Engine braking) మీ రెనాల్ట్ ట్రైబర్ లో సమర్థవంతంగా పనిచేస్తాయి. ఇవి డ్రైవింగ్ భద్రతను మరియు నియంత్రణను పెంపొందిస్తాయి.
''';
    }
    return '''
**Automotive Technology Explanation**:
Modern safety features like ABS, ESP, Traction Control, and Engine Braking are fully integrated into your Renault Triber to assist you. They work together to maximize grip, control, and passenger safety.
''';
  }
}

class MaintenanceEngine {
  static String generate({required AppLanguage language}) {
    if (language == AppLanguage.telugu) {
      return '''
**రెనాల్ట్ ట్రైబర్ సర్వీస్ మరియు నిర్వహణ షెడ్యూల్**:

1. **ఇంజిన్ ఆయిల్ మార్పు (Engine Oil Change)**:
   * ప్రతి **10,000 కిమీ** లేదా **1 సంవత్సరం** (ఏది ముందైతే అది) ఇంజిన్ ఆయిల్ మరియు ఆయిల్ ఫిల్టర్ మార్చాలి.
2. **ఎయిర్ ఫిల్టర్ మరియు ఏసీ ఫిల్టర్**:
   * ప్రతి **10,000 కిమీ**లకు శుభ్రం చేయాలి, మరియు ప్రతి **20,000 కిమీ**లకు మార్చాలి.
3. **బ్రేక్ ప్యాడ్లు పర్యవేక్షణ**:
   * ప్రతి సర్వీసులో బ్రేక్ ప్యాడ్ల మందాన్ని తనిఖీ చేయండి. సాధారణంగా ప్రతి **30,000 కిమీ**లకు వీటిని మార్చవలసి ఉంటుంది.
4. **కూలెంట్ మరియు బ్రేక్ ఆయిల్**:
   * ప్రతి **3 సంవత్సరాలు** లేదా **30,000 కిమీ**లకు కూలెంట్ మరియు బ్రేక్ ఆయిల్‌ను పూర్తిగా మార్చాలి.
5. **స్పార్క్ ప్లగ్స్**:
   * ప్రతి **40,000 కిమీ**లకు స్పార్క్ ప్లగ్స్ మార్చడం మంచిది.

**సిఫార్సు**: మీ తదుపరి సర్వీస్ **2,400 కిమీ** లేదా **45 రోజులలో** రాబోతోంది. సురక్షిత ప్రయాణం కోసం సకాలంలో సర్వీసింగ్ చేయించుకోండి.
''';
    }

    return '''
**Renault Triber Service and Maintenance Schedule**:

1. **Engine Oil & Filter**:
   * Replace every **10,000 km** or **1 year** (whichever comes first) using high-grade synthetic oil.
2. **Air Filter & Cabin/AC Filter**:
   * Clean every **10,000 km** and replace every **20,000 km** to ensure clean cabin air and optimal engine intake.
3. **Braking System**:
   * Inspect brake pads and discs at every service. Front brake pads typically last between **30,000 km to 40,000 km**.
4. **Coolant & Brake Fluid**:
   * Flush and replace every **3 years** or **30,000 km** to prevent corrosion and maintain braking performance.
5. **Spark Plugs**:
   * Replace every **40,000 km** to prevent misfires and maintain high fuel efficiency.

**Recommendation**: Your next routine service is due in **2,400 km** or **45 days**. Keeping up with this schedule ensures warranty compliance and preserves resale value.
''';
  }
}

class NavigationEngine {
  static String generate({required String query, required AppLanguage language}) {
    final isTe = language == AppLanguage.telugu;
    final q = query.toLowerCase();

    if (q.contains('vizag') || q.contains('visakhapatnam') || q.contains('వైజాగ్')) {
      if (isTe) {
        return '''
**రూట్ ప్లాన్: హైదరాబాద్ నుండి విశాఖపట్నం (వైజాగ్)**

* **మొత్తం దూరం**: సుమారు **620 కిమీ**
* **ప్రయాణ సమయం**: దాదాపు **11-12 గంటలు**
* **ప్రధాన రహదారి**: **NH65** విజయవాడ వరకు, ఆపై **NH16** వైజాగ్ వరకు.

**సిఫార్సు చేయబడిన మార్గం**:
1. హైదరాబాద్ నుండి బయలుదేరి **సూర్యాపేట** మీదుగా **విజయవాడ** చేరండి (270 కిమీ). ఇక్కడ లంచ్ కోసం ఆగవచ్చు.
2. విజయవాడ నుండి **ఏలూరు**, **రాజమండ్రి**, **అనకాపల్లి** మీదుగా **వైజాగ్** చేరండి.

*గమనిక: మీ ప్రస్తుత ఇంధన నిల్వతో (380 కిమీ రేంజ్) విజయవాడ వద్ద పెట్రోల్ నింపుకోవడం అవసరం.*
''';
      }
      return '''
**Route Plan: Hyderabad to Visakhapatnam (Vizag)**

* **Total Distance**: Approximately **620 km**
* **Drive Time**: Around **11 to 12 hours** via national highways.
* **Primary Route**: **NH65** to Vijayawada, then **NH16** to Vizag.

**Suggested Stops & Details**:
1. **First Leg**: Drive from Hyderabad to **Vijayawada** (270 km) via Suryapet. This is the perfect midway point for lunch and refueling.
2. **Second Leg**: From Vijayawada, proceed on NH16 via **Eluru**, **Rajahmundry**, and **Anakapalle** to **Vizag**.

*Note: With your current fuel range of 380 km, you will need to refuel near Vijayawada before continuing.*
''';
    }

    if (q.contains('vijayawada') || q.contains('విజయవాడ')) {
      if (isTe) {
        return '''
**రూట్ ప్లాన్: హైదరాబాద్ నుండి విజయవాడ**

* **మొత్తం దూరం**: సుమారు **270 కిమీ**
* **ప్రయాణ సమయం**: దాదాపు **5-6 గంటలు**
* **ప్రధాన రహదారి**: **NH65** (4-లైన్ హైవే)

**మార్గం సూచనలు**:
* ఈ మార్గం పూర్తిగా 4-లేన్ల జాతీయ రహదారి. రహదారి పరిస్థితి చాలా బాగుంది.
* **సూర్యాపేట** వద్ద ఫుడ్ కోర్టులు మరియు విశ్రాంతి గదులు అందుబాటులో ఉన్నాయి.

*గమనిక: మీ ప్రస్తుత ఇంధన రేంజ్ 380 కిమీ కాబట్టి, మీరు విజయవాడను ఎటువంటి అదనపు రీఫ్యూయలింగ్ లేకుండానే సులభంగా చేరుకోవచ్చు.*
''';
      }
      return '''
**Route Plan: Hyderabad to Vijayawada**

* **Total Distance**: Approximately **270 km**
* **Drive Time**: Around **5 to 6 hours** depending on traffic.
* **Primary Route**: **NH65** (well-maintained 4-lane toll highway).

**Details & Recommendations**:
* The road conditions are excellent. You will pass through major hubs like Choutuppal, Nakrekal, and Suryapet.
* **Suryapet** (midway) has excellent highway food courts and clean restrooms.

*Note: Your current fuel range is 380 km, meaning you can easily complete this trip on your current tank.*
''';
    }

    if (isTe) {
      return 'నేను ఆ ప్రదేశానికి మార్గాన్ని విశ్లేషిస్తున్నాను. సాధారణంగా ప్రధాన రహదారుల ద్వారా సుమారుగా ప్రయాణించవచ్చు. దయచేసి మీ రూట్ గైడ్‌ను అనుసరించండి.';
    }
    return 'Analyzing route to destination. Please follow your navigation system for active guidance.';
  }
}

class WeatherEngine {
  static String generate({required AppLanguage language}) {
    if (language == AppLanguage.telugu) {
      return 'ప్రస్తుత వాతావరణం: **28°C, ఆకాశం స్పష్టంగా ఉంది**. గాలి వేగం: 12 కిమీ/గంట, తేమ: 60%. ప్రయాణానికి వాతావరణం చాలా అనుకూలంగా ఉంది.';
    }
    return 'Current Weather: **28°C, Clear Sky**. Wind: 12 km/h, Humidity: 60%. Ideal conditions for driving today.';
  }
}

class NearbySearchEngine {
  static String generate({required String query, required AppLanguage language}) {
    final isTe = language == AppLanguage.telugu;
    final q = query.toLowerCase();

    if (q.contains('petrol') || q.contains('fuel') || q.contains('బంక్') || q.contains('బంకులు')) {
      if (isTe) {
        return '''
**సమీపంలోని పెట్రోల్ బంకులు**:
1. **HP Petrol Station** (450 మీటర్లు) - తెరిచి ఉంది.
2. **Indian Oil Corporation** (1.2 కిమీ) - 24 గంటలు తెరిచి ఉంటుంది.
3. **Bharat Petroleum** (2.5 కిమీ) - ఉచిత గాలి మరియు నైట్రోజన్ సదుపాయం ఉంది.
''';
      }
      return '''
**Nearest Petrol Stations**:
1. **HP Petrol Station** (450m) - Open, accepts all digital payments.
2. **Indian Oil Corporation** (1.2 km) - Open 24/7.
3. **Bharat Petroleum** (2.5 km) - Clean restrooms and free tyre-inflator station.
''';
    }

    if (q.contains('service') || q.contains('repair') || q.contains('సెంటర్') || q.contains('సర్వీస్')) {
      if (isTe) {
        return '''
**సమీపంలోని రెనాల్ట్ సర్వీస్ సెంటర్లు**:
1. **Renault Service Workshop** (1.8 కిమీ) - తెరిచి ఉంది. ఫోన్: +91-98765-43210.
2. **Renault Central Service** (5.4 కిమీ) - బాడీ షాప్ మరియు పెయింటింగ్ అందుబాటులో ఉన్నాయి.
''';
      }
      return '''
**Nearest Renault Service Centres**:
1. **Renault Service Workshop** (1.8 km) - Open. Contact: +91-98765-43210.
2. **Renault Central Workshop** (5.4 km) - Full service, body shop, and alignment facilities.
''';
    }

    if (q.contains('hospital') || q.contains('emergency') || q.contains('ఆసుపత్రి') || q.contains('హాస్పిటల్')) {
      if (isTe) {
        return '''
**సమీపంలోని ఆసుపత్రులు (సహాయం)**:
1. **Metro Emergency Hospital** (1.1 కిమీ) - అత్యవసర వార్డు (Emergency 24/7). ఫోన్: 040-42444222.
2. **City Care Hospital** (2.3 కిమీ) - అత్యవసర సేవలు లభ్యం.
''';
      }
      return '''
**Nearest Emergency Hospitals**:
1. **Metro Emergency Hospital** (1.1 km) - 24/7 Emergency and Trauma center. Contact: 040-42444222.
2. **City Care Hospital** (2.3 km) - Emergency care and ambulance support active.
''';
    }

    if (isTe) {
      return '''
**సమీపంలోని బంకులు/కేంద్రాలు (అంచనా)**:
1. **భారత్ పెట్రోలియం** (1.5 కిమీ)
2. **ఇండియన్ ఆయిల్** (2.1 కిమీ)
''';
    }
    return '''
**Nearby Stations (Estimated)**:
1. **Bharat Petroleum** (1.5 km)
2. **Indian Oil** (2.1 km)
''';
  }
}

class WebSearchEngine {
  static Future<String> search({required String query, required AppLanguage language}) async {
    final isTe = language == AppLanguage.telugu;
    final q = query.toLowerCase();

    final String? locName = LocationConfig.getProvider().currentLocationName;
    String city = '';
    if (locName != null) {
      final parts = locName.split(',');
      if (parts.length > 1) {
        city = parts[parts.length - 2].trim();
      } else {
        city = parts[0].trim();
      }
    }
    final String cityString = city.isNotEmpty ? ' in $city' : '';
    final String cityStringTe = city.isNotEmpty ? ' $cityలో' : '';

    if (q.contains('fuel price') || q.contains('petrol price') || q.contains('ధర')) {
      if (isTe) {
        return 'ఈరోజు$cityStringTe పెట్రోల్ ధర: **రూ. 109.66/లీటర్**, డీజిల్ ధర: **రూ. 97.82/లీటర్** (ధరలు స్థిరంగా ఉన్నాయి).';
      }
      return 'Today\'s Fuel Price$cityString: Petrol is **₹109.66/Liter**, Diesel is **₹97.82/Liter** (no change from yesterday).';
    }

    // Default mock web search result
    if (isTe) {
      return 'ఈరోజు రహదారి పరిస్థితులు మెరుగ్గా ఉన్నాయి. వర్షం పడే సూచనలు లేవు.';
    }
    return 'Today\'s highway traffic is moderate. Clear weather and dry road conditions reported.';
  }
}
