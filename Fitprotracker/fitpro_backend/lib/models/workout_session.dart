class WorkoutSession {
  final int? id;
  final int userId;
  final int? workoutId;
  final String workoutName;
  final DateTime startTime;
  final DateTime? endTime;
  final int durationSeconds;
  final int caloriesBurned;
  final bool completed;
  final String? notes;
  final DateTime? createdAt;

  WorkoutSession({
    this.id,
    required this.userId,
    this.workoutId,
    required this.workoutName,
    required this.startTime,
    this.endTime,
    required this.durationSeconds,
    required this.caloriesBurned,
    required this.completed,
    this.notes,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'workout_id': workoutId,
      'workout_name': workoutName,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime?.toIso8601String(),
      'duration_seconds': durationSeconds,
      'calories_burned': caloriesBurned,
      'completed': completed ? 1 : 0,
      'notes': notes,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  factory WorkoutSession.fromMap(Map<String, dynamic> row) {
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

    bool toBool(dynamic v) {
      if (v == null) return false;
      if (v is bool) return v;
      if (v is num) return v == 1;
      final s = v.toString().toLowerCase().trim();
      return s == '1' || s == 'true';
    }

    return WorkoutSession(
      id: toInt(row['id']),
      userId: toInt(row['user_id']) ?? 0,
      workoutId: toInt(row['workout_id']),
      workoutName: (row['workout_name'] ?? '').toString(),
      startTime: toDateTime(row['start_time']) ?? DateTime.now(),
      endTime: toDateTime(row['end_time']),
      durationSeconds: toInt(row['duration_seconds']) ?? 0,
      caloriesBurned: toInt(row['calories_burned']) ?? 0,
      completed: toBool(row['completed']),
      notes: row['notes']?.toString(),
      createdAt: toDateTime(row['created_at']),
    );
  }
}