class SaleRecord {
  final String id;
  final String itemType; // 'Fish' or 'Fry'
  final String itemId;
  final String itemName;
  final DateTime saleDate;
  final String? buyerName;
  final double price;
  final int quantity;
  final String? notes;
  final DateTime createdAt;

  SaleRecord({
    required this.id,
    required this.itemType,
    required this.itemId,
    required this.itemName,
    required this.saleDate,
    this.buyerName,
    required this.price,
    required this.quantity,
    this.notes,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'item_type': itemType,
      'item_id': itemId,
      'item_name': itemName,
      'sale_date': saleDate.toIso8601String(),
      'buyer_name': buyerName,
      'price': price,
      'quantity': quantity,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory SaleRecord.fromMap(Map<String, dynamic> map) {
    return SaleRecord(
      id: map['id'],
      itemType: map['item_type'],
      itemId: map['item_id'],
      itemName: map['item_name'],
      saleDate: DateTime.parse(map['sale_date']),
      buyerName: map['buyer_name'],
      price: map['price'],
      quantity: map['quantity'],
      notes: map['notes'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}
