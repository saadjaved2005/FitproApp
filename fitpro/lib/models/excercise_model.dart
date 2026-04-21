class ExerciseModel {
  final String id;
  final String name;
  final int sets;
  final int reps;
  final int restSeconds;
  final String instructions;
  final String imageUrl;

  ExerciseModel({
    required this.id,
    required this.name,
    required this.sets,
    required this.reps,
    required this.restSeconds,
    required this.instructions,
    required this.imageUrl,
  });

  factory ExerciseModel.fromJson(Map<String, dynamic> json) => ExerciseModel(
    id: json['id'] ?? '',
    name: json['name'] ?? '',
    sets: json['sets'] ?? 0,
    reps: json['reps'] ?? 0,
    restSeconds: json['rest_seconds'] ?? 0,
    instructions: json['instructions'] ?? '',
    imageUrl: json['image_url'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'sets': sets,
    'reps': reps,
    'rest_seconds': restSeconds,
    'instructions': instructions,
    'image_url': imageUrl,
  };
}