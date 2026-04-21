import 'package:flutter/foundation.dart';
import '../config/api_config.dart';

class AppConstantsValidation {
  static void validateAll() {
    if (kDebugMode) {
      debugPrint('Validating app constants...');
      _validateStrings();
      _validateNumbers();
      _validateLists();
      debugPrint('All constants validated successfully!');
    }
  }

  static void _validateStrings() {
    assert(appName.isNotEmpty, 'appName cannot be empty');
    assert(baseUrl.isNotEmpty, 'baseUrl cannot be empty');
    assert(baseUrl.startsWith('http'), 'baseUrl must be valid URL');
  }

  static void _validateNumbers() {
    assert(splashDurationSeconds > 0, 'splashDurationSeconds must be positive');
    assert(defaultRestTime > 0, 'defaultRestTime must be positive');
    assert(calorieTarget > 0, 'calorieTarget must be positive');
  }

  static void _validateLists() {
    assert(
      sampleWorkouts.isNotEmpty,
      'sampleWorkouts cannot be empty',
    );
    assert(
      sampleExercises.isNotEmpty,
      'sampleExercises cannot be empty',
    );
  }

  // Sample constants for validation
  static const String appName = 'Fitpro';
  static String get baseUrl => ApiConfig.baseUrl;
  static const int splashDurationSeconds = 3;
  static const int defaultRestTime = 30;
  static const int calorieTarget = 2000;
  static const List<Map<String, dynamic>> sampleWorkouts = [];
  static const List<Map<String, dynamic>> sampleExercises = [];
}
