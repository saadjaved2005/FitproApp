import '../database.dart';
import '../database_config.dart';
import '../models/achievement.dart';

class AchievementRepository {
  final Database db = Database();

  // Get all achievements
  Future<List<Achievement>> getAllAchievements() async {
    try {
      final results = await db.queryMap(
        'SELECT * FROM ${DatabaseConfig.achievementsTable} ORDER BY points DESC',
      );
      return results.map((row) => Achievement.fromMap(row)).toList();
    } catch (e) {
      print('Error getting achievements: $e');
      return [];
    }
  }

  // Get user achievements
  Future<List<Achievement>> getUserAchievements(int userId) async {
    try {
      final results = await db.queryMap(
        'SELECT a.* FROM ${DatabaseConfig.achievementsTable} a '
        'INNER JOIN ${DatabaseConfig.userAchievementsTable} ua ON a.id = ua.achievement_id '
        'WHERE ua.user_id = ? ORDER BY ua.unlocked_at DESC',
        [userId],
      );
      return results.map((row) => Achievement.fromMap(row)).toList();
    } catch (e) {
      print('Error getting user achievements: $e');
      return [];
    }
  }

  // Unlock achievement
  Future<bool> unlockAchievement(int userId, int achievementId) async {
    try {
      await db.execute(
        'INSERT INTO ${DatabaseConfig.userAchievementsTable} (user_id, achievement_id) '
        'VALUES (?, ?)',
        [userId, achievementId],
      );
      return true;
    } catch (e) {
      print('Error unlocking achievement: $e');
      return false;
    }
  }

  // Check if achievement is unlocked
  Future<bool> isAchievementUnlocked(int userId, int achievementId) async {
    try {
      final results = await db.query(
        'SELECT id FROM ${DatabaseConfig.userAchievementsTable} WHERE user_id = ? AND achievement_id = ?',
        [userId, achievementId],
      );
      return results.isNotEmpty;
    } catch (e) {
      print('Error checking achievement: $e');
      return false;
    }
  }

  // Create achievement
  Future<int?> createAchievement(Achievement achievement) async {
    try {
      await db.execute(
        'INSERT INTO ${DatabaseConfig.achievementsTable} '
        '(title, description, icon, requirement_type, requirement_value, points) '
        'VALUES (?, ?, ?, ?, ?, ?)',
        [
          achievement.title,
          achievement.description,
          achievement.icon,
          achievement.requirementType,
          achievement.requirementValue,
          achievement.points,
        ],
      );
      return await db.getLastInsertId();
    } catch (e) {
      print('Error creating achievement: $e');
      return null;
    }
  }
}