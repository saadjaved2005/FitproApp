import '../database.dart';
import '../database_config.dart';
import '../models/user.dart';

class UserRepository {
  final Database db = Database();

  // Get all users
  Future<List<User>> getAllUsers() async {
    try {
      final results = await db.queryMap(
        'SELECT * FROM ${DatabaseConfig.usersTable}',
      );
      return results.map((row) => User.fromNamedMap(row)).toList();
    } catch (e) {
      print('Error getting users: $e');
      return [];
    }
  }

  // Get user by ID
  Future<User?> getUserById(int id) async {
    try {
      final results = await db.queryMap(
        'SELECT * FROM ${DatabaseConfig.usersTable} WHERE id = ?',
        [id],
      );
      if (results.isEmpty) return null;
      return User.fromNamedMap(results.first);
    } catch (e) {
      print('Error getting user by id: $e');
      return null;
    }
  }

  // Get user by email
  Future<User?> getUserByEmail(String email) async {
    try {
      final results = await db.queryMap(
        'SELECT * FROM ${DatabaseConfig.usersTable} WHERE email = ?',
        [email],
      );
      if (results.isEmpty) return null;
      return User.fromNamedMap(results.first);
    } catch (e) {
      print('Error getting user by email: $e');
      return null;
    }
  }

  // Get user by auth token
  Future<User?> getUserByToken(String token) async {
    try {
      final results = await db.queryMap(
        'SELECT * FROM ${DatabaseConfig.usersTable} WHERE auth_token = ?',
        [token],
      );
      if (results.isEmpty) return null;
      return User.fromNamedMap(results.first);
    } catch (e) {
      print('Error getting user by token: $e');
      return null;
    }
  }

  // Create user
  Future<int?> createUser(User user) async {
    try {
      final results = await db.execute(
        'INSERT INTO ${DatabaseConfig.usersTable} '
        '(name, email, password, weight, height, age, fitness_goal, daily_calorie_target, auth_token) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          user.name,
          user.email,
          user.password,
          user.weight,
          user.height,
          user.age,
          user.fitnessGoal,
          user.dailyCalorieTarget,
          user.authToken,
        ],
      );
      final insertId = results.insertId;
      print('✅ User created with insertId: $insertId');
      return insertId;
    } catch (e) {
      print('Error creating user: $e');
      return null;
    }
  }

  // Update user profile (no password change)
  Future<bool> updateUser(User user) async {
    try {
      await db.execute(
        'UPDATE ${DatabaseConfig.usersTable} '
        'SET name = ?, email = ?, weight = ?, height = ?, age = ?, fitness_goal = ?, daily_calorie_target = ? '
        'WHERE id = ?',
        [
          user.name,
          user.email,
          user.weight,
          user.height,
          user.age,
          user.fitnessGoal,
          user.dailyCalorieTarget,
          user.id,
        ],
      );
      return true;
    } catch (e) {
      print('Error updating user: $e');
      return false;
    }
  }

  // Update auth token for a user
  Future<bool> updateAuthToken(int userId, String token) async {
    try {
      await db.execute(
        'UPDATE ${DatabaseConfig.usersTable} SET auth_token = ? WHERE id = ?',
        [token, userId],
      );
      return true;
    } catch (e) {
      print('Error updating auth token: $e');
      return false;
    }
  }

  // Clear auth token (logout)
  Future<bool> clearAuthToken(int userId) async {
    try {
      await db.execute(
        'UPDATE ${DatabaseConfig.usersTable} SET auth_token = NULL WHERE id = ?',
        [userId],
      );
      return true;
    } catch (e) {
      print('Error clearing auth token: $e');
      return false;
    }
  }

  // Delete user
  Future<bool> deleteUser(int id) async {
    try {
      await db.execute(
        'DELETE FROM ${DatabaseConfig.usersTable} WHERE id = ?',
        [id],
      );
      return true;
    } catch (e) {
      print('Error deleting user: $e');
      return false;
    }
  }
}