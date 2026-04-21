import '../database.dart';
import '../database_config.dart';
import '../models/exercise.dart';

class ExerciseRepository {
  final Database db = Database();

  // Get all exercises
  Future<List<Exercise>> getAllExercises() async {
    try {
      final results = await db.queryMap(
        'SELECT * FROM ${DatabaseConfig.exercisesTable}',
      );
      return results.map((row) => Exercise.fromMap(row)).toList();
    } catch (e) {
      print('Error getting exercises: $e');
      return [];
    }
  }

  // Get exercises by workout
  Future<List<Exercise>> getExercisesByWorkout(int workoutId) async {
    try {
      final results = await db.queryMap(
        'SELECT * FROM ${DatabaseConfig.exercisesTable} WHERE workout_id = ?',
        [workoutId],
      );
      return results.map((row) => Exercise.fromMap(row)).toList();
    } catch (e) {
      print('Error getting exercises: $e');
      return [];
    }
  }

  // Get exercise by ID
  Future<Exercise?> getExerciseById(int id) async {
    try {
      final results = await db.queryMap(
        'SELECT * FROM ${DatabaseConfig.exercisesTable} WHERE id = ?',
        [id],
      );
      if (results.isEmpty) return null;
      return Exercise.fromMap(results.first);
    } catch (e) {
      print('Error getting exercise: $e');
      return null;
    }
  }

  // Create exercise
  Future<int?> createExercise(Exercise exercise) async {
    try {
      await db.execute(
        'INSERT INTO ${DatabaseConfig.exercisesTable} '
        '(workout_id, name, sets, reps, rest_seconds, instructions, image_url) '
        'VALUES (?, ?, ?, ?, ?, ?, ?)',
        [
          exercise.workoutId,
          exercise.name,
          exercise.sets,
          exercise.reps,
          exercise.restSeconds,
          exercise.instructions,
          exercise.imageUrl,
        ],
      );
      return await db.getLastInsertId();
    } catch (e) {
      print('Error creating exercise: $e');
      return null;
    }
  }

  // Update exercise
  Future<bool> updateExercise(Exercise exercise) async {
    try {
      await db.execute(
        'UPDATE ${DatabaseConfig.exercisesTable} '
        'SET name = ?, sets = ?, reps = ?, rest_seconds = ?, instructions = ?, image_url = ? '
        'WHERE id = ?',
        [
          exercise.name,
          exercise.sets,
          exercise.reps,
          exercise.restSeconds,
          exercise.instructions,
          exercise.imageUrl,
          exercise.id,
        ],
      );
      return true;
    } catch (e) {
      print('Error updating exercise: $e');
      return false;
    }
  }

  // Delete exercise
  Future<bool> deleteExercise(int id) async {
    try {
      await db.execute(
        'DELETE FROM ${DatabaseConfig.exercisesTable} WHERE id = ?',
        [id],
      );
      return true;
    } catch (e) {
      print('Error deleting exercise: $e');
      return false;
    }
  }
}