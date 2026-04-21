import 'package:mysql1/mysql1.dart';
import 'database_config.dart';

class Database {
  static final Database _instance = Database._internal();
  MySqlConnection? _connection;

  factory Database() {
    return _instance;
  }

  Database._internal();

  Future<MySqlConnection> getConnection() async {
    _connection ??= await MySqlConnection.connect(
      ConnectionSettings(
        host: DatabaseConfig.host,
        port: DatabaseConfig.port,
        user: DatabaseConfig.user,
        password: DatabaseConfig.password,
        db: DatabaseConfig.database,
      ),
    );
    return _connection!;
  }

  Future<void> closeConnection() async {
    final conn = _connection;
    if (conn != null) {
      await conn.close();
      _connection = null;
    }
  }

  Future<List<List<dynamic>>> query(String sql, [List<dynamic>? params]) async {
    final conn = await getConnection();
    final results = await conn.query(sql, params);
    return results.map((row) => List<dynamic>.from(row.fields.values)).toList();
  }

  Future<List<Map<String, dynamic>>> queryMap(String sql, [List<dynamic>? params]) async {
    final conn = await getConnection();
    final results = await conn.query(sql, params);
    return results.map((row) => Map<String, dynamic>.from(row.fields)).toList();
  }

  Future<Results> execute(String sql, [List<dynamic>? params]) async {
    final conn = await getConnection();
    return await conn.query(sql, params);
  }

  Future<int> getLastInsertId() async {
    try {
      final conn = await getConnection();
      final results = await conn.query('SELECT LAST_INSERT_ID() as id');
      if (results.isEmpty) return 0;
      final id = results.first.fields['id'];
      if (id == null) return 0;
      return (id as num).toInt();
    } catch (_) {
      return 0;
    }
  }

  static Future<bool> testConnection() async {
    try {
      final conn = await MySqlConnection.connect(
        ConnectionSettings(
          host: DatabaseConfig.host,
          port: DatabaseConfig.port,
          user: DatabaseConfig.user,
          password: DatabaseConfig.password,
          db: DatabaseConfig.database,
        ),
      );
      await conn.close();
      return true;
    } catch (e) {
      print('Database connection error: $e');
      return false;
    }
  }

  static Future<void> migrate() async {
    final db = Database();
    final conn = await db.getConnection();
    print('🔄 Running database migrations...');

    // Users additions
    await _addColumnIfNotExists(conn, 'users', 'daily_calorie_target', 'INT NOT NULL DEFAULT 2000');
    await _addColumnIfNotExists(conn, 'users', 'auth_token', 'VARCHAR(255) DEFAULT NULL');

    // Meals table
    await conn.query('''
      CREATE TABLE IF NOT EXISTS meals (
        id INT AUTO_INCREMENT PRIMARY KEY,
        user_id INT NOT NULL,
        name VARCHAR(150) NOT NULL,
        meal_type VARCHAR(50) NOT NULL DEFAULT 'meal',
        calories INT NOT NULL DEFAULT 0,
        protein DECIMAL(8,2) NOT NULL DEFAULT 0,
        carbs DECIMAL(8,2) NOT NULL DEFAULT 0,
        fat DECIMAL(8,2) NOT NULL DEFAULT 0,
        notes TEXT DEFAULT '',
        consumed_at DATETIME NOT NULL,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Workouts table
    await conn.query('''
      CREATE TABLE IF NOT EXISTS workouts (
        id INT AUTO_INCREMENT PRIMARY KEY,
        user_id INT NOT NULL,
        name VARCHAR(150) NOT NULL,
        description TEXT DEFAULT '',
        duration INT NOT NULL DEFAULT 0,
        difficulty INT NOT NULL DEFAULT 1,
        image_url TEXT DEFAULT NULL,
        category VARCHAR(100) NOT NULL DEFAULT 'General',
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
        updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
      )
    ''');

    // Workout sessions table
    await conn.query('''
      CREATE TABLE IF NOT EXISTS workout_sessions (
        id INT AUTO_INCREMENT PRIMARY KEY,
        user_id INT NOT NULL,
        workout_id INT NULL,
        workout_name VARCHAR(150) NOT NULL,
        start_time DATETIME NOT NULL,
        end_time DATETIME NULL,
        duration_seconds INT NOT NULL DEFAULT 0,
        calories_burned INT NOT NULL DEFAULT 0,
        completed TINYINT(1) NOT NULL DEFAULT 0,
        notes TEXT NULL,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Helpful indexes
    await _addIndexIfNotExists(conn, 'meals', 'idx_meals_user_consumed', 'user_id, consumed_at');
    await _addIndexIfNotExists(conn, 'workouts', 'idx_workouts_user_created', 'user_id, created_at');
    await _addIndexIfNotExists(conn, 'workout_sessions', 'idx_sessions_user_created', 'user_id, created_at');
    await _addIndexIfNotExists(conn, 'workout_sessions', 'idx_sessions_user_start', 'user_id, start_time');

    print('✅ Database migrations complete');
  }

  static Future<void> _addColumnIfNotExists(
    MySqlConnection conn,
    String table,
    String column,
    String definition,
  ) async {
    try {
      final results = await conn.query(
        'SELECT COUNT(*) as cnt FROM INFORMATION_SCHEMA.COLUMNS '
        'WHERE TABLE_SCHEMA = ? AND TABLE_NAME = ? AND COLUMN_NAME = ?',
        [DatabaseConfig.database, table, column],
      );
      final count = (results.first.fields.values.first as num).toInt();
      if (count == 0) {
        await conn.query('ALTER TABLE `$table` ADD COLUMN `$column` $definition');
        print('  ➕ Added column $table.$column');
      }
    } catch (e) {
      print('  ⚠️ Could not add column $table.$column: $e');
    }
  }

  static Future<void> _addIndexIfNotExists(
    MySqlConnection conn,
    String table,
    String indexName,
    String columnsCsv,
  ) async {
    try {
      final results = await conn.query(
        'SELECT COUNT(*) as cnt FROM INFORMATION_SCHEMA.STATISTICS '
        'WHERE TABLE_SCHEMA = ? AND TABLE_NAME = ? AND INDEX_NAME = ?',
        [DatabaseConfig.database, table, indexName],
      );
      final count = (results.first.fields.values.first as num).toInt();
      if (count == 0) {
        await conn.query('CREATE INDEX `$indexName` ON `$table` ($columnsCsv)');
        print('  ➕ Added index $table.$indexName');
      }
    } catch (e) {
      print('  ⚠️ Could not add index $table.$indexName: $e');
    }
  }
}