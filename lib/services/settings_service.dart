import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nan_resan/models/settings_model.dart';

class SettingsService extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  SettingsModel _settings = SettingsModel();
  List<ScheduleModel> _schedules = [];
  bool _isLoading = true;

  SettingsModel get settings => _settings;
  List<ScheduleModel> get schedules => _schedules;
  bool get isLoading => _isLoading;
  bool get isOrderingEnabled => _settings.orderingEnabled;
  int get availablePackages => _settings.availablePackages;
  int get packagePrice => _settings.packagePrice;

  SettingsService() {
    _listenToSettings();
    _listenToSchedules();
  }

  void _listenToSettings() {
    _firestore.collection('settings').doc('current').snapshots().listen((doc) {
      if (doc.exists) {
        _settings = SettingsModel.fromMap(doc.data()!);
      } else {
        // Initialize default settings
        _settings = SettingsModel();
        _firestore.collection('settings').doc('current').set(_settings.toMap());
      }
      _isLoading = false;
      notifyListeners();
    });
  }

  void _listenToSchedules() {
    _firestore.collection('schedule').snapshots().listen((snapshot) {
      _schedules = snapshot.docs
          .map((doc) => ScheduleModel.fromMap(doc.data()))
          .toList();
      notifyListeners();
    });
  }

  Future<void> updateSettings(SettingsModel newSettings) async {
    await _firestore.collection('settings').doc('current').set(newSettings.toMap());
  }

  Future<void> setAvailablePackages(int quantity) async {
    await _firestore.collection('settings').doc('current').update({
      'availablePackages': quantity,
    });
  }

  Future<void> setOrderingEnabled(bool enabled) async {
    await _firestore.collection('settings').doc('current').update({
      'orderingEnabled': enabled,
    });
  }

  Future<void> reduceInventory(int packages) async {
    final docRef = _firestore.collection('settings').doc('current');
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);
      final current = snapshot.data()?['availablePackages'] ?? 0;
      if (current < packages) {
        throw Exception('موجودی کافی نیست');
      }
      transaction.update(docRef, {'availablePackages': current - packages});
    });
  }

  Future<void> restoreInventory(int packages) async {
    final docRef = _firestore.collection('settings').doc('current');
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);
      final current = snapshot.data()?['availablePackages'] ?? 0;
      transaction.update(docRef, {'availablePackages': current + packages});
    });
  }

  Future<void> setSchedule(List<ScheduleModel> schedules) async {
    final batch = _firestore.batch();
    // Clear existing
    final existing = await _firestore.collection('schedule').get();
    for (var doc in existing.docs) {
      batch.delete(doc.reference);
    }
    // Add new
    for (var schedule in schedules) {
      final ref = _firestore.collection('schedule').doc();
      batch.set(ref, schedule.toMap());
    }
    await batch.commit();
  }

  /// Check if ordering is currently allowed based on time and settings
  bool isOrderingAllowedNow() {
    if (!_settings.orderingEnabled) return false;
    if (_settings.availablePackages <= 0) return false;

    final now = DateTime.now();
    final currentTime = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final weekDays = ['شنبه', 'یکشنبه', 'دوشنبه', 'سه‌شنبه', 'چهارشنبه', 'پنجشنبه', 'جمعه'];
    // Simple weekday mapping (adjust for Persian calendar if needed)
    final dayIndex = now.weekday % 7; // rough
    final todayName = weekDays[dayIndex];

    for (var schedule in _schedules) {
      if (schedule.day == todayName || schedule.day == 'همه روزها') {
        if (_isTimeInRange(currentTime, schedule.startTime, schedule.endTime)) {
          return true;
        }
      }
    }
    // If no schedule defined, allow if enabled
    if (_schedules.isEmpty) return true;
    return false;
  }

  bool _isTimeInRange(String current, String start, String end) {
    return current.compareTo(start) >= 0 && current.compareTo(end) <= 0;
  }
}
