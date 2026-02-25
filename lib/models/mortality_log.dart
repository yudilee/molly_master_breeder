import 'package:intl/intl.dart';

class MortalityLog {
  final String? id;
  final String fishId; // Links to BreederFish (bulk)
  final DateTime date;
  final int quantity;
  final String? reason;
  final DateTime createdAt;

  MortalityLog({
    this.id,
    required this.fishId,
    required this.date,
    required this.quantity,
    this.reason,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fish_id': fishId,
      'log_date': date.toIso8601String(),
      'quantity': quantity,
      'reason': reason,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory MortalityLog.fromMap(Map<String, dynamic> map) {
    return MortalityLog(
      id: map['id'],
      fishId: map['fish_id'],
      date: DateTime.parse(map['log_date']),
      quantity: map['quantity'],
      reason: map['reason'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  MortalityLog copyWith({
    String? id,
    String? fishId,
    DateTime? date,
    int? quantity,
    String? reason,
    DateTime? createdAt,
  }) {
    return MortalityLog(
      id: id ?? this.id,
      fishId: fishId ?? this.fishId,
      date: date ?? this.date,
      quantity: quantity ?? this.quantity,
      reason: reason ?? this.reason,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
