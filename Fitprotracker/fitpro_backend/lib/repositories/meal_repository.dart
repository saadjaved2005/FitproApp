import '../database.dart';
import '../database_config.dart';
import '../models/meal.dart';

class MealRepository {
  final Database db = Database();

  // Get all meals for a user
  Future<List<Meal>> getMealsByUser(int userId) async {
    try {
      final results = await db.queryMap(
        'SELECT * FROM ${DatabaseConfig.mealsTable} '
        'WHERE user_id = ? ORDER BY consumed_at DESC',
        [userId],
      );
      return results.map((row) => Meal.fromMap(row)).toList();
    } catch (e) {
      print('Error getting meals: $e');
      return [];
    }
  }

  // Get meal by ID
  Future<Meal?> getMealById(int id) async {
    try {
      final results = await db.queryMap(
        'SELECT * FROM ${DatabaseConfig.mealsTable} WHERE id = ?',
        [id],
      );
      if (results.isEmpty) return null;
      return Meal.fromMap(results.first);
    } catch (e) {
      print('Error getting meal: $e');
      return null;
    }
  }

  // Get meal by ID and user (ownership-safe)
  Future<Meal?> getMealByIdForUser(int id, int userId) async {
    try {
      final results = await db.queryMap(
        'SELECT * FROM ${DatabaseConfig.mealsTable} WHERE id = ? AND user_id = ? LIMIT 1',
        [id, userId],
      );
      if (results.isEmpty) return null;
      return Meal.fromMap(results.first);
    } catch (e) {
      print('Error getting meal for user: $e');
      return null;
    }
  }

  // Create meal (plain insert)
  Future<int?> createMeal(Meal meal) async {
    try {
      await db.execute(
        'INSERT INTO ${DatabaseConfig.mealsTable} '
        '(user_id, name, meal_type, calories, protein, carbs, fat, notes, consumed_at) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          meal.userId,
          meal.name,
          meal.mealType,
          meal.calories,
          meal.protein,
          meal.carbs,
          meal.fat,
          meal.notes,
          meal.consumedAt.toIso8601String(),
        ],
      );
      return await db.getLastInsertId();
    } catch (e) {
      print('Error creating meal: $e');
      return null;
    }
  }

  // Find likely duplicate for same user
  Future<Meal?> findDuplicateForUser({
    required int userId,
    required String name,
    required String mealType,
    required int calories,
    required DateTime consumedAt,
  }) async {
    try {
      final results = await db.queryMap(
        'SELECT * FROM ${DatabaseConfig.mealsTable} '
        'WHERE user_id = ? '
        'AND LOWER(TRIM(name)) = LOWER(TRIM(?)) '
        'AND LOWER(TRIM(meal_type)) = LOWER(TRIM(?)) '
        'AND calories = ? '
        'AND consumed_at = ? '
        'ORDER BY id DESC LIMIT 1',
        [
          userId,
          name,
          mealType,
          calories,
          consumedAt.toIso8601String(),
        ],
      );

      if (results.isEmpty) return null;
      return Meal.fromMap(results.first);
    } catch (e) {
      print('Error finding duplicate meal: $e');
      return null;
    }
  }

  // Upsert-like helper for sync-style writes
  Future<int?> createOrUpdateByFingerprint(Meal meal) async {
    try {
      final existing = await findDuplicateForUser(
        userId: meal.userId,
        name: meal.name,
        mealType: meal.mealType,
        calories: meal.calories,
        consumedAt: meal.consumedAt,
      );

      if (existing != null && existing.id != null) {
        await db.execute(
          'UPDATE ${DatabaseConfig.mealsTable} '
          'SET protein = ?, carbs = ?, fat = ?, notes = ? '
          'WHERE id = ?',
          [
            meal.protein,
            meal.carbs,
            meal.fat,
            meal.notes,
            existing.id,
          ],
        );
        return existing.id;
      }

      return await createMeal(meal);
    } catch (e) {
      print('Error in createOrUpdateByFingerprint: $e');
      return null;
    }
  }

  // Update meal
  Future<bool> updateMeal(Meal meal) async {
    try {
      await db.execute(
        'UPDATE ${DatabaseConfig.mealsTable} '
        'SET name = ?, meal_type = ?, calories = ?, protein = ?, '
        'carbs = ?, fat = ?, notes = ?, consumed_at = ? '
        'WHERE id = ?',
        [
          meal.name,
          meal.mealType,
          meal.calories,
          meal.protein,
          meal.carbs,
          meal.fat,
          meal.notes,
          meal.consumedAt.toIso8601String(),
          meal.id,
        ],
      );
      return true;
    } catch (e) {
      print('Error updating meal: $e');
      return false;
    }
  }

  // Delete meal
  Future<bool> deleteMeal(int id) async {
    try {
      await db.execute(
        'DELETE FROM ${DatabaseConfig.mealsTable} WHERE id = ?',
        [id],
      );
      return true;
    } catch (e) {
      print('Error deleting meal: $e');
      return false;
    }
  }

  // Delete meal with ownership check
  Future<bool> deleteMealForUser(int id, int userId) async {
    try {
      await db.execute(
        'DELETE FROM ${DatabaseConfig.mealsTable} WHERE id = ? AND user_id = ?',
        [id, userId],
      );
      return true;
    } catch (e) {
      print('Error deleting meal for user: $e');
      return false;
    }
  }

  // Get today's calories for a user
  Future<int> getTodayCalories(int userId) async {
    try {
      final results = await db.query(
        'SELECT COALESCE(SUM(calories), 0) '
        'FROM ${DatabaseConfig.mealsTable} '
        'WHERE user_id = ? AND DATE(consumed_at) = CURDATE()',
        [userId],
      );
      return (results.first[0] as num?)?.toInt() ?? 0;
    } catch (e) {
      print('Error getting today calories: $e');
      return 0;
    }
  }
}