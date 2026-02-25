import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/breeder_fish.dart';
import '../models/ancestry_node.dart';
import '../models/mortality_log.dart';

class FishProvider extends ChangeNotifier {
  final DBHelper _db = DBHelper();
  List<BreederFish> _fishes = [];
  bool _isLoading = false;

  List<BreederFish> get fishes => _fishes;
  bool get isLoading => _isLoading;

  int get totalActiveFishes {
    return _fishes
        .where((f) => f.status == 'Active')
        .fold(0, (sum, f) => sum + f.quantity);
  }

  Future<void> loadFishes() async {
    _isLoading = true;
    notifyListeners();
    try {
      _fishes = await _db.getBreederFishes();
    } catch (e) {
      debugPrint('Error loading breeder fishes: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addFish(BreederFish fish) async {
    try {
      await _db.insertBreederFish(fish);
      await loadFishes();
    } catch (e) {
      debugPrint('Error adding breeder fish: $e');
    }
  }

  Future<void> updateFish(BreederFish fish) async {
    if (fish.id == null) return;
    try {
      await _db.updateBreederFish(fish);
      await loadFishes();
    } catch (e) {
      debugPrint('Error updating breeder fish: $e');
    }
  }

  Future<void> deleteFish(String id) async {
    try {
      await _db.deleteBreederFish(id);
      await loadFishes();
    } catch (e) {
      debugPrint('Error deleting breeder fish: $e');
    }
  }

  Future<void> clearAll() async {
    try {
      await _db.clearAllBreederFishes();
      _fishes.clear();
      notifyListeners();
    } catch (e) {
      debugPrint('Error clearing all breeder fishes: $e');
    }
  }

  Future<AncestryNode?> getFishAncestry(String fishId) async {
    try {
      return await _db.getFishAncestry(fishId);
    } catch (e) {
      debugPrint('Error fetching fish ancestry: $e');
      return null;
    }
  }

  // --- Bulk & Mortality Operations ---

  Future<List<MortalityLog>> loadMortalityLogs(String fishId) async {
    try {
      return await _db.getMortalityLogs(fishId);
    } catch (e) {
      debugPrint('Error loading mortality logs: $e');
      return [];
    }
  }

  Future<void> logMortality(String fishId, MortalityLog log) async {
    try {
      final fishIndex = _fishes.indexWhere((f) => f.id == fishId);
      if (fishIndex == -1) return;

      final currentFish = _fishes[fishIndex];
      if (currentFish.quantity < log.quantity) return; // Prevent logging more than exists

      await _db.insertMortalityLog(log);
      
      final updatedFish = currentFish.copyWith(quantity: currentFish.quantity - log.quantity);
      await _db.updateBreederFish(updatedFish);
      
      _fishes[fishIndex] = updatedFish;
      notifyListeners();
    } catch (e) {
      debugPrint('Error logging mortality: $e');
    }
  }

  Future<void> extractFishFromBulk(String bulkFishId, BreederFish newIndividual) async {
    try {
      final bulkIndex = _fishes.indexWhere((f) => f.id == bulkFishId);
      if (bulkIndex == -1) return;

      final currentBulk = _fishes[bulkIndex];
      if (currentBulk.quantity <= 0) return;

      // 1. Add the new individual
      await _db.insertBreederFish(newIndividual);

      // 2. Reduce the bulk quantity
      final updatedBulk = currentBulk.copyWith(quantity: currentBulk.quantity - 1);
      await _db.updateBreederFish(updatedBulk);

      await loadFishes();
    } catch (e) {
      debugPrint('Error extracting individual from bulk: $e');
    }
  }
}
