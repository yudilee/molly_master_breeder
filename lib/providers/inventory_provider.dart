import 'package:flutter/foundation.dart';
import '../models/inventory_item.dart';
import '../models/task_reminder.dart';
import '../database/db_helper.dart';

class InventoryProvider with ChangeNotifier {
  List<InventoryItem> _items = [];

  List<InventoryItem> get items => _items;

  Future<void> loadItems() async {
    final db = await DBHelper().database;
    final List<Map<String, dynamic>> maps = await db.query('inventory');
    _items = maps.map((map) => InventoryItem.fromMap(map)).toList();
    notifyListeners();
  }

  Future<void> addItem(InventoryItem item) async {
    final db = await DBHelper().database;
    await db.insert('inventory', item.toMap());
    await loadItems();
  }

  Future<void> updateItem(InventoryItem item) async {
    final db = await DBHelper().database;
    await db.update(
      'inventory',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
    await loadItems();
  }

  Future<void> deleteItem(String id) async {
    final db = await DBHelper().database;
    await db.delete(
      'inventory',
      where: 'id = ?',
      whereArgs: [id],
    );
    await loadItems();
  }

  Future<TaskReminder?> checkLowStock(InventoryItem item) async {
    if (item.currentQuantity <= 0) return null;

    final ratio = item.currentQuantity / item.totalQuantity;
    bool needsOrder = false;

    // Trigger if below 10%
    if (ratio < 0.10) {
      needsOrder = true;
    } 
    // Trigger if estimated to run out in less than 7 days
    else if (item.dailyConsumptionRate > 0) {
      final daysRemaining = item.currentQuantity / item.dailyConsumptionRate;
      if (daysRemaining < 7) {
        needsOrder = true;
      }
    }

    if (needsOrder) {
       return TaskReminder(
         id: 'restock_${item.id}_${DateTime.now().millisecondsSinceEpoch}',
         title: 'Restock: ${item.itemName} (${item.currentQuantity.toStringAsFixed(1)} ${item.unit} left)',
         dueDate: DateTime.now(),
         createdAt: DateTime.now(),
       );
    }
    return null;
  }
}
