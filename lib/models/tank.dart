class Tank {
  final String? id;
  final String name;
  final String type; // 'Breeding', 'Nursery', 'Quarantine', 'Display', etc.
  final String? location;
  final double? capacity; // in liters or gallons
  final String? notes;
  final String? imagePath;
  final DateTime createdAt;

  Tank({
    this.id,
    required this.name,
    required this.type,
    this.location,
    this.capacity,
    this.notes,
    this.imagePath,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'location': location,
      'capacity': capacity,
      'notes': notes,
      'image_path': imagePath,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Tank.fromMap(Map<String, dynamic> map) {
    return Tank(
      id: map['id'],
      name: map['name'],
      type: map['type'],
      location: map['location'],
      capacity: map['capacity']?.toDouble(),
      notes: map['notes'],
      imagePath: map['image_path'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Tank copyWith({
    String? id,
    String? name,
    String? type,
    String? location,
    double? capacity,
    String? notes,
    String? imagePath,
    DateTime? createdAt,
  }) {
    return Tank(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      location: location ?? this.location,
      capacity: capacity ?? this.capacity,
      notes: notes ?? this.notes,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
