import 'package:flutter/foundation.dart';
import '../database/db_helper.dart';
import '../models/treatment_log.dart';

class TreatmentProvider with ChangeNotifier {
  final List<TreatmentLog> _treatments = [];
  final DBHelper _dbHelper = DBHelper();

  List<TreatmentLog> get treatments => [..._treatments];

  Future<void> fetchTreatments() async {
    try {
      final data = await _dbHelper.getTreatmentLogs();
      _treatments.clear();
      for (var item in data) {
        _treatments.add(TreatmentLog.fromMap(item));
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching treatments: $e');
    }
  }

  List<TreatmentLog> getTreatmentsByTank(String tankId) {
    return _treatments.where((t) => t.tankId == tankId).toList();
  }

  List<TreatmentLog> getTreatmentsByFish(String fishId) {
    return _treatments.where((t) => t.fishId == fishId).toList();
  }

  Future<void> addTreatment(TreatmentLog treatment) async {
    try {
      final id = await _dbHelper.insertTreatmentLog(treatment.toMap());
      _treatments.insert(0, treatment.copyWith(id: id));
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding treatment: $e');
    }
  }

  Future<void> updateTreatment(TreatmentLog treatment) async {
    try {
      await _dbHelper.updateTreatmentLog(treatment.toMap());
      final index = _treatments.indexWhere((t) => t.id == treatment.id);
      if (index != -1) {
        _treatments[index] = treatment;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating treatment: $e');
    }
  }

  Future<void> deleteTreatment(String id) async {
    try {
      await _dbHelper.deleteTreatmentLog(id);
      _treatments.removeWhere((t) => t.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting treatment: $e');
    }
  }
}
