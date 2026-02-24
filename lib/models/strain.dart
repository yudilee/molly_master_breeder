class Strain {
  final String? id;
  final String name;
  final String visualColor;
  final String dorsalFinTraits;
  final String tailFinTraits;
  final String analFinTraits;
  final String eyeColor;
  final String patternDescription;
  final String? imagePath;
  final DateTime createdAt;

  Strain({
    this.id,
    required this.name,
    required this.visualColor,
    this.dorsalFinTraits = '',
    this.tailFinTraits = '',
    this.analFinTraits = '',
    this.eyeColor = '',
    this.patternDescription = '',
    this.imagePath,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'visual_color': visualColor,
      'dorsal_fin_traits': dorsalFinTraits,
      'tail_fin_traits': tailFinTraits,
      'anal_fin_traits': analFinTraits,
      'eye_color': eyeColor,
      'pattern_description': patternDescription,
      'image_path': imagePath,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Strain.fromMap(Map<String, dynamic> map) {
    return Strain(
      id: map['id'] as String?,
      name: map['name'] as String? ?? '',
      visualColor: map['visual_color'] as String? ?? '',
      dorsalFinTraits: map['dorsal_fin_traits'] as String? ?? '',
      tailFinTraits: map['tail_fin_traits'] as String? ?? '',
      analFinTraits: map['anal_fin_traits'] as String? ?? '',
      eyeColor: map['eye_color'] as String? ?? '',
      patternDescription: map['pattern_description'] as String? ?? '',
      imagePath: map['image_path'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : DateTime.now(),
    );
  }

  Strain copyWith({
    String? id,
    String? name,
    String? visualColor,
    String? dorsalFinTraits,
    String? tailFinTraits,
    String? analFinTraits,
    String? eyeColor,
    String? patternDescription,
    String? imagePath,
    DateTime? createdAt,
  }) {
    return Strain(
      id: id ?? this.id,
      name: name ?? this.name,
      visualColor: visualColor ?? this.visualColor,
      dorsalFinTraits: dorsalFinTraits ?? this.dorsalFinTraits,
      tailFinTraits: tailFinTraits ?? this.tailFinTraits,
      analFinTraits: analFinTraits ?? this.analFinTraits,
      eyeColor: eyeColor ?? this.eyeColor,
      patternDescription: patternDescription ?? this.patternDescription,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
