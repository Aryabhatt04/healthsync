import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/health_data.dart';
import '../services/health_sync_service.dart';

class HealthDataProvider with ChangeNotifier {
  final HealthSyncService _healthSyncService = HealthSyncService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  HealthData? _currentHealthData;
  List<HealthData> _weeklyData = [];
  bool _isLoading = false;
  String? _errorMessage;

  HealthData? get currentHealthData => _currentHealthData;
  List<HealthData> get weeklyData => _weeklyData;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> initializeHealthData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final hasPermission = await _healthSyncService.requestPermissions();
      if (hasPermission) {
        await _syncHealthData();
      } else {
        _errorMessage = 'Health permissions not granted';
      }
    } catch (e) {
      _errorMessage = 'Error initializing health data: $e';
      debugPrint(_errorMessage);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _syncHealthData() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    // Fetch today's data from health service
    _currentHealthData = await _healthSyncService.fetchDailyData();

    // Save to Firebase
    if (_currentHealthData != null) {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('health_data')
          .doc(DateTime.now().toIso8601String().split('T')[0])
          .set(_currentHealthData!.toJson());
    }

    // Fetch weekly data
    _weeklyData = await _healthSyncService.fetchWeeklyData();

    // Save weekly data to Firebase
    for (var data in _weeklyData) {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('health_data')
          .doc(data.timestamp.toIso8601String().split('T')[0])
          .set(data.toJson());
    }

    notifyListeners();
  }

  Future<void> updateHydrationLevel(double level) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null || _currentHealthData == null) return;

    final updatedData = HealthData(
      steps: _currentHealthData!.steps,
      heartRate: _currentHealthData!.heartRate,
      sleepMinutes: _currentHealthData!.sleepMinutes,
      hydrationLevel: level,
      timestamp: _currentHealthData!.timestamp,
    );

    _currentHealthData = updatedData;

    await _firestore
        .collection('users')
        .doc(userId)
        .collection('health_data')
        .doc(DateTime.now().toIso8601String().split('T')[0])
        .set(updatedData.toJson());

    notifyListeners();
  }

  Future<void> refreshData() async {
    await _syncHealthData();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
