class Meal {
  final int? id;
  final int userId;
  final String name;
  final String mealType;
  final int calories;
  final double protein;
  final double carbs;
  final double fat;
  final String notes;
  final DateTime consumedAt;
  final DateTime? createdAt;

  Meal({
    this.id,
    required this.userId,
    required this.name,
    required this.mealType,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.notes,
    required this.consumedAt,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'meal_type': mealType,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'notes': notes,
      'consumed_at': consumedAt.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
    };
  }

  factory Meal.fromMap(Map<String, dynamic> row) {
    int? toInt(dynamic v) {
      if (v == null) return null;
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse(v.toString());
    }

    double toDouble(dynamic v) {
      if (v == null) return 0.0;
      if (v is double) return v;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0.0;
    }

    DateTime? toDateTime(dynamic v) {
      if (v == null) return null;
      if (v is DateTime) return v;
      final s = v.toString().trim();
      if (s.isEmpty) return null;
      return DateTime.tryParse(s);
    }

    return Meal(
      id: toInt(row['id']),
      userId: toInt(row['user_id']) ?? 0,
      name: (row['name'] ?? '').toString(),
      mealType: (row['meal_type'] ?? 'meal').toString(),
      calories: toInt(row['calories']) ?? 0,
      protein: toDouble(row['protein']),
      carbs: toDouble(row['carbs']),
      fat: toDouble(row['fat']),
      notes: (row['notes'] ?? '').toString(),
      consumedAt: toDateTime(row['consumed_at']) ?? DateTime.now(),
      createdAt: toDateTime(row['created_at']),
    );
  }
}