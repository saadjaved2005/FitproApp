import '../config/app_config.dart';

class NetworkConstants {
  static const int connectionTimeout = 30;
  static const int receiveTimeout = 30;
  static const int maxRetries = 3;
  static const Duration cacheDuration = Duration(hours: 1);
  static const Duration syncInterval = Duration(minutes: 5);
}

class ErrorMessages {
  static const String networkError =
      'Network error. Please check your connection.';
  static const String serverError = 'Server error. Please try again later.';
  static const String unauthorizedError =
      'Unauthorized. Please login again.';
  static const String validationError =
      'Invalid input. Please check your data.';
  static const String unknownError = 'An unknown error occurred.';
}

class AppConstants {
  // App
  static const String appName = 'Fitpro';
  static const String appVersion = '1.0.0';

  // API Endpoints (Update with your backend)
  static String get baseUrl => AppConfig.apiBaseUrl;
  static String get loginEndpoint => '$baseUrl/auth/login';
  static String get signupEndpoint => '$baseUrl/auth/signup';
  static String get workoutsEndpoint => '$baseUrl/workouts';

  // Timings
  static const Duration splashDuration = Duration(seconds: 3);
  static const int defaultRestTime = 30;
  static const int calorieTarget = 2000;

  // Sample Workouts
  static const List<Map<String, dynamic>> sampleWorkouts = [
    {
      'id': '1',
      'name': 'Chest Workout',
      'description': 'Build chest muscle strength',
      'duration': 45,
      'difficulty': 2,
      'imageUrl': 'assets/images/chest.png',
      'exercises': ['Push Ups', 'Bench Press', 'Dips'],
    },
    {
      'id': '2',
      'name': 'Full Body Workout',
      'description': 'Complete body training',
      'duration': 60,
      'difficulty': 3,
      'imageUrl': 'assets/images/fullbody.png',
      'exercises': ['Squats', 'Deadlifts', 'Push Ups'],
    },
    {
      'id': '3',
      'name': 'Beginner Workout',
      'description': 'Perfect for beginners',
      'duration': 30,
      'difficulty': 1,
      'imageUrl': 'assets/images/beginner.png',
      'exercises': ['Walking', 'Jumping Jacks', 'Stretching'],
    },
    {
      'id': '4',
      'name': 'Fat Loss Workout',
      'description': 'High intensity cardio',
      'duration': 30,
      'difficulty': 3,
      'imageUrl': 'assets/images/fatloss.png',
      'exercises': ['Burpees', 'Mountain Climbers', 'High Knees'],
    },
  ];

  // Sample Exercises
  static const List<Map<String, dynamic>> sampleExercises = [
    {
      'id': '1',
      'name': 'Push Ups',
      'sets': 3,
      'reps': 12,
      'rest_seconds': 30,
      'instructions': 'Keep your body straight, lower yourself, then push up',
      'imageUrl': 'assets/images/pushups.png',
    },
    {
      'id': '2',
      'name': 'Squats',
      'sets': 3,
      'reps': 15,
      'rest_seconds': 30,
      'instructions': 'Bend your knees and lower your body',
      'imageUrl': 'assets/images/squats.png',
    },
  ];
}
