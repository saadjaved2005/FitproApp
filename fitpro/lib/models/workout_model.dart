class WorkoutModel {
  final String id;
  final String name;
  final String description;
  final int duration;
  final int difficulty;
  final String imageUrl;
  final List<String> exercises;

  WorkoutModel({
    required this.id,
    required this.name,
    required this.description,
    required this.duration,
    required this.difficulty,
    required this.imageUrl,
    required this.exercises,
  });

  WorkoutModel copyWith({
    String? id,
    String? name,
    String? description,
    int? duration,
    int? difficulty,
    String? imageUrl,
    List<String>? exercises,
  }) {
    return WorkoutModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      duration: duration ?? this.duration,
      difficulty: difficulty ?? this.difficulty,
      imageUrl: imageUrl ?? this.imageUrl,
      exercises: exercises ?? this.exercises,
    );
  }

  factory WorkoutModel.fromJson(Map<String, dynamic> json) => WorkoutModel(
    id: json['id']?.toString() ?? '',
    name: json['name'] ?? '',
    description: json['description'] ?? '',
    duration: (json['duration'] as num? ?? 0).toInt(),
    difficulty: (json['difficulty'] as num? ?? 1).toInt(),
    imageUrl: json['image_url'] ?? json['imageUrl'] ?? '',
    exercises: List<String>.from(json['exercises'] ?? []),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'duration': duration,
    'difficulty': difficulty,
    'image_url': imageUrl,
    'exercises': exercises,
  };
}
