import 'dart:convert';
import 'breeder_fish.dart';

class BreedingPair {
  final String? id;
  final String? strainId;
  final String maleFishId;
  final List<String> femaleFishIds;
  final DateTime? startDate;
  final String? imagePath;
  final DateTime createdAt;
  final String? tankId;

  // Joined fields (not stored)
  final String? strainName;
  BreederFish? maleFish;
  List<BreederFish>? femaleFishes;

  BreedingPair({
    this.id,
    this.strainId,
    required this.maleFishId,
    required this.femaleFishIds,
    this.startDate,
    this.imagePath,
    this.strainName,
    this.maleFish,
    this.femaleFishes,
    this.tankId,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'strain_id': strainId,
      'male_fish_id': maleFishId,
      'female_fish_ids': jsonEncode(femaleFishIds),
      'start_date': startDate?.toIso8601String(),
      'image_path': imagePath,
      'created_at': createdAt.toIso8601String(),
      'tank_id': tankId,
    };
  }

  factory BreedingPair.fromMap(Map<String, dynamic> map) {
    return BreedingPair(
      id: map['id'] as String?,
      strainId: map['strain_id'] as String?,
      maleFishId: map['male_fish_id'] as String? ?? '',
      femaleFishIds: map['female_fish_ids'] != null
          ? List<String>.from(jsonDecode(map['female_fish_ids'] as String))
          : [],
      startDate: map['start_date'] != null
          ? DateTime.parse(map['start_date'] as String)
          : null,
      imagePath: map['image_path'] as String?,
      strainName: map['strain_name'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : DateTime.now(),
      tankId: map['tank_id'] as String?,
    );
  }

  BreedingPair copyWith({
    String? id,
    String? strainId,
    String? maleFishId,
    List<String>? femaleFishIds,
    DateTime? startDate,
    String? imagePath,
    String? strainName,
    BreederFish? maleFish,
    List<BreederFish>? femaleFishes,
    String? tankId,
    DateTime? createdAt,
  }) {
    return BreedingPair(
      id: id ?? this.id,
      strainId: strainId ?? this.strainId,
      maleFishId: maleFishId ?? this.maleFishId,
      femaleFishIds: femaleFishIds ?? this.femaleFishIds,
      startDate: startDate ?? this.startDate,
      imagePath: imagePath ?? this.imagePath,
      strainName: strainName ?? this.strainName,
      maleFish: maleFish ?? this.maleFish,
      femaleFishes: femaleFishes ?? this.femaleFishes,
      tankId: tankId ?? this.tankId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
