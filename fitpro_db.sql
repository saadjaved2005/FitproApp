-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Apr 19, 2026 at 06:18 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `fitpro_db`
--

-- --------------------------------------------------------

--
-- Table structure for table `achievements`
--

CREATE TABLE `achievements` (
  `id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `icon` varchar(100) DEFAULT NULL,
  `requirement_type` varchar(100) DEFAULT NULL,
  `requirement_value` int(11) DEFAULT 0,
  `points` int(11) DEFAULT 100,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `achievements`
--

INSERT INTO `achievements` (`id`, `title`, `description`, `icon`, `requirement_type`, `requirement_value`, `points`, `created_at`) VALUES
(1, 'First Step', 'Complete your first workout', '­ƒÜÇ', 'workouts_completed', 1, 100, '2026-04-12 20:51:36'),
(2, 'Week Warrior', 'Complete 7 workouts in a week', 'ÔÜí', 'workouts_weekly', 7, 500, '2026-04-12 20:51:36'),
(3, 'Fire Streak', 'Maintain a 7-day workout streak', '­ƒöÑ', 'streak_days', 7, 1000, '2026-04-12 20:51:36'),
(4, 'Calorie Crusher', 'Burn 5000 calories', '­ƒÆ¬', 'calories_burned', 5000, 750, '2026-04-12 20:51:36'),
(5, 'Consistency King', 'Complete 30 workouts', '­ƒææ', 'workouts_completed', 30, 2000, '2026-04-12 20:51:36');

-- --------------------------------------------------------

--
-- Table structure for table `exercises`
--

CREATE TABLE `exercises` (
  `id` int(11) NOT NULL,
  `workout_id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `sets` int(11) DEFAULT 3,
  `reps` int(11) DEFAULT 12,
  `rest_seconds` int(11) DEFAULT 30,
  `instructions` text DEFAULT NULL,
  `image_url` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `exercises`
--

INSERT INTO `exercises` (`id`, `workout_id`, `name`, `sets`, `reps`, `rest_seconds`, `instructions`, `image_url`, `created_at`) VALUES
(1, 1, 'Push Ups', 3, 12, 30, 'Keep body straight, lower until chest touches ground', NULL, '2026-04-12 20:51:36'),
(2, 1, 'Bench Press', 4, 8, 60, 'Push barbell up with controlled movement', NULL, '2026-04-12 20:51:36'),
(3, 2, 'Pull Ups', 3, 10, 45, 'Grip bar, pull body up until chin over bar', NULL, '2026-04-12 20:51:36'),
(4, 2, 'Rows', 4, 12, 30, 'Pull weight towards chest with control', NULL, '2026-04-12 20:51:36'),
(5, 3, 'Squats', 3, 15, 45, 'Lower body with weight on heels', NULL, '2026-04-12 20:51:36'),
(6, 3, 'Deadlifts', 3, 5, 90, 'Lift weight from ground maintaining straight back', NULL, '2026-04-12 20:51:36'),
(7, 4, 'Lunges', 3, 12, 30, 'Step forward, lower back knee to ground', NULL, '2026-04-12 20:51:36'),
(8, 4, 'Leg Press', 4, 10, 45, 'Push platform away with legs', NULL, '2026-04-12 20:51:36');

-- --------------------------------------------------------

--
-- Table structure for table `meals`
--

CREATE TABLE `meals` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `meal_type` varchar(100) DEFAULT NULL,
  `calories` int(11) DEFAULT 0,
  `protein` decimal(8,2) DEFAULT 0.00,
  `carbs` decimal(8,2) DEFAULT 0.00,
  `fat` decimal(8,2) DEFAULT 0.00,
  `notes` text DEFAULT NULL,
  `consumed_at` datetime NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `meals`
--

INSERT INTO `meals` (`id`, `user_id`, `name`, `meal_type`, `calories`, `protein`, `carbs`, `fat`, `notes`, `consumed_at`, `created_at`) VALUES
(1, 1, 'egg', 'Breakfast', 123, 0.00, 0.00, 0.00, '', '2026-04-13 02:12:32', '2026-04-12 21:12:32'),
(2, 1, 'yougurt', 'Snack', 24, 4.00, 4.00, 5.00, '', '2026-04-13 02:20:23', '2026-04-12 21:20:23'),
(3, 1, 'corn', 'Snack', 20, 2.00, 4.00, 0.00, '', '2026-04-13 02:37:18', '2026-04-12 21:37:18'),
(4, 1, 'chicken bbq', 'Lunch', 500, 34.00, 55.00, 43.00, 'dnasjkdasd', '2026-04-13 02:38:56', '2026-04-12 21:38:56'),
(5, 4, 'mutton', 'Dinner', 2400, 56.00, 44.00, 65.00, 'dfghjkl', '2026-04-13 14:58:09', '2026-04-13 09:58:10'),
(6, 5, 'karahi', 'Dinner', 1200, 54.00, 55.00, 56.00, '', '2026-04-13 16:12:11', '2026-04-13 11:12:11'),
(7, 4, 'nihari', 'Lunch', 1000, 0.00, 0.00, 0.00, '', '2026-04-13 16:39:12', '2026-04-13 11:39:12'),
(8, 4, 'mutton karahi', 'Dinner', 1500, 45.00, 44.00, 44.00, '', '2026-04-15 19:52:20', '2026-04-15 14:52:21'),
(9, 4, 'EGG', 'Breakfast', 222, 0.00, 0.00, 0.00, '', '2026-04-15 20:03:28', '2026-04-15 15:03:28'),
(10, 4, 'yougurt', 'Snack', 22, 2.00, 2.00, 2.00, '', '2026-04-15 20:13:53', '2026-04-15 15:13:53'),
(11, 4, 'biryani', 'Lunch', 400, 0.00, 0.00, 0.00, '', '2026-04-16 01:25:09', '2026-04-15 20:25:09'),
(12, 4, 'paratha', 'Breakfast', 250, 0.00, 0.00, 0.00, '', '2026-04-16 01:25:25', '2026-04-15 20:25:25'),
(13, 4, 'Bbq', 'Dinner', 1500, 50.00, 90.00, 79.00, '', '2026-04-19 17:54:09', '2026-04-19 12:54:33'),
(14, 4, 'snacks', 'Breakfast', 22, 0.00, 0.00, 0.00, '', '2026-04-19 18:19:27', '2026-04-19 13:19:27'),
(15, 4, 'salad', 'Lunch', 250, 0.00, 0.00, 0.00, '', '2026-04-19 18:35:34', '2026-04-19 13:35:34'),
(16, 4, 'aloo', 'Snack', 350, 0.00, 0.00, 0.00, '', '2026-04-19 18:44:10', '2026-04-19 13:44:10');

-- --------------------------------------------------------

--
-- Table structure for table `notifications`
--

CREATE TABLE `notifications` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `body` text NOT NULL,
  `type` varchar(50) DEFAULT NULL,
  `read_status` tinyint(1) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `password` varchar(255) NOT NULL,
  `weight` double DEFAULT 0,
  `height` double DEFAULT 0,
  `age` int(11) DEFAULT 0,
  `fitness_goal` varchar(100) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `daily_calorie_target` int(11) NOT NULL DEFAULT 2000,
  `auth_token` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `name`, `email`, `password`, `weight`, `height`, `age`, `fitness_goal`, `created_at`, `updated_at`, `daily_calorie_target`, `auth_token`) VALUES
(1, 'Demo User', 'demo@fitpro.com', 'demo_password', 75, 180, 25, 'Build Muscle', '2026-04-12 20:51:36', '2026-04-12 20:51:36', 2000, NULL),
(2, 'Test User', 'test@fitpro.com', 'test_password', 70, 175, 30, 'Weight Loss', '2026-04-12 20:51:36', '2026-04-12 20:51:36', 2000, NULL),
(3, 'Guest User', 'guest@fitpro.com', 'guest_password', 80, 185, 28, 'Maintain Fitness', '2026-04-12 20:51:36', '2026-04-12 20:51:36', 2000, NULL),
(4, 'saad', 'saad@mail.com', '123456', 0, 0, 0, '', '2026-04-12 20:59:18', '2026-04-12 20:59:18', 2000, NULL),
(5, 'ahsan arif', 'ahsan@mail.com', '123456', 0, 0, 0, '', '2026-04-12 21:13:15', '2026-04-12 21:13:15', 2000, NULL),
(6, 'User 20260419200920', 'user20260419200920@example.com', 'test123', 0, 0, 0, '', '2026-04-19 15:09:23', '2026-04-19 15:09:23', 2000, NULL),
(7, 'User 20260419201005', 'user20260419201005@example.com', 'test123', 0, 0, 0, '', '2026-04-19 15:10:06', '2026-04-19 15:10:06', 2000, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `user_achievements`
--

CREATE TABLE `user_achievements` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `achievement_id` int(11) NOT NULL,
  `unlocked_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `workouts`
--

CREATE TABLE `workouts` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `duration` int(11) NOT NULL,
  `difficulty` int(11) DEFAULT 1,
  `image_url` varchar(255) DEFAULT NULL,
  `category` varchar(100) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `workouts`
--

INSERT INTO `workouts` (`id`, `user_id`, `name`, `description`, `duration`, `difficulty`, `image_url`, `category`, `created_at`, `updated_at`) VALUES
(1, 1, 'Chest Workout', 'Build chest strength and mass', 45, 2, NULL, 'Strength', '2026-04-12 20:51:36', '2026-04-12 20:51:36'),
(2, 1, 'Back Workout', 'Strengthen your back muscles', 50, 3, NULL, 'Strength', '2026-04-12 20:51:36', '2026-04-12 20:51:36'),
(3, 1, 'Full Body', 'Complete body workout', 60, 1, NULL, 'Cardio', '2026-04-12 20:51:36', '2026-04-12 20:51:36'),
(4, 1, 'Leg Day', 'Focus on lower body strength', 55, 2, NULL, 'Strength', '2026-04-12 20:51:36', '2026-04-12 20:51:36'),
(5, 1, 'Cardio Blast', 'High intensity cardio training', 30, 3, NULL, 'Cardio', '2026-04-12 20:51:36', '2026-04-12 20:51:36'),
(12, 5, 'biceps', 'fgddjsk', 33, 4, '', 'General', '2026-04-13 11:11:36', '2026-04-13 11:11:36'),
(39, 4, 'upper back', 'build a upper back', 30, 2, '', 'General', '2026-04-19 15:38:38', '2026-04-19 15:38:38'),
(40, 4, 'upper back', 'build a upper back', 30, 2, '', 'General', '2026-04-19 15:39:56', '2026-04-19 15:39:56');

-- --------------------------------------------------------

--
-- Table structure for table `workout_sessions`
--

CREATE TABLE `workout_sessions` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `workout_id` int(11) DEFAULT NULL,
  `workout_name` varchar(255) DEFAULT NULL,
  `start_time` datetime NOT NULL,
  `end_time` datetime DEFAULT NULL,
  `duration_seconds` int(11) DEFAULT 0,
  `calories_burned` int(11) DEFAULT 0,
  `completed` tinyint(1) DEFAULT 0,
  `notes` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `workout_sessions`
--

INSERT INTO `workout_sessions` (`id`, `user_id`, `workout_id`, `workout_name`, `start_time`, `end_time`, `duration_seconds`, `calories_burned`, `completed`, `notes`, `created_at`) VALUES
(23, 4, NULL, 'hamstrings', '2026-04-13 15:42:53', '2026-04-13 15:42:53', 1980, 6, 1, NULL, '2026-04-13 10:42:56'),
(24, 5, NULL, 'biceps', '2026-04-13 16:12:35', '2026-04-13 16:12:35', 1980, 10, 1, NULL, '2026-04-13 11:12:36'),
(25, 5, NULL, 'biceps', '2026-04-13 16:12:35', '2026-04-13 16:12:35', 1980, 10, 1, NULL, '2026-04-13 11:12:37'),
(26, 4, NULL, 'shoulder blaster', '2026-04-13 16:37:04', '2026-04-13 16:37:04', 2700, 46, 1, NULL, '2026-04-13 11:37:04'),
(27, 4, NULL, 'shoulder blaster', '2026-04-13 16:37:04', '2026-04-13 16:37:04', 2700, 46, 1, NULL, '2026-04-13 11:37:04'),
(28, 4, NULL, 'shoulder blaster', '2026-04-13 16:37:14', '2026-04-13 16:37:14', 2700, 4, 1, NULL, '2026-04-13 11:37:14'),
(29, 4, NULL, 'shoulder blaster', '2026-04-13 16:37:14', '2026-04-13 16:37:14', 2700, 4, 1, NULL, '2026-04-13 11:37:15'),
(30, 4, NULL, 'chest', '2026-04-15 19:53:10', '2026-04-15 19:53:10', 1800, 26, 1, NULL, '2026-04-15 14:53:10'),
(31, 4, NULL, 'chest', '2026-04-15 19:53:10', '2026-04-15 19:53:10', 1800, 26, 1, NULL, '2026-04-15 14:53:11'),
(32, 4, NULL, 'chest', '2026-04-15 19:53:59', '2026-04-15 19:53:59', 1800, 14, 1, NULL, '2026-04-15 14:53:59'),
(33, 4, NULL, 'chest', '2026-04-15 19:53:59', '2026-04-15 19:53:59', 1800, 14, 1, NULL, '2026-04-15 14:54:00'),
(34, 4, NULL, 'squats', '2026-04-15 20:02:55', '2026-04-15 20:02:55', 1980, 24, 1, NULL, '2026-04-15 15:02:55'),
(35, 4, NULL, 'squats', '2026-04-15 20:02:55', '2026-04-15 20:02:55', 1980, 24, 1, NULL, '2026-04-15 15:02:56'),
(36, 4, NULL, 'chest', '2026-04-15 20:06:27', '2026-04-15 20:06:27', 2400, 16, 1, NULL, '2026-04-15 15:06:27'),
(37, 4, NULL, 'chest', '2026-04-15 20:06:27', '2026-04-15 20:06:27', 2400, 16, 1, NULL, '2026-04-15 15:06:28'),
(38, 4, NULL, 'shoulder', '2026-04-15 20:09:33', '2026-04-15 20:09:33', 1800, 58, 1, NULL, '2026-04-15 15:09:33'),
(39, 4, NULL, 'shoulder', '2026-04-15 20:09:33', '2026-04-15 20:09:33', 1800, 58, 1, NULL, '2026-04-15 15:09:33'),
(40, 4, NULL, 'shrugs', '2026-04-15 20:12:30', '2026-04-15 20:12:30', 2400, 18, 1, NULL, '2026-04-15 15:12:30'),
(41, 4, NULL, 'shrugs', '2026-04-15 20:12:30', '2026-04-15 20:12:30', 2400, 18, 1, NULL, '2026-04-15 15:12:31'),
(42, 4, NULL, 'biceps', '2026-04-15 20:23:02', '2026-04-15 20:23:02', 2640, 10, 1, NULL, '2026-04-15 15:23:02'),
(43, 4, NULL, 'biceps', '2026-04-15 20:23:02', '2026-04-15 20:23:02', 2640, 10, 1, NULL, '2026-04-15 15:23:03'),
(44, 4, NULL, 'traps', '2026-04-16 21:55:05', '2026-04-16 21:55:05', 1380, 6, 1, NULL, '2026-04-16 16:55:05'),
(45, 4, NULL, 'traps', '2026-04-16 21:55:05', '2026-04-16 21:55:05', 1380, 6, 1, NULL, '2026-04-16 16:55:06'),
(46, 4, NULL, 'triceps', '2026-04-19 20:40:13', '2026-04-19 20:40:13', 1200, 0, 1, NULL, '2026-04-19 15:40:13'),
(47, 4, NULL, 'triceps', '2026-04-19 20:40:13', '2026-04-19 20:40:13', 1200, 0, 1, NULL, '2026-04-19 15:40:14');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `achievements`
--
ALTER TABLE `achievements`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_requirement_type` (`requirement_type`);

--
-- Indexes for table `exercises`
--
ALTER TABLE `exercises`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_workout_id` (`workout_id`);

--
-- Indexes for table `meals`
--
ALTER TABLE `meals`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_user_id` (`user_id`),
  ADD KEY `idx_consumed_at` (`consumed_at`);

--
-- Indexes for table `notifications`
--
ALTER TABLE `notifications`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_user_id` (`user_id`),
  ADD KEY `idx_read_status` (`read_status`),
  ADD KEY `idx_created_at` (`created_at`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD KEY `idx_email` (`email`),
  ADD KEY `idx_created_at` (`created_at`);

--
-- Indexes for table `user_achievements`
--
ALTER TABLE `user_achievements`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_user_achievement` (`user_id`,`achievement_id`),
  ADD KEY `idx_user_id` (`user_id`),
  ADD KEY `idx_achievement_id` (`achievement_id`);

--
-- Indexes for table `workouts`
--
ALTER TABLE `workouts`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_user_id` (`user_id`),
  ADD KEY `idx_category` (`category`),
  ADD KEY `idx_difficulty` (`difficulty`);

--
-- Indexes for table `workout_sessions`
--
ALTER TABLE `workout_sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `workout_id` (`workout_id`),
  ADD KEY `idx_user_id` (`user_id`),
  ADD KEY `idx_created_at` (`created_at`),
  ADD KEY `idx_completed` (`completed`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `achievements`
--
ALTER TABLE `achievements`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `exercises`
--
ALTER TABLE `exercises`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `meals`
--
ALTER TABLE `meals`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- AUTO_INCREMENT for table `notifications`
--
ALTER TABLE `notifications`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `user_achievements`
--
ALTER TABLE `user_achievements`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `workouts`
--
ALTER TABLE `workouts`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=42;

--
-- AUTO_INCREMENT for table `workout_sessions`
--
ALTER TABLE `workout_sessions`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=48;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `exercises`
--
ALTER TABLE `exercises`
  ADD CONSTRAINT `exercises_ibfk_1` FOREIGN KEY (`workout_id`) REFERENCES `workouts` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `meals`
--
ALTER TABLE `meals`
  ADD CONSTRAINT `meals_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `notifications`
--
ALTER TABLE `notifications`
  ADD CONSTRAINT `notifications_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `user_achievements`
--
ALTER TABLE `user_achievements`
  ADD CONSTRAINT `user_achievements_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `user_achievements_ibfk_2` FOREIGN KEY (`achievement_id`) REFERENCES `achievements` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `workouts`
--
ALTER TABLE `workouts`
  ADD CONSTRAINT `workouts_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `workout_sessions`
--
ALTER TABLE `workout_sessions`
  ADD CONSTRAINT `workout_sessions_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `workout_sessions_ibfk_2` FOREIGN KEY (`workout_id`) REFERENCES `workouts` (`id`) ON DELETE SET NULL;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
