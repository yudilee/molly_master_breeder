import 'package:flutter/foundation.dart';
import '../database/db_helper.dart';
import '../models/fry_batch.dart';
import '../models/weekly_update.dart';

class FryProvider extends ChangeNotifier {
  final DBHelper _db = DBHelper();
  List<FryBatch> _batches = [];
  List<WeeklyUpdate> _updates = [];
  bool _isLoading = false;

  List<FryBatch> get batches => _batches;
  List<WeeklyUpdate> get updates => _updates;
  bool get isLoading => _isLoading;

  int get totalActiveFry {
    return _batches.fold(0, (sum, batch) => sum + batch.count);
  }

  Future<void> loadBatches() async {
    _isLoading = true;
    notifyListeners();
    try {
      _batches = await _db.getFryBatches();
    } catch (e) {
      debugPrint('Error loading fry batches: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<String> addBatch(FryBatch batch) async {
    final id = await _db.insertFryBatch(batch);
    await loadBatches();
    return id;
  }

  Future<void> updateBatch(FryBatch batch) async {
    await _db.updateFryBatch(batch);
    await loadBatches();
  }

  Future<void> deleteBatch(String id) async {
    await _db.deleteFryBatch(id);
    await loadBatches();
  }

  Future<void> clearAll() async {
    try {
      await _db.clearAllFryBatches();
      _batches.clear();
      _updates.clear();
      notifyListeners();
    } catch (e) {
      debugPrint('Error clearing all fry batches: $e');
    }
  }

  // ── Weekly Updates ────────────────────────────────────────────────────

  Future<void> loadWeeklyUpdates(String fryBatchId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _updates = await _db.getWeeklyUpdates(fryBatchId);
    } catch (e) {
      debugPrint('Error loading weekly updates: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<String> addWeeklyUpdate(WeeklyUpdate update) async {
    final id = await _db.insertWeeklyUpdate(update);
    if (update.fryBatchId != null) {
      await loadWeeklyUpdates(update.fryBatchId!);
    }
    return id;
  }

  Future<void> updateWeeklyUpdate(WeeklyUpdate update) async {
    await _db.updateWeeklyUpdate(update);
    if (update.fryBatchId != null) {
      await loadWeeklyUpdates(update.fryBatchId!);
    }
  }

  Future<void> deleteWeeklyUpdate(String id, String fryBatchId) async {
    await _db.deleteWeeklyUpdate(id);
    await loadWeeklyUpdates(fryBatchId);
  }
}
