import 'package:flutter/foundation.dart';
import '../database/db_helper.dart';
import '../models/breeding_pair.dart';

class BreedingProvider extends ChangeNotifier {
  final DBHelper _db = DBHelper();
  List<BreedingPair> _pairs = [];
  bool _isLoading = false;

  List<BreedingPair> get pairs => _pairs;
  bool get isLoading => _isLoading;

  Future<void> loadPairs() async {
    _isLoading = true;
    notifyListeners();
    try {
      final rawPairs = await _db.getBreedingPairs();
      final allFishes = await _db.getBreederFishes();
      
      _pairs = rawPairs.map((pair) {
        final male = allFishes.where((f) => f.id == pair.maleFishId).firstOrNull;
        final females = allFishes.where((f) => pair.femaleFishIds.contains(f.id)).toList();
        
        return pair.copyWith(
          maleFish: male,
          femaleFishes: females,
        );
      }).toList();
    } catch (e) {
      debugPrint('Error loading breeding pairs: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<String> addPair(BreedingPair pair) async {
    final id = await _db.insertBreedingPair(pair);
    await loadPairs();
    return id;
  }

  Future<void> updatePair(BreedingPair pair) async {
    await _db.updateBreedingPair(pair);
    await loadPairs();
  }

  Future<void> deletePair(String id) async {
    await _db.deleteBreedingPair(id);
    await loadPairs();
  }

  Future<void> clearAll() async {
    try {
      await _db.clearAllBreedingPairs();
      _pairs.clear();
      notifyListeners();
    } catch (e) {
      debugPrint('Error clearing all breeding pairs: $e');
    }
  }
}
