class UserModel {
  final String id;
  final String name;
  final String email;
  final double weight;
  final double height;
  final int age;
  final String fitnessGoal;
  final int dailyCalorieTarget;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.weight,
    this.height = 0,
    this.age = 0,
    required this.fitnessGoal,
    this.dailyCalorieTarget = 2000,
    required this.createdAt,
  });

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    double? weight,
    double? height,
    int? age,
    String? fitnessGoal,
    int? dailyCalorieTarget,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      age: age ?? this.age,
      fitnessGoal: fitnessGoal ?? this.fitnessGoal,
      dailyCalorieTarget: dailyCalorieTarget ?? this.dailyCalorieTarget,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'weight': weight,
    'height': height,
    'age': age,
    'fitness_goal': fitnessGoal,
    'daily_calorie_target': dailyCalorieTarget,
    'created_at': createdAt.toIso8601String(),
  };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id']?.toString() ?? '',
    name: json['name'] ?? '',
    email: json['email'] ?? '',
    weight: (json['weight'] as num? ?? 0).toDouble(),
    height: (json['height'] as num? ?? 0).toDouble(),
    age: (json['age'] as num? ?? 0).toInt(),
    fitnessGoal: json['fitness_goal'] ?? '',
    dailyCalorieTarget: (json['daily_calorie_target'] as num? ?? 2000).toInt(),
    createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
  );
}
