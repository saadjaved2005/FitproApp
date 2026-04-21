class User {
  final int? id;
  final String name;
  final String email;
  final String password;
  final double weight;
  final double height;
  final int age;
  final String fitnessGoal;
  final int dailyCalorieTarget;
  final String? authToken;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  User({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    this.weight = 0,
    this.height = 0,
    this.age = 0,
    this.fitnessGoal = '',
    this.dailyCalorieTarget = 2000,
    this.authToken,
    this.createdAt,
    this.updatedAt,
  });

  /// Full map including password (for internal use only)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'weight': weight,
      'height': height,
      'age': age,
      'fitness_goal': fitnessGoal,
      'daily_calorie_target': dailyCalorieTarget,
      'auth_token': authToken,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Safe map excluding password and token (for API responses)
  Map<String, dynamic> toSafeMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'weight': weight,
      'height': height,
      'age': age,
      'fitness_goal': fitnessGoal,
      'daily_calorie_target': dailyCalorieTarget,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Parse from MySQL row — handles both old (10 cols) and new (12 cols) schemas.
  ///
  /// Old schema: id, name, email, password, weight, height, age, fitness_goal, created_at, updated_at
  /// New schema: id, name, email, password, weight, height, age, fitness_goal, daily_calorie_target, auth_token, created_at, updated_at
  factory User.fromMap(List row) {
    final columnCount = row.length;

    if (columnCount >= 12) {
      // New schema with daily_calorie_target and auth_token
      return User(
        id: row[0],
        name: row[1],
        email: row[2],
        password: row[3],
        weight: (row[4] as num).toDouble(),
        height: (row[5] as num).toDouble(),
        age: row[6],
        fitnessGoal: row[7] ?? '',
        dailyCalorieTarget: row[8] ?? 2000,
        authToken: row[9],
        createdAt: row[10] is DateTime ? row[10] : null,
        updatedAt: row[11] is DateTime ? row[11] : null,
      );
    } else {
      // Old schema (10 columns) — without daily_calorie_target and auth_token
      return User(
        id: row[0],
        name: row[1],
        email: row[2],
        password: row[3],
        weight: (row[4] as num).toDouble(),
        height: (row[5] as num).toDouble(),
        age: row[6],
        fitnessGoal: row[7] ?? '',
        dailyCalorieTarget: 2000,
        authToken: null,
        createdAt: row.length > 8 && row[8] is DateTime ? row[8] : null,
        updatedAt: row.length > 9 && row[9] is DateTime ? row[9] : null,
      );
    }
  }

  /// Parse from a named-column map (preferred — column-order independent)
  factory User.fromNamedMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as int?,
      name: (map['name'] ?? '') as String,
      email: (map['email'] ?? '') as String,
      password: (map['password'] ?? '') as String,
      weight: (map['weight'] as num?)?.toDouble() ?? 0,
      height: (map['height'] as num?)?.toDouble() ?? 0,
      age: (map['age'] as int?) ?? 0,
      fitnessGoal: (map['fitness_goal'] ?? '') as String,
      dailyCalorieTarget: (map['daily_calorie_target'] as int?) ?? 2000,
      authToken: map['auth_token'] as String?,
      createdAt: map['created_at'] is DateTime ? map['created_at'] : null,
      updatedAt: map['updated_at'] is DateTime ? map['updated_at'] : null,
    );
  }
}