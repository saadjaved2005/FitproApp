class WorkoutSession {
  final String id;
  final String workoutId;
  final String workoutName;
  final DateTime startTime;
  final DateTime? endTime;
  final int durationSeconds;
  final int caloriesBurned;
  final bool completed;
  final List<ExerciseSet> exerciseSets;

  WorkoutSession({
    required this.id,
    required this.workoutId,
    required this.workoutName,
    required this.startTime,
    this.endTime,
    required this.durationSeconds,
    required this.caloriesBurned,
    required this.completed,
    required this.exerciseSets,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'workout_id': workoutId,
    'workout_name': workoutName,
    'start_time': startTime.toIso8601String(),
    'end_time': endTime?.toIso8601String(),
    'duration_seconds': durationSeconds,
    'calories_burned': caloriesBurned,
    'completed': completed,
    'exercise_sets': exerciseSets.map((e) => e.toJson()).toList(),
  };

  factory WorkoutSession.fromJson(Map<String, dynamic> json) => WorkoutSession(
    id: json['id']?.toString() ?? '',
    workoutId: json['workout_id']?.toString() ?? '',
    workoutName: json['workout_name'] ?? '',
    startTime: DateTime.tryParse(json['start_time'] ?? '') ?? DateTime.now(),
    endTime: json['end_time'] != null
        ? DateTime.tryParse(json['end_time'])
        : null,
    durationSeconds: (json['duration_seconds'] as num? ?? 0).toInt(),
    caloriesBurned: (json['calories_burned'] as num? ?? 0).toInt(),
    completed: json['completed'] ?? false,
    exerciseSets: List<ExerciseSet>.from(
      (json['exercise_sets'] ?? []).map((x) => ExerciseSet.fromJson(x)),
    ),
  );
}

class ExerciseSet {
  final String exerciseName;
  final int setNumber;
  final int reps;
  final int weight;
  final bool completed;

  ExerciseSet({
    required this.exerciseName,
    required this.setNumber,
    required this.reps,
    required this.weight,
    required this.completed,
  });

  Map<String, dynamic> toJson() => {
    'exercise_name': exerciseName,
    'set_number': setNumber,
    'reps': reps,
    'weight': weight,
    'completed': completed,
  };

  factory ExerciseSet.fromJson(Map<String, dynamic> json) => ExerciseSet(
    exerciseName: json['exercise_name'] ?? '',
    setNumber: (json['set_number'] as num? ?? 0).toInt(),
    reps: (json['reps'] as num? ?? 0).toInt(),
    weight: (json['weight'] as num? ?? 0).toInt(),
    completed: json['completed'] ?? false,
  );
}
