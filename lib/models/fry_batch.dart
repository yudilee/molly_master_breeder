class FryBatch {
  final String? id;
  final String? breedingPairId;
  final DateTime birthDate;
  final int initialCount;
  final int count; // Current count
  final String? strainId;
  final String? imagePath;
  final DateTime createdAt;
  final String? tankId;

  // Joined fields (not stored)
  final String? maleName;
  final String? femaleName;
  final String? strainName;

  FryBatch({
    this.id,
    this.breedingPairId,
    required this.birthDate,
    required this.initialCount,
    int? count,
    this.strainId,
    this.imagePath,
    this.maleName,
    this.femaleName,
    this.strainName,
    this.tankId,
    DateTime? createdAt,
  })  : count = count ?? initialCount,
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'breeding_pair_id': breedingPairId,
      'birth_date': birthDate.toIso8601String(),
      'initial_count': initialCount,
      'count': count,
      'strain_id': strainId,
      'image_path': imagePath,
      'created_at': createdAt.toIso8601String(),
      'tank_id': tankId,
    };
  }

  factory FryBatch.fromMap(Map<String, dynamic> map) {
    return FryBatch(
      id: map['id'] as String?,
      breedingPairId: map['breeding_pair_id'] as String?,
      birthDate: map['birth_date'] != null
          ? DateTime.parse(map['birth_date'] as String)
          : DateTime.now(),
      initialCount: map['initial_count'] as int? ?? 0,
      count: map['count'] as int? ?? map['initial_count'] as int? ?? 0,
      strainId: map['strain_id'] as String?,
      imagePath: map['image_path'] as String?,
      maleName: map['male_name'] as String?,
      femaleName: map['female_name'] as String?,
      strainName: map['strain_name'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : DateTime.now(),
      tankId: map['tank_id'] as String?,
    );
  }

  FryBatch copyWith({
    String? id,
    String? breedingPairId,
    DateTime? birthDate,
    int? initialCount,
    int? count,
    String? strainId,
    String? imagePath,
    String? maleName,
    String? femaleName,
    String? strainName,
    String? tankId,
    DateTime? createdAt,
  }) {
    return FryBatch(
      id: id ?? this.id,
      breedingPairId: breedingPairId ?? this.breedingPairId,
      birthDate: birthDate ?? this.birthDate,
      initialCount: initialCount ?? this.initialCount,
      count: count ?? this.count,
      strainId: strainId ?? this.strainId,
      imagePath: imagePath ?? this.imagePath,
      maleName: maleName ?? this.maleName,
      femaleName: femaleName ?? this.femaleName,
      strainName: strainName ?? this.strainName,
      tankId: tankId ?? this.tankId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
