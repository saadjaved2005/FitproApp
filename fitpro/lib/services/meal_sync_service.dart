import '../models/meal_model.dart';
import 'api_client.dart';
import 'storage_service.dart';

class MealSyncService {
  static Future<List<MealModel>> fetchAndCacheMealsForUser(String userId) async {
    final normalizedUserId = userId.trim();
    if (normalizedUserId.isEmpty) {
      return _loadCachedMeals();
    }

    try {
      final response = await ApiClient.get(
        '/api/meals',
        queryParameters: {
          'user_id': normalizedUserId,
        },
      );

      if (response['success'] != true) {
        return _loadCachedMeals();
      }

      final mealsJson = List<dynamic>.from(response['data'] as List? ?? const []);
      final remoteMeals = mealsJson
          .map((json) => MealModel.fromJson(Map<String, dynamic>.from(json as Map)))
          .toList();

      // Merge remote + local to avoid accidental loss and prevent duplicates
      final cachedMeals = _loadCachedMeals();
      final merged = _dedupeMeals([...cachedMeals, ...remoteMeals])
        ..sort((a, b) => b.consumedAt.compareTo(a.consumedAt));

      await _cacheMeals(merged);
      return merged;
    } catch (_) {
      return _loadCachedMeals();
    }
  }

  static Future<void> _cacheMeals(List<MealModel> meals) async {
    final payload = _dedupeMeals(meals)
      ..sort((a, b) => b.consumedAt.compareTo(a.consumedAt));
    await StorageService.setMeals(payload.map((meal) => meal.toJson()).toList());
  }

  static List<MealModel> _loadCachedMeals() {
    final mealsJson = StorageService.getMeals() ?? [];
    final meals = mealsJson
        .map((jsonString) {
          try {
            return MealModel.fromJson(jsonString);
          } catch (_) {
            return null;
          }
        })
        .whereType<MealModel>()
        .toList();

    final deduped = _dedupeMeals(meals)
      ..sort((a, b) => b.consumedAt.compareTo(a.consumedAt));
    return deduped;
  }

  static List<MealModel> _dedupeMeals(List<MealModel> meals) {
    final merged = <String, MealModel>{};

    String keyFor(MealModel meal) {
      final id = meal.id.trim();
      if (id.isNotEmpty) return 'id:$id';

      final name = meal.name.trim().toLowerCase();
      final type = meal.mealType.trim().toLowerCase();
      final calories = meal.calories;
      final consumedAt = meal.consumedAt.toIso8601String();
      return 'fp:$name|$type|$calories|$consumedAt';
    }

    for (final meal in meals) {
      merged[keyFor(meal)] = meal;
    }

    return merged.values.toList();
  }
}