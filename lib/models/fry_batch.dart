class FryBatch {
  final String? id;
  final String? breedingPairId;
  final DateTime birthDate;
  final int initialCount;
  final String? imagePath;
  final DateTime createdAt;

  // Joined fields (not stored)
  final String? maleName;
  final String? femaleName;
  final String? strainName;

  FryBatch({
    this.id,
    this.breedingPairId,
    required this.birthDate,
    required this.initialCount,
    this.imagePath,
    this.maleName,
    this.femaleName,
    this.strainName,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'breeding_pair_id': breedingPairId,
      'birth_date': birthDate.toIso8601String(),
      'initial_count': initialCount,
      'image_path': imagePath,
      'created_at': createdAt.toIso8601String(),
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
      imagePath: map['image_path'] as String?,
      maleName: map['male_name'] as String?,
      femaleName: map['female_name'] as String?,
      strainName: map['strain_name'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : DateTime.now(),
    );
  }

  FryBatch copyWith({
    String? id,
    String? breedingPairId,
    DateTime? birthDate,
    int? initialCount,
    String? imagePath,
    String? maleName,
    String? femaleName,
    String? strainName,
    DateTime? createdAt,
  }) {
    return FryBatch(
      id: id ?? this.id,
      breedingPairId: breedingPairId ?? this.breedingPairId,
      birthDate: birthDate ?? this.birthDate,
      initialCount: initialCount ?? this.initialCount,
      imagePath: imagePath ?? this.imagePath,
      maleName: maleName ?? this.maleName,
      femaleName: femaleName ?? this.femaleName,
      strainName: strainName ?? this.strainName,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
