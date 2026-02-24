import 'package:flutter/foundation.dart';
import '../database/db_helper.dart';
import '../models/sale_record.dart';

class SalesProvider with ChangeNotifier {
  final List<SaleRecord> _sales = [];
  final DBHelper _dbHelper = DBHelper();

  List<SaleRecord> get sales => [..._sales];

  Future<void> fetchSales() async {
    try {
      final data = await _dbHelper.getSaleRecords();
      _sales.clear();
      for (var item in data) {
        _sales.add(SaleRecord.fromMap(item));
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching sales: $e');
    }
  }

  Future<void> addSale(SaleRecord sale) async {
    try {
      await _dbHelper.insertSaleRecord(sale.toMap());
      _sales.insert(0, sale);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding sale: $e');
    }
  }

  Future<void> deleteSale(String id) async {
    try {
      await _dbHelper.deleteSaleRecord(id);
      _sales.removeWhere((s) => s.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting sale: $e');
    }
  }

  Future<void> clearAll() async {
    try {
      await _dbHelper.clearAllSales();
      _sales.clear();
      notifyListeners();
    } catch (e) {
      debugPrint('Error clearing all sales: $e');
    }
  }

  double get totalRevenue {
    return _sales.fold(0.0, (sum, item) => sum + (item.price * item.quantity));
  }
}
