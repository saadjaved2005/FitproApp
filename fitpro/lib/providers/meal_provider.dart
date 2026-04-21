import 'package:flutter/material.dart';
import '../models/meal_model.dart';
import '../services/storage_service.dart';
import '../services/api_client.dart';
import '../services/user_sync_service.dart';
import '../utils/logger.dart';

class MealProvider extends ChangeNotifier {
  final Logger _logger = Logger();

  List<MealModel> _meals = [];
  bool _isLoading = false;
  String _lastLoadedToken = '';
  Set<String>? _activeSessionFilter;

  List<MealModel> get meals => _meals;
  List<MealModel> get recentMeals => _meals;
  bool get isLoading => _isLoading;

  int get totalMeals => _meals.length;

  int get todayMealCount {
    final today = DateTime.now();
    return _meals.where((meal) {
      final mealDate = meal.consumedAt;
      return mealDate.year == today.year &&
          mealDate.month == today.month &&
          mealDate.day == today.day;
    }).length;
  }

  int get todayCalories {
    final today = DateTime.now();
    return _meals.where((meal) {
      final mealDate = meal.consumedAt;
      return mealDate.year == today.year &&
          mealDate.month == today.month &&
          mealDate.day == today.day;
    }).fold<int>(0, (sum, meal) => sum + meal.calories);
  }

  Future<void> initialize() async {
    _logger.info('Initializing MealProvider');
    final userId = StorageService.getCurrentUserId();
    if (userId.isNotEmpty) {
      await syncUserData(userId);
    } else {
      await loadMeals();
    }
  }

  Future<void> syncUserData(String userId) async {
    try {
      _logger.info('🔄 MealProvider.syncUserData for userId=$userId');
      await UserSyncService.syncUserData(
        userId,
        syncMeals: true,
        syncWorkouts: false,
      );
      await loadMeals(
        sessionIds: _activeSessionFilter == null ? null : _activeSessionFilter!.toList(),
      );
    } catch (e) {
      _logger.error('syncUserData error', e);
    }
  }

  Future<void> loadMeals({List<String>? sessionIds}) async {
    if (_isLoading) return;

    try {
      _isLoading = true;
      notifyListeners();

      if (sessionIds == null) {
        _activeSessionFilter = null;
      } else {
        _activeSessionFilter = sessionIds
            .map((id) => id.trim())
            .where((id) => id.isNotEmpty)
            .toSet();
      }

      final filterIds = _activeSessionFilter;
      final currentToken = StorageService.getAuthToken();
      final userId = StorageService.getCurrentUserId();

      if (currentToken != _lastLoadedToken && _lastLoadedToken.isNotEmpty) {
        _meals.clear();
      }
      _lastLoadedToken = currentToken;

      final cachedMeals = _loadMealsFromCache();
      _meals = _filterBySessionIds(_mergeMeals(const [], cachedMeals), filterIds);

      if (currentToken.isNotEmpty) {
        try {
          final response = await ApiClient.get(
            '/api/meals',
            queryParameters: {
              if (userId.isNotEmpty) 'user_id': userId,
              if (filterIds != null && filterIds.isNotEmpty)
                'session_ids': filterIds.join(','),
            },
          );

          if (response['success'] == true) {
            final mealsJson = List<dynamic>.from(response['data'] as List? ?? const []);
            final backendMeals = mealsJson
                .map((json) {
                  try {
                    return MealModel.fromJson(Map<String, dynamic>.from(json as Map));
                  } catch (e) {
                    _logger.error('Error parsing meal from backend', e);
                    return null;
                  }
                })
                .whereType<MealModel>()
                .toList();

            final merged = _mergeMeals(cachedMeals, backendMeals);
            _meals = _filterBySessionIds(merged, filterIds);
            await _saveMealsToStorage();
          }
        } catch (e) {
          _logger.warning('Failed to fetch meals from backend: $e');
        }
      }

      _meals.sort((a, b) => b.consumedAt.compareTo(a.consumedAt));
    } catch (e) {
      _logger.error('Load meals error', e);
      _meals = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addMeal(MealModel meal) async {
    try {
      _meals = _mergeMeals(_meals, [meal]);
      await _saveMealsToStorage();

      await _syncMealToBackend(meal);

      final userId = StorageService.getCurrentUserId();
      if (userId.isNotEmpty) {
        await syncUserData(userId);
      }

      _meals.sort((a, b) => b.consumedAt.compareTo(a.consumedAt));
      notifyListeners();
      return true;
    } catch (e) {
      _logger.error('Add meal error', e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteMeal(String mealId) async {
    try {
      final initialLength = _meals.length;
      _meals.removeWhere((meal) => meal.id == mealId);

      if (_meals.length == initialLength) return false;

      await _saveMealsToStorage();
      await _deleteMealFromBackend(mealId);

      final userId = StorageService.getCurrentUserId();
      if (userId.isNotEmpty) {
        await syncUserData(userId);
      }

      notifyListeners();
      return true;
    } catch (e) {
      _logger.error('Delete meal error', e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateMeal(MealModel updatedMeal) async {
    try {
      final index = _meals.indexWhere((meal) => meal.id == updatedMeal.id);
      if (index < 0) return false;

      _meals[index] = updatedMeal;
      _meals = _mergeMeals(_meals, const []);
      await _saveMealsToStorage();
      await _syncMealToBackend(updatedMeal);

      final userId = StorageService.getCurrentUserId();
      if (userId.isNotEmpty) {
        await syncUserData(userId);
      }

      notifyListeners();
      return true;
    } catch (e) {
      _logger.error('Update meal error', e);
      notifyListeners();
      return false;
    }
  }

  Future<void> _syncMealToBackend(MealModel meal) async {
    try {
      await ApiClient.post(
        '/api/meals',
        body: {
          'id': meal.id,
          'session_id': meal.sessionId,
          'name': meal.name,
          'meal_type': meal.mealType,
          'calories': meal.calories,
          'protein': meal.protein,
          'carbs': meal.carbs,
          'fat': meal.fat,
          'notes': meal.notes,
          'consumed_at': meal.consumedAt.toIso8601String(),
        },
      );
    } catch (e) {
      _logger.error('Failed to sync meal to backend', e);
    }
  }

  Future<void> _deleteMealFromBackend(String mealId) async {
    try {
      await ApiClient.delete('/api/meals/$mealId');
    } catch (e) {
      _logger.error('Failed to delete meal from backend', e);
    }
  }

  Future<void> _saveMealsToStorage() async {
    final mealsJson = _meals.map((meal) => meal.toJson()).toList();
    await StorageService.setMeals(mealsJson);
  }

  List<MealModel> _loadMealsFromCache() {
    final mealsJson = StorageService.getMeals() ?? [];
    return mealsJson
        .map((jsonString) {
          try {
            return MealModel.fromJson(jsonString);
          } catch (_) {
            return null;
          }
        })
        .whereType<MealModel>()
        .toList();
  }

  List<MealModel> _mergeMeals(List<MealModel> primary, List<MealModel> secondary) {
    final merged = <String, MealModel>{};

    String makeKey(MealModel meal) {
      final normalizedId = meal.id.trim();
      if (normalizedId.isNotEmpty) return 'id:$normalizedId';
      final name = meal.name.trim().toLowerCase();
      final type = meal.mealType.trim().toLowerCase();
      final consumed = meal.consumedAt.toIso8601String();
      final calories = meal.calories;
      return 'fp:$name|$type|$consumed|$calories';
    }

    for (final meal in primary) {
      merged[makeKey(meal)] = meal;
    }
    for (final meal in secondary) {
      merged[makeKey(meal)] = meal;
    }

    final result = merged.values.toList()
      ..sort((a, b) => b.consumedAt.compareTo(a.consumedAt));
    return result;
  }

  List<MealModel> _filterBySessionIds(List<MealModel> source, Set<String>? sessionIds) {
    if (sessionIds == null || sessionIds.isEmpty) return source;
    return source.where((meal) {
      final sessionId = meal.sessionId?.trim();
      return sessionId != null && sessionId.isNotEmpty && sessionIds.contains(sessionId);
    }).toList();
  }

  List<MealModel> getMealsByDate(DateTime date) {
    return _meals.where((meal) {
      final mealDate = meal.consumedAt;
      return mealDate.year == date.year &&
          mealDate.month == date.month &&
          mealDate.day == date.day;
    }).toList();
  }

  List<MealModel> getMealsByType(String type) {
    return _meals
        .where((meal) => meal.mealType.toLowerCase() == type.toLowerCase())
        .toList();
  }

  Map<String, int> getDailyStats(DateTime date) {
    final dayMeals = getMealsByDate(date);
    return {
      'meals': dayMeals.length,
      'calories': dayMeals.fold<int>(0, (sum, meal) => sum + meal.calories),
      'protein': dayMeals.fold<int>(0, (sum, meal) => sum + meal.protein.toInt()),
      'carbs': dayMeals.fold<int>(0, (sum, meal) => sum + meal.carbs.toInt()),
      'fat': dayMeals.fold<int>(0, (sum, meal) => sum + meal.fat.toInt()),
    };
  }

  Future<void> clearAll() async {
    try {
      _meals.clear();
      await StorageService.clearMeals();
      notifyListeners();
    } catch (e) {
      _logger.error('Clear all error', e);
    }
  }

  @override
  void dispose() {
    super.dispose();
  }
}