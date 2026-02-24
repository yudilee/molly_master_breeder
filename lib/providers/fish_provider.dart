import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/breeder_fish.dart';
import '../models/ancestry_node.dart';

class FishProvider extends ChangeNotifier {
  final DBHelper _db = DBHelper();
  List<BreederFish> _fishes = [];
  bool _isLoading = false;

  List<BreederFish> get fishes => _fishes;
  bool get isLoading => _isLoading;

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
}
