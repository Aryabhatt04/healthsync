class HealthData {
  final int steps;
  final double heartRate;
  final int sleepMinutes;
  final double hydrationLevel;
  final DateTime timestamp;

  HealthData({
    required this.steps,
    required this.heartRate,
    required this.sleepMinutes,
    required this.hydrationLevel,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'steps': steps,
      'heartRate': heartRate,
      'sleepMinutes': sleepMinutes,
      'hydrationLevel': hydrationLevel,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory HealthData.fromJson(Map<String, dynamic> json) {
    return HealthData(
      steps: json['steps'] as int,
      heartRate: (json['heartRate'] as num).toDouble(),
      sleepMinutes: json['sleepMinutes'] as int,
      hydrationLevel: (json['hydrationLevel'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  // Add copy with method for easier state updates
  HealthData copyWith({
    int? steps,
    double? heartRate,
    int? sleepMinutes,
    double? hydrationLevel,
    DateTime? timestamp,
  }) {
    return HealthData(
      steps: steps ?? this.steps,
      heartRate: heartRate ?? this.heartRate,
      sleepMinutes: sleepMinutes ?? this.sleepMinutes,
      hydrationLevel: hydrationLevel ?? this.hydrationLevel,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
