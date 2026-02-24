import 'package:flutter/foundation.dart';
import '../database/db_helper.dart';
import '../models/strain.dart';

class StrainProvider extends ChangeNotifier {
  final DBHelper _db = DBHelper();
  List<Strain> _strains = [];
  bool _isLoading = false;

  List<Strain> get strains => _strains;
  bool get isLoading => _isLoading;

  Future<void> loadStrains() async {
    _isLoading = true;
    notifyListeners();
    try {
      _strains = await _db.getStrains();
    } catch (e) {
      debugPrint('Error loading strains: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<String> addStrain(Strain strain) async {
    final id = await _db.insertStrain(strain);
    await loadStrains();
    return id;
  }

  Future<void> updateStrain(Strain strain) async {
    await _db.updateStrain(strain);
    await loadStrains();
  }

  Future<void> deleteStrain(String id) async {
    await _db.deleteStrain(id);
    await loadStrains();
  }

  Future<void> clearAll() async {
    try {
      await _db.clearAllStrains();
      _strains.clear();
      notifyListeners();
    } catch (e) {
      debugPrint('Error clearing all strains: $e');
    }
  }

  Strain? getStrainById(String id) {
    try {
      return _strains.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }
}
