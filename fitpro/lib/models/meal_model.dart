import 'dart:convert';

class MealModel {
  final String id;
  final String? sessionId;
  final String name;
  final String mealType;
  final int calories;
  final double protein;
  final double carbs;
  final double fat;
  final String notes;
  final DateTime consumedAt;

  MealModel({
    required this.id,
    this.sessionId,
    required this.name,
    required this.mealType,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.notes,
    required this.consumedAt,
  });

  /// Convert to JSON string for storage
  String toJson() {
    return jsonEncode({
      'id': id,
      'session_id': sessionId,
      'name': name,
      'mealType': mealType,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'notes': notes,
      'consumedAt': consumedAt.toIso8601String(),
    });
  }

  /// Create from JSON string or Map
  factory MealModel.fromJson(dynamic json) {
    try {
      late Map<String, dynamic> data;
      
      // Handle both String and Map inputs
      if (json is String) {
        data = jsonDecode(json) as Map<String, dynamic>;
      } else if (json is Map) {
        data = Map<String, dynamic>.from(json);
      } else {
        throw Exception('Invalid JSON type: ${json.runtimeType}');
      }

      return MealModel(
        id: data['id']?.toString() ?? '',
        sessionId: data['session_id']?.toString(),
        name: data['name']?.toString() ?? '',
        mealType: (data['mealType'] ?? data['meal_type'])?.toString() ?? 'Lunch',
        calories: int.tryParse(data['calories'].toString()) ?? 0,
        protein: double.tryParse(data['protein'].toString()) ?? 0.0,
        carbs: double.tryParse(data['carbs'].toString()) ?? 0.0,
        fat: double.tryParse(data['fat'].toString()) ?? 0.0,
        notes: data['notes']?.toString() ?? '',
        consumedAt: DateTime.tryParse(data['consumedAt']?.toString() ?? data['consumed_at']?.toString() ?? '') ?? DateTime.now(),
      );
    } catch (e) {
      throw Exception('Error parsing meal JSON: $e');
    }
  }

  /// Copy with modifications
  MealModel copyWith({
    String? id,
    String? sessionId,
    String? name,
    String? mealType,
    int? calories,
    double? protein,
    double? carbs,
    double? fat,
    String? notes,
    DateTime? consumedAt,
  }) {
    return MealModel(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      name: name ?? this.name,
      mealType: mealType ?? this.mealType,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      notes: notes ?? this.notes,
      consumedAt: consumedAt ?? this.consumedAt,
    );
  }

  @override
  String toString() => 'MealModel(id: $id, name: $name, calories: $calories)';
}