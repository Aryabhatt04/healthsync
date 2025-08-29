import 'package:health/health.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/health_data.dart';

class HealthService {
  final HealthFactory health = HealthFactory();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<bool> requestPermissions() async {
    return await health.requestAuthorization();
  }

  Future<HealthData> fetchTodayData() async {
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day);

    try {
      // Fetch steps
      final steps = await health.getTotalStepsInInterval(midnight, now) ?? 0;

      // Fetch heart rate
      final heartRateData = await health.getHealthDataFromType(
        midnight,
        now,
        HealthDataType.HEART_RATE
      );
      double avgHeartRate = heartRateData.isEmpty
          ? 0
          : heartRateData.map((e) => e.value).reduce((a, b) => a + b) / heartRateData.length;

      // Fetch sleep data
      final sleepData = await health.getHealthDataFromType(
        midnight,
        now,
        HealthDataType.SLEEP_ASLEEP
      );
      int totalSleepMinutes = sleepData.isEmpty
          ? 0
          : sleepData.map((e) => e.value.toInt()).reduce((a, b) => a + b);

      // Create HealthData object
      return HealthData(
        steps: steps.toInt(),
        heartRate: avgHeartRate,
        sleepMinutes: totalSleepMinutes,
        hydrationLevel: 0, // This will need manual input as it's not typically available from health APIs
        timestamp: now,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> saveHealthData(String userId, HealthData data) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('health_data')
        .add(data.toJson());
  }

  Stream<List<HealthData>> getHealthDataStream(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('health_data')
        .orderBy('timestamp', descending: true)
        .limit(7)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => HealthData.fromJson(doc.data()))
            .toList());
  }
}
