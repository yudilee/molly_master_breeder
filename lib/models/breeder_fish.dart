class BreederFish {
  final String? id;
  final String? strainId; // Optional: Link to a master strain
  final String name;
  final String gender; // "Male" or "Female"
  final DateTime? birthDate;
  final String? physicalCharacteristics;
  final String? imagePath;
  final DateTime createdAt;

  // Origin Tracking
  final String origin; // 'Bought' or 'Bred'
  final String? sourceBatchId; // Optional: Link to a FryBatch if 'Bred'
  final String status; // 'Active', 'Sold', 'Deceased', 'Culled'
  final String? tankId;
  final bool isBulk;
  final int quantity;

  // UI Helper property
  String? strainName; // Populated via SQL JOIN or Provider
  String? sourceBatchName; // Populated via SQL JOIN
  String? parentMaleName; // Populated via SQL JOIN to trace F1 parents

  BreederFish({
    this.id,
    this.strainId,
    required this.name,
    required this.gender,
    this.birthDate,
    this.physicalCharacteristics,
    this.imagePath,
    DateTime? createdAt,
    this.strainName,
    this.origin = 'Bought',
    this.sourceBatchId,
    this.sourceBatchName,
    this.parentMaleName,
    this.status = 'Active',
    this.tankId,
    this.isBulk = false,
    this.quantity = 1,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'strain_id': strainId,
      'name': name,
      'gender': gender,
      'birth_date': birthDate?.toIso8601String(),
      'physical_characteristics': physicalCharacteristics,
      'image_path': imagePath,
      'created_at': createdAt.toIso8601String(),
      'origin': origin,
      'source_batch_id': sourceBatchId,
      'status': status,
      'tank_id': tankId,
      'is_bulk': isBulk ? 1 : 0,
      'quantity': quantity,
    };
  }

  factory BreederFish.fromMap(Map<String, dynamic> map) {
    return BreederFish(
      id: map['id'],
      strainId: map['strain_id'],
      name: map['name'],
      gender: map['gender'],
      birthDate: map['birth_date'] != null
          ? DateTime.tryParse(map['birth_date'])
          : null,
      physicalCharacteristics: map['physical_characteristics'],
      imagePath: map['image_path'],
      createdAt: DateTime.parse(map['created_at']),
      strainName: map['strain_name'], // from JOIN
      origin: map['origin'] ?? 'Bought',
      sourceBatchId: map['source_batch_id'],
      sourceBatchName: map['source_batch_name'], // from JOIN
      parentMaleName: map['parent_male_name'], // from JOIN
      status: map['status'] ?? 'Active',
      tankId: map['tank_id'],
      isBulk: map['is_bulk'] == 1,
      quantity: map['quantity'] ?? 1,
    );
  }

  BreederFish copyWith({
    String? id,
    String? strainId,
    String? name,
    String? gender,
    DateTime? birthDate,
    String? physicalCharacteristics,
    String? imagePath,
    String? strainName,
    String? origin,
    String? sourceBatchId,
    String? sourceBatchName,
    String? parentMaleName,
    DateTime? createdAt,
    String? status,
    String? tankId,
    bool? isBulk,
    int? quantity,
  }) {
    return BreederFish(
      id: id ?? this.id,
      strainId: strainId ?? this.strainId,
      name: name ?? this.name,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
      physicalCharacteristics:
          physicalCharacteristics ?? this.physicalCharacteristics,
      imagePath: imagePath ?? this.imagePath,
      strainName: strainName ?? this.strainName,
      origin: origin ?? this.origin,
      sourceBatchId: sourceBatchId ?? this.sourceBatchId,
      sourceBatchName: sourceBatchName ?? this.sourceBatchName,
      parentMaleName: parentMaleName ?? this.parentMaleName,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      tankId: tankId ?? this.tankId,
      isBulk: isBulk ?? this.isBulk,
      quantity: quantity ?? this.quantity,
    );
  }
}
