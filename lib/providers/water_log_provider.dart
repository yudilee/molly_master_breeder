import 'package:flutter/foundation.dart';
import '../database/db_helper.dart';
import '../models/water_log.dart';

class WaterLogProvider with ChangeNotifier {
  final List<WaterLog> _logs = [];
  final DBHelper _dbHelper = DBHelper();

  List<WaterLog> get logs => [..._logs];

  Future<void> fetchLogs() async {
    try {
      final data = await _dbHelper.getWaterLogs();
      _logs.clear();
      for (var item in data) {
        _logs.add(WaterLog.fromMap(item));
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching water logs: $e');
    }
  }

  Future<List<WaterLog>> fetchLogsByTank(String tankId, String tankType) async {
    try {
      final data = await _dbHelper.getWaterLogsByTank(tankId, tankType);
      return data.map((item) => WaterLog.fromMap(item)).toList();
    } catch (e) {
      debugPrint('Error fetching tank logs: $e');
      return [];
    }
  }

  List<WaterLog> getTankLogs(String tankId, String tankType) {
    return _logs.where((l) => l.tankId == tankId && l.tankType == tankType).toList();
  }

  Future<void> addLog(WaterLog log) async {
    try {
      await _dbHelper.insertWaterLog(log.toMap());
      _logs.insert(0, log);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding water log: $e');
    }
  }

  Future<void> deleteLog(String id) async {
    try {
      await _dbHelper.deleteWaterLog(id);
      _logs.removeWhere((l) => l.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting water log: $e');
    }
  }

  Future<void> clearAll() async {
    try {
      await _dbHelper.clearAllWaterLogs();
      _logs.clear();
      notifyListeners();
    } catch (e) {
      debugPrint('Error clearing water logs: $e');
    }
  }

  WaterLog? get latestLog => _logs.isNotEmpty ? _logs.first : null;
}
