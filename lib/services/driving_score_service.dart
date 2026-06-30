class DrivingScoreResult {
  final int score;
  final String rating; // Excellent, Good, Average, Needs Improvement
  final String explanation;

  DrivingScoreResult({
    required this.score,
    required this.rating,
    required this.explanation,
  });
}

class DrivingScoreService {
  static DrivingScoreResult calculateScore({
    required int overspeedEvents,
    required int harshBrakingEvents,
    required int rapidAccelerationEvents,
    required double idleMinutes,
  }) {
    int score = 100;

    score -= (overspeedEvents * 10);
    score -= (harshBrakingEvents * 5);
    score -= (rapidAccelerationEvents * 5);
    score -= (idleMinutes * 2).round();

    if (score < 30) score = 30; // Minimum score boundary

    String rating;
    String explanation;

    if (score >= 90) {
      rating = 'Excellent';
      explanation = 'Your driving habits are exemplary. Smooth acceleration and braking contribute to maximum fuel efficiency and passenger comfort. Keep it up!';
    } else if (score >= 80) {
      rating = 'Good';
      explanation = 'Great driving! A few minor events were recorded, but overall speed compliance and smooth handling are very good. Minor idling was noted.';
    } else if (score >= 70) {
      rating = 'Average';
      explanation = 'Decent driving. Some instances of sudden braking or acceleration were noted. Try to anticipate traffic flow early to drive smoother.';
    } else {
      rating = 'Needs Improvement';
      explanation = 'Frequent harsh braking, rapid acceleration, or overspeeding detected. Improving these habits will increase safety and boost fuel economy by up to 15%.';
    }

    return DrivingScoreResult(
      score: score,
      rating: rating,
      explanation: explanation,
    );
  }
}
