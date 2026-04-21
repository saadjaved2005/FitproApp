CREATE DATABASE IF NOT EXISTS fitpro_db;
USE fitpro_db;

CREATE TABLE IF NOT EXISTS users (
  id VARCHAR(36) PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  email VARCHAR(190) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  weight DECIMAL(6,2) NOT NULL DEFAULT 0,
  height DECIMAL(6,2) NOT NULL DEFAULT 0,
  age INT NOT NULL DEFAULT 0,
  fitness_goal VARCHAR(150) NOT NULL DEFAULT '',
  daily_calorie_target INT NOT NULL DEFAULT 2000,
  auth_token VARCHAR(128) DEFAULT NULL,
  created_at DATETIME NOT NULL,
  updated_at DATETIME NOT NULL
);

CREATE TABLE IF NOT EXISTS workouts (
  id VARCHAR(36) PRIMARY KEY,
  user_id VARCHAR(36) NOT NULL,
  name VARCHAR(150) NOT NULL,
  description TEXT NOT NULL,
  duration INT NOT NULL DEFAULT 0,
  difficulty INT NOT NULL DEFAULT 1,
  image_url VARCHAR(255) NOT NULL DEFAULT '',
  exercises_json LONGTEXT NOT NULL,
  created_at DATETIME NOT NULL,
  updated_at DATETIME NOT NULL,
  CONSTRAINT fk_workouts_user
    FOREIGN KEY (user_id) REFERENCES users(id)
    ON DELETE CASCADE,
  INDEX idx_workouts_user_id (user_id)
);

CREATE TABLE IF NOT EXISTS workout_sessions (
  id VARCHAR(36) PRIMARY KEY,
  user_id VARCHAR(36) NOT NULL,
  workout_id VARCHAR(36) NOT NULL,
  workout_name VARCHAR(150) NOT NULL,
  start_time DATETIME NOT NULL,
  end_time DATETIME NULL,
  duration_seconds INT NOT NULL DEFAULT 0,
  calories_burned INT NOT NULL DEFAULT 0,
  completed TINYINT(1) NOT NULL DEFAULT 0,
  exercise_sets_json LONGTEXT NOT NULL,
  created_at DATETIME NOT NULL,
  CONSTRAINT fk_workout_sessions_user
    FOREIGN KEY (user_id) REFERENCES users(id)
    ON DELETE CASCADE,
  INDEX idx_workout_sessions_user_id (user_id),
  INDEX idx_workout_sessions_start_time (start_time)
);

CREATE TABLE IF NOT EXISTS meals (
  id VARCHAR(36) PRIMARY KEY,
  user_id VARCHAR(36) NOT NULL,
  session_id VARCHAR(36) NULL,
  name VARCHAR(150) NOT NULL,
  meal_type VARCHAR(50) NOT NULL DEFAULT 'meal',
  calories INT NOT NULL DEFAULT 0,
  protein DECIMAL(8,2) NOT NULL DEFAULT 0,
  carbs DECIMAL(8,2) NOT NULL DEFAULT 0,
  fat DECIMAL(8,2) NOT NULL DEFAULT 0,
  notes TEXT NOT NULL,
  consumed_at DATETIME NOT NULL,
  created_at DATETIME NOT NULL,
  CONSTRAINT fk_meals_user
    FOREIGN KEY (user_id) REFERENCES users(id)
    ON DELETE CASCADE,
  INDEX idx_meals_user_id (user_id),
  INDEX idx_meals_session_id (session_id),
  INDEX idx_meals_consumed_at (consumed_at)
);
