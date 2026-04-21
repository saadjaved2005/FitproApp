class Exercise {
  final int? id;
  final int workoutId;
  final String name;
  final int sets;
  final int reps;
  final int restSeconds;
  final String instructions;
  final String? imageUrl;
  final DateTime? createdAt;

  Exercise({
    this.id,
    required this.workoutId,
    required this.name,
    required this.sets,
    required this.reps,
    required this.restSeconds,
    required this.instructions,
    this.imageUrl,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'workout_id': workoutId,
      'name': name,
      'sets': sets,
      'reps': reps,
      'rest_seconds': restSeconds,
      'instructions': instructions,
      'image_url': imageUrl,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  factory Exercise.fromMap(Map<String, dynamic> row) {
    return Exercise(
      id: row['id'] as int?,
      workoutId: row['workout_id'] as int,
      name: row['name'] as String,
      sets: row['sets'] as int,
      reps: row['reps'] as int,
      restSeconds: row['rest_seconds'] as int,
      instructions: row['instructions'] as String,
      imageUrl: row['image_url'] as String?,
      createdAt: row['created_at'] is DateTime
          ? row['created_at'] as DateTime
          : (row['created_at'] is String ? DateTime.parse(row['created_at'] as String) : null),
    );
  }
}