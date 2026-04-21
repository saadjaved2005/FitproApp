import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ============ Singleton Pattern ============
  static StorageService? _instance;

  static StorageService getInstance() {
    _instance ??= StorageService._internal();
    return _instance!;
  }

  StorageService._internal();

  // ============ Generic Methods ============
  Future<bool> setString(String key, String value) =>
      _prefs.setString(key, value);

  String? getString(String key) => _prefs.getString(key);

  Future<bool> setStringList(String key, List<String> value) =>
      _prefs.setStringList(key, value);

  List<String>? getStringList(String key) => _prefs.getStringList(key);

  // ============ Authentication ============
  static Future<bool> setAuthToken(String token) =>
      _prefs.setString('auth_token', token);

  static String getAuthToken() => _prefs.getString('auth_token') ?? '';

  static Future<bool> setUserData(String userData) =>
      _prefs.setString('user_data', userData);

  static String? getUserData() => _prefs.getString('user_data');

    static String getCurrentUserId() {
        try {
            final userData = getUserData();
            if (userData == null || userData.trim().isEmpty) {
                return '';
            }

            final decoded = jsonDecode(userData);
            if (decoded is Map<String, dynamic>) {
                return decoded['id']?.toString() ?? '';
            }
            if (decoded is Map) {
                return decoded['id']?.toString() ?? '';
            }
            return '';
        } catch (_) {
            return '';
        }
    }

  static Future<bool> setUserLoggedIn(bool value) =>
      _prefs.setBool('user_logged_in', value);

  static bool getUserLoggedIn() => _prefs.getBool('user_logged_in') ?? false;

  // ============ User Profile ============
  static Future<bool> setUserName(String name) =>
      _prefs.setString('user_name', name);

  static String getUserName() => _prefs.getString('user_name') ?? 'User';

  static Future<bool> setUserEmail(String email) =>
      _prefs.setString('user_email', email);

  static String getUserEmail() => _prefs.getString('user_email') ?? '';

  static Future<bool> setUserWeight(double weight) =>
      _prefs.setDouble('user_weight', weight);

  static double getUserWeight() => _prefs.getDouble('user_weight') ?? 0.0;

  static Future<bool> setUserAge(int age) =>
      _prefs.setInt('user_age', age);

  static int getUserAge() => _prefs.getInt('user_age') ?? 0;

  static Future<bool> setUserHeight(double height) =>
      _prefs.setDouble('user_height', height);

  static double getUserHeight() => _prefs.getDouble('user_height') ?? 0.0;

  static Future<bool> setUserGoal(String goal) =>
      _prefs.setString('user_goal', goal);

  static String getUserGoal() => _prefs.getString('user_goal') ?? '';

  // ============ Settings ============
  static Future<bool> setDarkMode(bool value) =>
      _prefs.setBool('dark_mode', value);

  static bool getDarkMode() => _prefs.getBool('dark_mode') ?? false;

  static bool hasDarkModePreference() => _prefs.containsKey('dark_mode');

  static Future<bool> setNotificationsEnabled(bool value) =>
      _prefs.setBool('notifications_enabled', value);

  static bool getNotificationsEnabled() =>
      _prefs.getBool('notifications_enabled') ?? true;

  // ============ Fitness Data ============
  static Future<bool> setCompletedWorkouts(int count) =>
      _prefs.setInt('completed_workouts', count);

  static int getCompletedWorkouts() =>
      _prefs.getInt('completed_workouts') ?? 0;

  static Future<bool> setStreak(int days) =>
      _prefs.setInt('streak_days', days);

  static int getStreak() => _prefs.getInt('streak_days') ?? 0;

  static Future<bool> setLastWorkoutDate(String date) =>
      _prefs.setString('last_workout_date', date);

  static String getLastWorkoutDate() =>
      _prefs.getString('last_workout_date') ?? '';

  static Future<bool> setTotalCalories(int calories) =>
      _prefs.setInt('total_calories', calories);

  static int getTotalCalories() => _prefs.getInt('total_calories') ?? 0;

  static Future<bool> setDailyCalorieGoal(int goal) =>
      _prefs.setInt('daily_calorie_goal', goal);

  static int getDailyCalorieGoal() =>
      _prefs.getInt('daily_calorie_goal') ?? 2000;

  static Future<bool> setMonthlyWorkoutGoal(int goal) =>
      _prefs.setInt('monthly_workout_goal', goal);

  static int getMonthlyWorkoutGoal() =>
      _prefs.getInt('monthly_workout_goal') ?? 20;

  // ============ MEALS (NEW) ============
  static const String _mealsKeyBase = 'saved_meals';

  /// Get user-specific meals key based on auth token
  static String _getMealsKey() {
    final token = getAuthToken();
    if (token.isEmpty) {
      return _mealsKeyBase; // Use base key if no token
    }
    final suffix = token.length > 20 ? token.substring(0, 20) : token;
    return '${_mealsKeyBase}_$suffix';
  }

  static Future<bool> setMeals(List<String> meals) =>
      _prefs.setStringList(_getMealsKey(), meals);

  static List<String>? getMeals() => _prefs.getStringList(_getMealsKey());

  static Future<bool> clearMeals() => _prefs.remove(_getMealsKey());

  /// Clear all meal keys (for cleanup on logout)
  static Future<bool> clearAllMeals() async {
    try {
      final allKeys = _prefs.getKeys();
      for (final key in allKeys) {
        if (key.contains('saved_meals')) {
          await _prefs.remove(key);
        }
      }
      return true;
    } catch (e) {
      print('❌ Error clearing all meals: $e');
      return false;
    }
  }

  // ============ App Preferences ============
  static Future<bool> setFirstLaunch(bool value) =>
      _prefs.setBool('first_launch', value);

  static bool getFirstLaunch() => _prefs.getBool('first_launch') ?? true;

  static Future<bool> setAppTheme(String theme) =>
      _prefs.setString('app_theme', theme);

  static String getAppTheme() => _prefs.getString('app_theme') ?? 'system';

  static bool hasAppThemePreference() => _prefs.containsKey('app_theme');

  static Future<bool> setLanguage(String language) =>
      _prefs.setString('language', language);

  static String getLanguage() => _prefs.getString('language') ?? 'en';

  // ============ Clear Data ============
  static Future<bool> clearAuthData() async {
    await _prefs.remove('auth_token');
    await _prefs.remove('user_data');
    await _prefs.remove('user_logged_in');
    // Clear all user-specific meal and workout data
    await clearAllMeals();
    return true;
  }

  static Future<bool> clearAll() => _prefs.clear();
}