import 'package:flutter/material.dart';
import '../database/db_helper.dart';

class ConfigProvider with ChangeNotifier {
  final DBHelper _dbHelper = DBHelper();

  String _tempUnit = 'Celsius'; // 'Celsius' or 'Fahrenheit'
  String _currencySymbol = '\$';
  String _farmName = 'Molly Master Breeder';
  String? _farmLogoPath;

  String get tempUnit => _tempUnit;
  String get currencySymbol => _currencySymbol;
  String get farmName => _farmName;
  String? get farmLogoPath => _farmLogoPath;

  ConfigProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final temp = await _dbHelper.getSetting('temp_unit');
    final currency = await _dbHelper.getSetting('currency_symbol');
    final farm = await _dbHelper.getSetting('farm_name');
    final logo = await _dbHelper.getSetting('farm_logo');

    if (temp != null) _tempUnit = temp;
    if (currency != null) _currencySymbol = currency;
    if (farm != null) _farmName = farm;
    _farmLogoPath = logo;
    
    notifyListeners();
  }

  Future<void> setTempUnit(String unit) async {
    _tempUnit = unit;
    await _dbHelper.saveSetting('temp_unit', unit);
    notifyListeners();
  }

  Future<void> setCurrencySymbol(String symbol) async {
    _currencySymbol = symbol;
    await _dbHelper.saveSetting('currency_symbol', symbol);
    notifyListeners();
  }

  Future<void> setFarmName(String name) async {
    _farmName = name;
    await _dbHelper.saveSetting('farm_name', name);
    notifyListeners();
  }

  Future<void> setFarmLogo(String? path) async {
    _farmLogoPath = path;
    if (path != null) {
      await _dbHelper.saveSetting('farm_logo', path);
    } else {
      // Logic to remove setting if needed, or just set to empty
      await _dbHelper.saveSetting('farm_logo', '');
    }
    notifyListeners();
  }

  double convertTemp(double celsius) {
    if (_tempUnit == 'Celsius') return celsius;
    return (celsius * 9 / 5) + 32;
  }
}
