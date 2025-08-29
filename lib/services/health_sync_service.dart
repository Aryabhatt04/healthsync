import 'package:health/health.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/health_data.dart';

class HealthSyncService {
  final HealthFactory health = HealthFactory();

  Future<bool> requestPermissions() async {
    // Request activity recognition permission for step counting
    final activityStatus = await Permission.activityRecognition.request();
    if (activityStatus.isDenied) return false;

    // Request health connect permissions
    final types = [
      HealthDataType.STEPS,
      HealthDataType.HEART_RATE,
      HealthDataType.SLEEP_ASLEEP,
      HealthDataType.WATER,
    ];

    return await health.requestAuthorization(types);
  }

  Future<HealthData> fetchDailyData() async {
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day);

    try {
      // Fetch steps
      final steps = await health.getTotalStepsInInterval(midnight, now) ?? 0;

      // Fetch heart rate
      List<HealthDataPoint> heartRateData = [];
      try {
        heartRateData = await health.getHealthDataFromTypes(
          midnight,
          now,
          [HealthDataType.HEART_RATE],
        );
      } catch (e) {
        print('Error fetching heart rate data: $e');
      }

      double avgHeartRate = 0;
      if (heartRateData.isNotEmpty) {
        final total = heartRateData
            .map((e) => e.value.numericValue)
            .reduce((a, b) => a + b);
        avgHeartRate = total / heartRateData.length;
      }

      // Fetch sleep data
      List<HealthDataPoint> sleepData = [];
      try {
        sleepData = await health.getHealthDataFromTypes(
          midnight,
          now,
          [HealthDataType.SLEEP_ASLEEP],
        );
      } catch (e) {
        print('Error fetching sleep data: $e');
      }

      int totalSleepMinutes = 0;
      if (sleepData.isNotEmpty) {
        totalSleepMinutes = sleepData
            .map((e) => e.value.numericValue.toInt())
            .reduce((a, b) => a + b);
      }

      // Fetch water intake
      List<HealthDataPoint> waterData = [];
      try {
        waterData = await health.getHealthDataFromTypes(
          midnight,
          now,
          [HealthDataType.WATER],
        );
      } catch (e) {
        print('Error fetching water data: $e');
      }

      double totalWater = 0;
      if (waterData.isNotEmpty) {
        totalWater = waterData
            .map((e) => e.value.numericValue)
            .reduce((a, b) => a + b) / 1000; // Convert to liters
      }

      return HealthData(
        steps: steps.toInt(),
        heartRate: avgHeartRate,
        sleepMinutes: totalSleepMinutes,
        hydrationLevel: totalWater,
        timestamp: now,
      );
    } catch (e) {
      print('Error in fetchDailyData: $e');
      rethrow;
    }
  }

  Future<List<HealthData>> fetchWeeklyData() async {
    final now = DateTime.now();
    final List<HealthData> weeklyData = [];

    for (var i = 0; i < 7; i++) {
      final day = now.subtract(Duration(days: i));
      final startOfDay = DateTime(day.year, day.month, day.day);
      final endOfDay = DateTime(day.year, day.month, day.day, 23, 59, 59);

      try {
        final steps = await health.getTotalStepsInInterval(startOfDay, endOfDay) ?? 0;

        // Fetch heart rate
        List<HealthDataPoint> heartRateData = [];
        try {
          heartRateData = await health.getHealthDataFromTypes(
            startOfDay,
            endOfDay,
            [HealthDataType.HEART_RATE],
          );
        } catch (e) {
          print('Error fetching heart rate data: $e');
        }

        double avgHeartRate = 0;
        if (heartRateData.isNotEmpty) {
          final total = heartRateData
              .map((e) => e.value.numericValue)
              .reduce((a, b) => a + b);
          avgHeartRate = total / heartRateData.length;
        }

        // Fetch sleep data
        List<HealthDataPoint> sleepData = [];
        try {
          sleepData = await health.getHealthDataFromTypes(
            startOfDay,
            endOfDay,
            [HealthDataType.SLEEP_ASLEEP],
          );
        } catch (e) {
          print('Error fetching sleep data: $e');
        }

        int totalSleepMinutes = 0;
        if (sleepData.isNotEmpty) {
          totalSleepMinutes = sleepData
              .map((e) => e.value.numericValue.toInt())
              .reduce((a, b) => a + b);
        }

        // Fetch water intake
        List<HealthDataPoint> waterData = [];
        try {
          waterData = await health.getHealthDataFromTypes(
            startOfDay,
            endOfDay,
            [HealthDataType.WATER],
          );
        } catch (e) {
          print('Error fetching water data: $e');
        }

        double totalWater = 0;
        if (waterData.isNotEmpty) {
          totalWater = waterData
              .map((e) => e.value.numericValue)
              .reduce((a, b) => a + b) / 1000;
        }

        weeklyData.add(HealthData(
          steps: steps.toInt(),
          heartRate: avgHeartRate,
          sleepMinutes: totalSleepMinutes,
          hydrationLevel: totalWater,
          timestamp: startOfDay,
        ));
      } catch (e) {
        print('Error fetching data for ${startOfDay.toString()}: $e');
        // If there's an error fetching data for a particular day,
        // add a placeholder with zeros
        weeklyData.add(HealthData(
          steps: 0,
          heartRate: 0,
          sleepMinutes: 0,
          hydrationLevel: 0,
          timestamp: startOfDay,
        ));
      }
    }

    return weeklyData;
  }
}
