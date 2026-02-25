import 'package:flutter/foundation.dart';
import '../database/db_helper.dart';
import '../models/tank.dart';

class TankProvider with ChangeNotifier {
  final List<Tank> _tanks = [];
  final DBHelper _dbHelper = DBHelper();

  List<Tank> get tanks => [..._tanks];

  Future<void> fetchTanks() async {
    try {
      final data = await _dbHelper.getTanks();
      _tanks.clear();
      for (var item in data) {
        _tanks.add(Tank.fromMap(item));
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching tanks: $e');
    }
  }

  Future<void> addTank(Tank tank) async {
    try {
      final id = await _dbHelper.insertTank(tank.toMap());
      _tanks.add(tank.copyWith(id: id));
      _tanks.sort((a, b) => a.name.compareTo(b.name));
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding tank: $e');
    }
  }

  Future<void> updateTank(Tank tank) async {
    try {
      await _dbHelper.updateTank(tank.toMap());
      final index = _tanks.indexWhere((t) => t.id == tank.id);
      if (index != -1) {
        _tanks[index] = tank;
        _tanks.sort((a, b) => a.name.compareTo(b.name));
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating tank: $e');
    }
  }

  Future<void> deleteTank(String id) async {
    try {
      await _dbHelper.deleteTank(id);
      _tanks.removeWhere((t) => t.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting tank: $e');
    }
  }

  Tank? getTankById(String id) {
    try {
      return _tanks.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }
}
