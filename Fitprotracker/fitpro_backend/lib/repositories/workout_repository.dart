import '../database.dart';
import '../database_config.dart';
import '../models/workout.dart';

class WorkoutRepository {
  final Database db = Database();

  // Get all workouts
  Future<List<Workout>> getAllWorkouts() async {
    try {
      final results = await db.queryMap(
        'SELECT * FROM ${DatabaseConfig.workoutsTable} ORDER BY created_at DESC',
      );
      return results.map((row) => Workout.fromMap(row)).toList();
    } catch (e) {
      print('Error getting workouts: $e');
      return [];
    }
  }

  // Get workouts by user (latest 5 only)
  Future<List<Workout>> getWorkoutsByUser(int userId) async {
    try {
      final results = await db.queryMap(
        'SELECT * FROM ${DatabaseConfig.workoutsTable} '
        'WHERE user_id = ? ORDER BY created_at DESC LIMIT 5',
        [userId],
      );
      return results.map((row) => Workout.fromMap(row)).toList();
    } catch (e) {
      print('Error getting workouts by user: $e');
      return [];
    }
  }

  // Get workout by ID
  Future<Workout?> getWorkoutById(int id) async {
    try {
      final results = await db.queryMap(
        'SELECT * FROM ${DatabaseConfig.workoutsTable} WHERE id = ? LIMIT 1',
        [id],
      );
      if (results.isEmpty) return null;
      return Workout.fromMap(results.first);
    } catch (e) {
      print('Error getting workout: $e');
      return null;
    }
  }

  // Get workout by ID and user
  Future<Workout?> getWorkoutByIdForUser(int id, int userId) async {
    try {
      final results = await db.queryMap(
        'SELECT * FROM ${DatabaseConfig.workoutsTable} '
        'WHERE id = ? AND user_id = ? LIMIT 1',
        [id, userId],
      );
      if (results.isEmpty) return null;
      return Workout.fromMap(results.first);
    } catch (e) {
      print('Error getting workout for user: $e');
      return null;
    }
  }

  // Get workouts by category
  Future<List<Workout>> getWorkoutsByCategory(String category) async {
    try {
      final results = await db.queryMap(
        'SELECT * FROM ${DatabaseConfig.workoutsTable} '
        'WHERE category = ? ORDER BY created_at DESC',
        [category],
      );
      return results.map((row) => Workout.fromMap(row)).toList();
    } catch (e) {
      print('Error getting workouts by category: $e');
      return [];
    }
  }

  // Create workout
  Future<int?> createWorkout(Workout workout) async {
    try {
      await db.execute(
        'INSERT INTO ${DatabaseConfig.workoutsTable} '
        '(user_id, name, description, duration, difficulty, image_url, category) '
        'VALUES (?, ?, ?, ?, ?, ?, ?)',
        [
          workout.userId,
          workout.name,
          workout.description,
          workout.duration,
          workout.difficulty,
          workout.imageUrl,
          workout.category,
        ],
      );
      return await db.getLastInsertId();
    } catch (e) {
      print('Error creating workout: $e');
      return null;
    }
  }

  // Find likely duplicate workout for a user by fingerprint
  Future<Workout?> findDuplicateForUser({
    required int userId,
    required String name,
    required int duration,
  }) async {
    try {
      final results = await db.queryMap(
        'SELECT * FROM ${DatabaseConfig.workoutsTable} '
        'WHERE user_id = ? '
        'AND LOWER(TRIM(name)) = LOWER(TRIM(?)) '
        'AND duration = ? '
        'ORDER BY id DESC LIMIT 1',
        [userId, name, duration],
      );
      if (results.isEmpty) return null;
      return Workout.fromMap(results.first);
    } catch (e) {
      print('Error finding duplicate workout: $e');
      return null;
    }
  }

  // Upsert-like create/update for sync scenarios
  Future<int?> createOrUpdateByFingerprint(Workout workout) async {
    try {
      final existing = await findDuplicateForUser(
        userId: workout.userId,
        name: workout.name,
        duration: workout.duration,
      );

      if (existing != null && existing.id != null) {
        await db.execute(
          'UPDATE ${DatabaseConfig.workoutsTable} '
          'SET description = ?, difficulty = ?, image_url = ?, category = ? '
          'WHERE id = ? AND user_id = ?',
          [
            workout.description,
            workout.difficulty,
            workout.imageUrl,
            workout.category,
            existing.id,
            workout.userId,
          ],
        );
        return existing.id;
      }

      return await createWorkout(workout);
    } catch (e) {
      print('Error in createOrUpdateByFingerprint: $e');
      return null;
    }
  }

  // Update workout
  Future<bool> updateWorkout(Workout workout) async {
    try {
      await db.execute(
        'UPDATE ${DatabaseConfig.workoutsTable} '
        'SET name = ?, description = ?, duration = ?, difficulty = ?, image_url = ?, category = ? '
        'WHERE id = ?',
        [
          workout.name,
          workout.description,
          workout.duration,
          workout.difficulty,
          workout.imageUrl,
          workout.category,
          workout.id,
        ],
      );
      return true;
    } catch (e) {
      print('Error updating workout: $e');
      return false;
    }
  }

  // Delete workout by ID
  Future<bool> deleteWorkout(int id) async {
    try {
      await db.execute(
        'DELETE FROM ${DatabaseConfig.workoutsTable} WHERE id = ?',
        [id],
      );
      return true;
    } catch (e) {
      print('Error deleting workout: $e');
      return false;
    }
  }

  // Delete workout for specific user (ownership-safe)
  Future<bool> deleteWorkoutForUser(int id, int userId) async {
    try {
      await db.execute(
        'DELETE FROM ${DatabaseConfig.workoutsTable} WHERE id = ? AND user_id = ?',
        [id, userId],
      );
      return true;
    } catch (e) {
      print('Error deleting workout for user: $e');
      return false;
    }
  }
}