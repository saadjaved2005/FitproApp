import '../database.dart';
import '../database_config.dart';
import '../models/workout_session.dart';

class WorkoutSessionRepository {
  final Database db = Database();

  // Get all sessions
  Future<List<WorkoutSession>> getAllSessions() async {
    try {
      final results = await db.queryMap(
        'SELECT * FROM ${DatabaseConfig.workoutSessionsTable} ORDER BY created_at DESC',
      );
      return results.map((row) => WorkoutSession.fromMap(row)).toList();
    } catch (e) {
      print('Error getting sessions: $e');
      return [];
    }
  }

  // Get sessions by user
  Future<List<WorkoutSession>> getSessionsByUser(int userId) async {
    try {
      final results = await db.queryMap(
        'SELECT * FROM ${DatabaseConfig.workoutSessionsTable} '
        'WHERE user_id = ? ORDER BY created_at DESC',
        [userId],
      );

      final sessions = <WorkoutSession>[];
      for (final row in results) {
        try {
          sessions.add(WorkoutSession.fromMap(row));
        } catch (e) {
          print('Error parsing session row: $e');
        }
      }
      return sessions;
    } catch (e) {
      print('Error getting sessions by user: $e');
      return [];
    }
  }

  // Get session by ID
  Future<WorkoutSession?> getSessionById(int id) async {
    try {
      final results = await db.queryMap(
        'SELECT * FROM ${DatabaseConfig.workoutSessionsTable} WHERE id = ?',
        [id],
      );
      if (results.isEmpty) return null;
      return WorkoutSession.fromMap(results.first);
    } catch (e) {
      print('Error getting session: $e');
      return null;
    }
  }

  // Create session
  Future<int?> createSession(WorkoutSession session) async {
    try {
      await db.execute(
        'INSERT INTO ${DatabaseConfig.workoutSessionsTable} '
        '(user_id, workout_id, workout_name, start_time, end_time, duration_seconds, calories_burned, completed, notes) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          session.userId,
          session.workoutId,
          session.workoutName,
          session.startTime.toIso8601String(),
          session.endTime?.toIso8601String(),
          session.durationSeconds,
          session.caloriesBurned,
          session.completed ? 1 : 0,
          session.notes,
        ],
      );

      return await db.getLastInsertId();
    } catch (e) {
      print('Error creating session: $e');
      return null;
    }
  }

  // Find duplicate session for same user by fingerprint
  Future<WorkoutSession?> findDuplicateForUser({
    required int userId,
    required String workoutName,
    required DateTime startTime,
    required int durationSeconds,
  }) async {
    try {
      final results = await db.queryMap(
        'SELECT * FROM ${DatabaseConfig.workoutSessionsTable} '
        'WHERE user_id = ? '
        'AND LOWER(TRIM(workout_name)) = LOWER(TRIM(?)) '
        'AND start_time = ? '
        'AND duration_seconds = ? '
        'ORDER BY id DESC LIMIT 1',
        [
          userId,
          workoutName,
          startTime.toIso8601String(),
          durationSeconds,
        ],
      );

      if (results.isEmpty) return null;
      return WorkoutSession.fromMap(results.first);
    } catch (e) {
      print('Error finding duplicate session: $e');
      return null;
    }
  }

  // Upsert-like create/update for sync flows
  Future<int?> createOrUpdateByFingerprint(WorkoutSession session) async {
    try {
      final existing = await findDuplicateForUser(
        userId: session.userId,
        workoutName: session.workoutName,
        startTime: session.startTime,
        durationSeconds: session.durationSeconds,
      );

      if (existing != null && existing.id != null) {
        await db.execute(
          'UPDATE ${DatabaseConfig.workoutSessionsTable} '
          'SET end_time = ?, calories_burned = ?, completed = ?, notes = ?, workout_id = ? '
          'WHERE id = ?',
          [
            session.endTime?.toIso8601String(),
            session.caloriesBurned,
            session.completed ? 1 : 0,
            session.notes,
            session.workoutId,
            existing.id,
          ],
        );
        return existing.id;
      }

      return await createSession(session);
    } catch (e) {
      print('Error in createOrUpdateByFingerprint(session): $e');
      return null;
    }
  }

  // Update session
  Future<bool> updateSession(WorkoutSession session) async {
    try {
      await db.execute(
        'UPDATE ${DatabaseConfig.workoutSessionsTable} '
        'SET workout_id = ?, workout_name = ?, start_time = ?, end_time = ?, duration_seconds = ?, calories_burned = ?, completed = ?, notes = ? '
        'WHERE id = ?',
        [
          session.workoutId,
          session.workoutName,
          session.startTime.toIso8601String(),
          session.endTime?.toIso8601String(),
          session.durationSeconds,
          session.caloriesBurned,
          session.completed ? 1 : 0,
          session.notes,
          session.id,
        ],
      );
      return true;
    } catch (e) {
      print('Error updating session: $e');
      return false;
    }
  }

  // Delete session
  Future<bool> deleteSession(int id) async {
    try {
      await db.execute(
        'DELETE FROM ${DatabaseConfig.workoutSessionsTable} WHERE id = ?',
        [id],
      );
      return true;
    } catch (e) {
      print('Error deleting session: $e');
      return false;
    }
  }

  // Get user statistics
  Future<Map<String, dynamic>> getUserStats(int userId) async {
    try {
      final completedResult = await db.query(
        'SELECT COUNT(*) FROM ${DatabaseConfig.workoutSessionsTable} '
        'WHERE user_id = ? AND completed = 1',
        [userId],
      );

      final caloriesResult = await db.query(
        'SELECT COALESCE(SUM(calories_burned), 0) FROM ${DatabaseConfig.workoutSessionsTable} '
        'WHERE user_id = ? AND completed = 1',
        [userId],
      );

      final timeResult = await db.query(
        'SELECT COALESCE(SUM(duration_seconds), 0) FROM ${DatabaseConfig.workoutSessionsTable} '
        'WHERE user_id = ? AND completed = 1',
        [userId],
      );

      return {
        'completed_workouts': (completedResult.first[0] as num?)?.toInt() ?? 0,
        'total_calories': (caloriesResult.first[0] as num?)?.toInt() ?? 0,
        'total_seconds': (timeResult.first[0] as num?)?.toInt() ?? 0,
      };
    } catch (e) {
      print('Error getting stats: $e');
      return {
        'completed_workouts': 0,
        'total_calories': 0,
        'total_seconds': 0,
      };
    }
  }
}