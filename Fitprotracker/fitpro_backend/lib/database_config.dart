class DatabaseConfig {
  static const String host = 'localhost';
  static const int port = 3306;
  static const String user = 'root';
  static const String password = '1234';
  static const String database = 'fitpro_db';

  // Table names
  static const String usersTable = 'users';
  static const String workoutsTable = 'workouts';
  static const String exercisesTable = 'exercises';
  static const String workoutSessionsTable = 'workout_sessions';
  static const String achievementsTable = 'achievements';
  static const String userAchievementsTable = 'user_achievements';
  static const String notificationsTable = 'notifications';
  static const String mealsTable = 'meals';
}