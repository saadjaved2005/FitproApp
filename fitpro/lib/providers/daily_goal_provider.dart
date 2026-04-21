import 'package:flutter/material.dart';
import '../services/storage_services.dart';
import '../utils/constants.dart';

class DailyGoalProvider extends ChangeNotifier {
  int _calorieGoal = 2000; // Initialize with default value
  bool _isInitialized = false;

  // Getters
  int get calorieGoal => _calorieGoal;
  bool get isInitialized => _isInitialized;

  // Initialize the provider
  Future<void> initialize() async {
    try {
      _calorieGoal = StorageService.getDailyCalorieGoal();
      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Error initializing DailyGoalProvider: $e');
      _calorieGoal = AppConstants.calorieTarget;
      _isInitialized = true;
      notifyListeners();
    }
  }

  // Update calorie goal
  Future<void> setCalorieGoal(int newGoal) async {
    if (newGoal <= 0) {
      debugPrint('Invalid calorie goal: $newGoal');
      return;
    }

    try {
      await StorageService.setDailyCalorieGoal(newGoal);
      _calorieGoal = newGoal;
      notifyListeners();
      debugPrint('✅ Calorie goal updated to: $newGoal');
    } catch (e) {
      debugPrint('Error updating calorie goal: $e');
    }
  }

  // Reset to default
  Future<void> resetToDefault() async {
    await setCalorieGoal(AppConstants.calorieTarget);
  }
}
