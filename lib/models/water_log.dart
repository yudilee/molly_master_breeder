class WaterLog {
  final String id;
  final DateTime date;
  final double? temperature;
  final double? ph;
  final double? ammonia;
  final double? nitrite;
  final double? nitrate;
  final String? notes;
  final String? tankId;
  final String? tankType; // 'General', 'BreedingPair', 'FryBatch'
  final DateTime createdAt;

  WaterLog({
    required this.id,
    required this.date,
    this.temperature,
    this.ph,
    this.ammonia,
    this.nitrite,
    this.nitrate,
    this.notes,
    this.tankId,
    this.tankType = 'General',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'log_date': date.toIso8601String(),
      'temperature': temperature,
      'ph': ph,
      'ammonia': ammonia,
      'nitrite': nitrite,
      'nitrate': nitrate,
      'notes': notes,
      'tank_id': tankId,
      'tank_type': tankType,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory WaterLog.fromMap(Map<String, dynamic> map) {
    return WaterLog(
      id: map['id'],
      date: DateTime.parse(map['log_date']),
      temperature: map['temperature']?.toDouble(),
      ph: map['ph']?.toDouble(),
      ammonia: map['ammonia']?.toDouble(),
      nitrite: map['nitrite']?.toDouble(),
      nitrate: map['nitrate']?.toDouble(),
      notes: map['notes'],
      tankId: map['tank_id'],
      tankType: map['tank_type'] ?? 'General',
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}
