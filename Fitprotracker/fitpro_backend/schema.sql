-- Create database if it doesn't exist
CREATE DATABASE IF NOT EXISTS fitpro_db;
USE fitpro_db;

-- Drop existing tables (if any)
DROP TABLE IF EXISTS user_achievements;
DROP TABLE IF EXISTS notifications;
DROP TABLE IF EXISTS workout_sessions;
DROP TABLE IF EXISTS meals;
DROP TABLE IF EXISTS exercises;
DROP TABLE IF EXISTS achievements;
DROP TABLE IF EXISTS workouts;
DROP TABLE IF EXISTS users;

-- Users Table (CREATE FIRST - Parent table)
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    weight DOUBLE DEFAULT 0,
    height DOUBLE DEFAULT 0,
    age INT DEFAULT 0,
    fitness_goal VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_email (email),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Insert Sample Users
INSERT INTO users (name, email, password, weight, height, age, fitness_goal) VALUES
('Demo User', 'demo@fitpro.com', 'demo_password', 75, 180, 25, 'Build Muscle'),
('Test User', 'test@fitpro.com', 'test_password', 70, 175, 30, 'Weight Loss'),
('Guest User', 'guest@fitpro.com', 'guest_password', 80, 185, 28, 'Maintain Fitness');

-- Workouts Table (CREATE SECOND - Child of users)
CREATE TABLE workouts (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    duration INT NOT NULL,
    difficulty INT DEFAULT 1,
    image_url VARCHAR(255),
    category VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_category (category),
    INDEX idx_difficulty (difficulty)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Achievements Table (CREATE THIRD - Parent table)
CREATE TABLE achievements (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    icon VARCHAR(100),
    requirement_type VARCHAR(100),
    requirement_value INT DEFAULT 0,
    points INT DEFAULT 100,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_requirement_type (requirement_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Exercises Table (CREATE FOURTH - Child of workouts)
CREATE TABLE exercises (
    id INT AUTO_INCREMENT PRIMARY KEY,
    workout_id INT NOT NULL,
    name VARCHAR(255) NOT NULL,
    sets INT DEFAULT 3,
    reps INT DEFAULT 12,
    rest_seconds INT DEFAULT 30,
    instructions TEXT,
    image_url VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (workout_id) REFERENCES workouts(id) ON DELETE CASCADE,
    INDEX idx_workout_id (workout_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Meals Table (Child of users)
CREATE TABLE meals (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    name VARCHAR(255) NOT NULL,
    meal_type VARCHAR(100),
    calories INT DEFAULT 0,
    protein DECIMAL(8,2) DEFAULT 0,
    carbs DECIMAL(8,2) DEFAULT 0,
    fat DECIMAL(8,2) DEFAULT 0,
    notes TEXT,
    consumed_at DATETIME NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_consumed_at (consumed_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Workout Sessions Table (CREATE FIFTH - Child of users and workouts)
CREATE TABLE workout_sessions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    workout_id INT,
    workout_name VARCHAR(255),
    start_time DATETIME NOT NULL,
    end_time DATETIME,
    duration_seconds INT DEFAULT 0,
    calories_burned INT DEFAULT 0,
    completed BOOLEAN DEFAULT FALSE,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (workout_id) REFERENCES workouts(id) ON DELETE SET NULL,
    INDEX idx_user_id (user_id),
    INDEX idx_created_at (created_at),
    INDEX idx_completed (completed)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- User Achievements Table (CREATE SIXTH - Child of users and achievements)
CREATE TABLE user_achievements (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    achievement_id INT NOT NULL,
    unlocked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (achievement_id) REFERENCES achievements(id) ON DELETE CASCADE,
    UNIQUE KEY unique_user_achievement (user_id, achievement_id),
    INDEX idx_user_id (user_id),
    INDEX idx_achievement_id (achievement_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Notifications Table (CREATE SEVENTH - Child of users)
CREATE TABLE notifications (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    title VARCHAR(255) NOT NULL,
    body TEXT NOT NULL,
    type VARCHAR(50),
    read_status BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_read_status (read_status),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Insert Sample Workouts
INSERT INTO workouts (user_id, name, description, duration, difficulty, category) VALUES
(1, 'Chest Workout', 'Build chest strength and mass', 45, 2, 'Strength'),
(1, 'Back Workout', 'Strengthen your back muscles', 50, 3, 'Strength'),
(1, 'Full Body', 'Complete body workout', 60, 1, 'Cardio'),
(1, 'Leg Day', 'Focus on lower body strength', 55, 2, 'Strength'),
(1, 'Cardio Blast', 'High intensity cardio training', 30, 3, 'Cardio');

-- Insert Sample Exercises
INSERT INTO exercises (workout_id, name, sets, reps, rest_seconds, instructions) VALUES
(1, 'Push Ups', 3, 12, 30, 'Keep body straight, lower until chest touches ground'),
(1, 'Bench Press', 4, 8, 60, 'Push barbell up with controlled movement'),
(2, 'Pull Ups', 3, 10, 45, 'Grip bar, pull body up until chin over bar'),
(2, 'Rows', 4, 12, 30, 'Pull weight towards chest with control'),
(3, 'Squats', 3, 15, 45, 'Lower body with weight on heels'),
(3, 'Deadlifts', 3, 5, 90, 'Lift weight from ground maintaining straight back'),
(4, 'Lunges', 3, 12, 30, 'Step forward, lower back knee to ground'),
(4, 'Leg Press', 4, 10, 45, 'Push platform away with legs');

-- Insert Sample Achievements
INSERT INTO achievements (title, description, icon, requirement_type, requirement_value, points) VALUES
('First Step', 'Complete your first workout', '🚀', 'workouts_completed', 1, 100),
('Week Warrior', 'Complete 7 workouts in a week', '⚡', 'workouts_weekly', 7, 500),
('Fire Streak', 'Maintain a 7-day workout streak', '🔥', 'streak_days', 7, 1000),
('Calorie Crusher', 'Burn 5000 calories', '💪', 'calories_burned', 5000, 750),
('Consistency King', 'Complete 30 workouts', '👑', 'workouts_completed', 30, 2000);


-- workouts.json file
-- This is a sample definition of workouts data
