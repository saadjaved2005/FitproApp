class Workout {
  final int? id;
  final int userId;
  final String name;
  final String description;
  final int duration;
  final int difficulty;
  final String? imageUrl;
  final String category;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Workout({
    this.id,
    required this.userId,
    required this.name,
    required this.description,
    required this.duration,
    required this.difficulty,
    this.imageUrl,
    required this.category,
    this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'description': description,
      'duration': duration,
      'difficulty': difficulty,
      'image_url': imageUrl,
      'category': category,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  factory Workout.fromMap(Map<String, dynamic> row) {
    int? toInt(dynamic v) {
      if (v == null) return null;
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse(v.toString());
    }

    DateTime? toDateTime(dynamic v) {
      if (v == null) return null;
      if (v is DateTime) return v;
      final s = v.toString().trim();
      if (s.isEmpty) return null;
      return DateTime.tryParse(s);
    }

    final rawImage = row['image_url'];
    final image = (rawImage == null || rawImage.toString().trim().isEmpty)
        ? null
        : rawImage.toString();

    return Workout(
      id: toInt(row['id']),
      userId: toInt(row['user_id']) ?? 0,
      name: (row['name'] ?? '').toString(),
      description: (row['description'] ?? '').toString(),
      duration: toInt(row['duration']) ?? 0,
      difficulty: toInt(row['difficulty']) ?? 1,
      imageUrl: image,
      category: (row['category'] ?? 'General').toString(),
      createdAt: toDateTime(row['created_at']),
      updatedAt: toDateTime(row['updated_at']),
    );
  }
}