class TreatmentLog {
  final String id;
  final String? tankId;
  final String? fishId;
  final String diseaseName;
  final String medication;
  final String dosage;
  final DateTime startDate;
  final DateTime? endDate;
  final String status; // Active, Completed, Failed
  final String? notes;
  final DateTime createdAt;

  TreatmentLog({
    required this.id,
    this.tankId,
    this.fishId,
    required this.diseaseName,
    required this.medication,
    required this.dosage,
    required this.startDate,
    this.endDate,
    required this.status,
    this.notes,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tank_id': tankId,
      'fish_id': fishId,
      'disease_name': diseaseName,
      'medication': medication,
      'dosage': dosage,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'status': status,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory TreatmentLog.fromMap(Map<String, dynamic> map) {
    return TreatmentLog(
      id: map['id'],
      tankId: map['tank_id'],
      fishId: map['fish_id'],
      diseaseName: map['disease_name'],
      medication: map['medication'],
      dosage: map['dosage'],
      startDate: DateTime.parse(map['start_date']),
      endDate: map['end_date'] != null ? DateTime.parse(map['end_date']) : null,
      status: map['status'],
      notes: map['notes'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  TreatmentLog copyWith({
    String? id,
    String? tankId,
    String? fishId,
    String? diseaseName,
    String? medication,
    String? dosage,
    DateTime? startDate,
    DateTime? endDate,
    String? status,
    String? notes,
    DateTime? createdAt,
  }) {
    return TreatmentLog(
      id: id ?? this.id,
      tankId: tankId ?? this.tankId,
      fishId: fishId ?? this.fishId,
      diseaseName: diseaseName ?? this.diseaseName,
      medication: medication ?? this.medication,
      dosage: dosage ?? this.dosage,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
