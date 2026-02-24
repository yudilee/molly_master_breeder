class WeeklyUpdate {
  final String? id;
  final String? fryBatchId;
  final int weekNumber;
  final int maleCount;
  final int femaleCount;
  final double survivalRate; // percentage
  final double avgSize; // cm
  final double maxSize; // cm (Giant)
  final double minSize; // cm (Runt)
  final String? bestQualityImage;
  final String notes;
  final DateTime createdAt;

  WeeklyUpdate({
    this.id,
    this.fryBatchId,
    required this.weekNumber,
    this.maleCount = 0,
    this.femaleCount = 0,
    this.survivalRate = 0.0,
    this.avgSize = 0.0,
    this.maxSize = 0.0,
    this.minSize = 0.0,
    this.bestQualityImage,
    this.notes = '',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  int get totalCount => maleCount + femaleCount;

  String get genderRatio {
    if (totalCount == 0) return 'N/A';
    return '$maleCount♂ / $femaleCount♀';
  }

  String get monthLabel {
    if (weekNumber <= 4) return 'Month 1';
    if (weekNumber <= 8) return 'Month 2';
    if (weekNumber <= 12) return 'Month 3';
    return 'Month 4';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fry_batch_id': fryBatchId,
      'week_number': weekNumber,
      'male_count': maleCount,
      'female_count': femaleCount,
      'survival_rate': survivalRate,
      'avg_size': avgSize,
      'max_size': maxSize,
      'min_size': minSize,
      'best_quality_image': bestQualityImage,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory WeeklyUpdate.fromMap(Map<String, dynamic> map) {
    return WeeklyUpdate(
      id: map['id'] as String?,
      fryBatchId: map['fry_batch_id'] as String?,
      weekNumber: map['week_number'] as int? ?? 1,
      maleCount: map['male_count'] as int? ?? 0,
      femaleCount: map['female_count'] as int? ?? 0,
      survivalRate: (map['survival_rate'] as num?)?.toDouble() ?? 0.0,
      avgSize: (map['avg_size'] as num?)?.toDouble() ?? 0.0,
      maxSize: (map['max_size'] as num?)?.toDouble() ?? 0.0,
      minSize: (map['min_size'] as num?)?.toDouble() ?? 0.0,
      bestQualityImage: map['best_quality_image'] as String?,
      notes: map['notes'] as String? ?? '',
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : DateTime.now(),
    );
  }

  WeeklyUpdate copyWith({
    String? id,
    String? fryBatchId,
    int? weekNumber,
    int? maleCount,
    int? femaleCount,
    double? survivalRate,
    double? avgSize,
    double? maxSize,
    double? minSize,
    String? bestQualityImage,
    String? notes,
    DateTime? createdAt,
  }) {
    return WeeklyUpdate(
      id: id ?? this.id,
      fryBatchId: fryBatchId ?? this.fryBatchId,
      weekNumber: weekNumber ?? this.weekNumber,
      maleCount: maleCount ?? this.maleCount,
      femaleCount: femaleCount ?? this.femaleCount,
      survivalRate: survivalRate ?? this.survivalRate,
      avgSize: avgSize ?? this.avgSize,
      maxSize: maxSize ?? this.maxSize,
      minSize: minSize ?? this.minSize,
      bestQualityImage: bestQualityImage ?? this.bestQualityImage,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
