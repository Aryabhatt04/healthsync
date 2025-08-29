import '../models/health_data.dart';

class HealthAnalyticsService {
  List<String> analyzeHealthTrends(List<HealthData> weeklyData) {
    final recommendations = <String>[];

    if (weeklyData.isEmpty) return recommendations;

    // Analyze step trends
    final averageSteps = weeklyData
        .map((data) => data.steps)
        .reduce((a, b) => a + b) / weeklyData.length;

    if (averageSteps < 5000) {
      recommendations.add(
        'Your average daily steps (${averageSteps.toInt()}) are below the recommended level. '
        'Try taking short walks during breaks or using stairs instead of elevators.'
      );
    } else if (averageSteps < 10000) {
      recommendations.add(
        'You\'re making good progress with steps! To reach the 10,000 steps goal, '
        'consider a 15-minute evening walk.'
      );
    } else {
      recommendations.add(
        'Excellent job maintaining an active lifestyle! You\'re consistently meeting '
        'your step goals.'
      );
    }

    // Analyze sleep patterns
    final averageSleep = weeklyData
        .map((data) => data.sleepMinutes)
        .reduce((a, b) => a + b) / weeklyData.length;

    if (averageSleep < 420) { // Less than 7 hours
      recommendations.add(
        'Your average sleep duration is below recommended levels. Try setting a '
        'consistent bedtime routine and limiting screen time before bed.'
      );
    } else if (averageSleep > 540) { // More than 9 hours
      recommendations.add(
        'You\'re sleeping more than average. While rest is important, excessive '
        'sleep might indicate other health concerns. Consider consulting a healthcare provider.'
      );
    }

    // Analyze heart rate patterns
    final averageHeartRate = weeklyData
        .map((data) => data.heartRate)
        .reduce((a, b) => a + b) / weeklyData.length;
    final heartRateVariability = weeklyData
        .map((data) => (data.heartRate - averageHeartRate).abs())
        .reduce((a, b) => a + b) / weeklyData.length;

    if (heartRateVariability > 10) {
      recommendations.add(
        'Your heart rate shows significant variations. Consider tracking your '
        'activity levels and stress factors that might contribute to these changes.'
      );
    }

    // Analyze hydration consistency
    final hydrationConsistency = weeklyData
        .where((data) => data.hydrationLevel >= 2.5)
        .length / weeklyData.length;

    if (hydrationConsistency < 0.7) { // Less than 70% consistent
      recommendations.add(
        'You\'re meeting your hydration goals ${(hydrationConsistency * 100).toInt()}% '
        'of the time. Set regular water break reminders to improve consistency.'
      );
    }

    // Weekly progress trend
    final firstHalf = weeklyData.sublist(0, weeklyData.length ~/ 2);
    final secondHalf = weeklyData.sublist(weeklyData.length ~/ 2);

    final firstHalfAvgSteps = firstHalf
        .map((data) => data.steps)
        .reduce((a, b) => a + b) / firstHalf.length;
    final secondHalfAvgSteps = secondHalf
        .map((data) => data.steps)
        .reduce((a, b) => a + b) / secondHalf.length;

    if (secondHalfAvgSteps > firstHalfAvgSteps * 1.1) {
      recommendations.add(
        'Great progress! Your activity level has increased by '
        '${((secondHalfAvgSteps / firstHalfAvgSteps - 1) * 100).toInt()}% '
        'compared to last week.'
      );
    } else if (secondHalfAvgSteps < firstHalfAvgSteps * 0.9) {
      recommendations.add(
        'Your activity level has decreased recently. Try to identify any barriers '
        'that might be affecting your routine.'
      );
    }

    return recommendations;
  }

  Map<String, double> calculateHealthScores(HealthData data) {
    final scores = <String, double>{};

    // Activity Score (0-100)
    scores['activity'] = (data.steps / 10000 * 100).clamp(0, 100);

    // Sleep Score (0-100)
    final sleepHours = data.sleepMinutes / 60;
    if (sleepHours >= 7 && sleepHours <= 9) {
      scores['sleep'] = 100;
    } else if (sleepHours < 7) {
      scores['sleep'] = (sleepHours / 7 * 100).clamp(0, 100);
    } else {
      scores['sleep'] = (100 - (sleepHours - 9) * 10).clamp(0, 100);
    }

    // Hydration Score (0-100)
    scores['hydration'] = (data.hydrationLevel / 2.5 * 100).clamp(0, 100);

    // Heart Health Score (0-100)
    final heartRate = data.heartRate;
    if (heartRate >= 60 && heartRate <= 100) {
      scores['heart'] = 100;
    } else if (heartRate < 60) {
      scores['heart'] = (heartRate / 60 * 100).clamp(0, 100);
    } else {
      scores['heart'] = (100 - (heartRate - 100) * 2).clamp(0, 100);
    }

    // Overall Health Score (weighted average)
    scores['overall'] = (
      scores['activity']! * 0.3 +
      scores['sleep']! * 0.3 +
      scores['hydration']! * 0.2 +
      scores['heart']! * 0.2
    );

    return scores;
  }
}
