class InventoryItem {
  final String? id;
  final String itemName;
  final String type; // e.g., 'Food', 'Medication', 'Equipment'
  final double totalQuantity;
  final double currentQuantity;
  final String unit; // e.g., 'grams', 'ml', 'pills'
  final double dailyConsumptionRate;
  final DateTime lastUpdated;
  final String? notes;

  InventoryItem({
    this.id,
    required this.itemName,
    required this.type,
    required this.totalQuantity,
    this.currentQuantity = 0,
    required this.unit,
    this.dailyConsumptionRate = 0,
    DateTime? lastUpdated,
    this.notes,
  }) : this.lastUpdated = lastUpdated ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'item_name': itemName,
      'type': type,
      'total_quantity': totalQuantity,
      'current_quantity': currentQuantity,
      'unit': unit,
      'daily_consumption_rate': dailyConsumptionRate,
      'last_updated': lastUpdated.toIso8601String(),
      'notes': notes,
    };
  }

  factory InventoryItem.fromMap(Map<String, dynamic> map) {
    return InventoryItem(
      id: map['id'],
      itemName: map['item_name'],
      type: map['type'],
      totalQuantity: map['total_quantity'],
      currentQuantity: map['current_quantity'],
      unit: map['unit'],
      dailyConsumptionRate: map['daily_consumption_rate'],
      lastUpdated: DateTime.parse(map['last_updated']),
      notes: map['notes'],
    );
  }

  InventoryItem copyWith({
    String? id,
    String? itemName,
    String? type,
    double? totalQuantity,
    double? currentQuantity,
    String? unit,
    double? dailyConsumptionRate,
    DateTime? lastUpdated,
    String? notes,
  }) {
    return InventoryItem(
      id: id ?? this.id,
      itemName: itemName ?? this.itemName,
      type: type ?? this.type,
      totalQuantity: totalQuantity ?? this.totalQuantity,
      currentQuantity: currentQuantity ?? this.currentQuantity,
      unit: unit ?? this.unit,
      dailyConsumptionRate: dailyConsumptionRate ?? this.dailyConsumptionRate,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      notes: notes ?? this.notes,
    );
  }
}
