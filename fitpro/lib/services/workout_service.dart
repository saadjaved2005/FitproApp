import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/workout_model.dart';
import '../models/workout_session_model.dart';
import '../utils/constants.dart';
import 'api_client.dart';
import 'storage_service.dart';

class WorkoutService {
  static const String _workoutHistoryKey = 'workout_history';
  static const String _currentWorkoutKey = 'current_workout';
  static const String _savedWorkoutsKey = 'saved_workouts';
  static String _lastLoadedToken = '';

  static String _getUserSpecificKey(String baseKey, {String? tokenOverride}) {
    final token = tokenOverride ?? StorageService.getAuthToken();
    if (token.isEmpty) return baseKey;
    final suffix = token.length > 20 ? token.substring(0, 20) : token;
    return '${baseKey}_$suffix';
  }

  static Future<void> clearGuestData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final key in prefs.getKeys()) {
        if (key.contains('guest_token_')) {
          await prefs.remove(key);
        }
      }
    } catch (_) {}
  }

  static Future<void> _clearPreviousSessionCache(String previousToken) async {
    if (previousToken.trim().isEmpty) return;

    try {
      final prefs = await SharedPreferences.getInstance();

      final oldWorkoutsKey =
          _getUserSpecificKey(_savedWorkoutsKey, tokenOverride: previousToken);
      final oldHistoryKey =
          _getUserSpecificKey(_workoutHistoryKey, tokenOverride: previousToken);

      await prefs.remove(oldWorkoutsKey);
      await prefs.remove(oldHistoryKey);
      await prefs.remove(_savedWorkoutsKey);
      await prefs.remove(_workoutHistoryKey);
    } catch (_) {}
  }

  static Future<List<WorkoutModel>> getSavedWorkouts() async {
    final userId = StorageService.getCurrentUserId();
    final currentToken = StorageService.getAuthToken();

    if (_lastLoadedToken != currentToken) {
      final previous = _lastLoadedToken;
      _lastLoadedToken = currentToken;
      await _clearPreviousSessionCache(previous);
    }

    final isGuest = currentToken.startsWith('guest_token_');

    final cached = _dedupeWorkouts(await _getCachedWorkouts());

    if (_shouldUseRemoteApi) {
      try {
        final response = await ApiClient.get(
          '/api/workouts',
          queryParameters: userId.isEmpty ? null : {'user_id': userId},
        );

        if (response['success'] == true) {
          final workoutItems = List<dynamic>.from(response['data'] as List? ?? const []);
          final remote = _dedupeWorkouts(
            workoutItems
                .map((item) => WorkoutModel.fromJson(Map<String, dynamic>.from(item as Map)))
                .toList(),
          );

          final merged = _dedupeWorkouts([...cached, ...remote]);
          await _cacheWorkouts(merged);
          return merged;
        }
      } catch (_) {}
    }

    if (cached.isNotEmpty) return cached;

    if (isGuest) {
      return AppConstants.sampleWorkouts
          .map((workout) => WorkoutModel.fromJson(workout))
          .toList();
    }

    return [];
  }

  static Future<bool> saveWorkouts(List<WorkoutModel> workouts) async {
    try {
      final deduped = _dedupeWorkouts(workouts);
      await _cacheWorkouts(deduped);
    } catch (_) {
      return false;
    }

    if (_shouldUseRemoteApi) {
      try {
        final payload = workouts.map((w) {
          return {
            'id': w.id,
            'name': w.name,
            'description': w.description,
            'duration': w.duration,
            'difficulty': w.difficulty,
            'image_url': w.imageUrl,
            'category': 'General',
            'exercises': w.exercises,
          };
        }).toList();

        await ApiClient.post(
          '/api/workouts/sync',
          body: {'workouts': payload},
        );
      } catch (_) {}
    }

    final userId = StorageService.getCurrentUserId();
    if (userId.isNotEmpty) {
      await syncUserData(userId);
    }

    return true;
  }

  static Future<List<WorkoutSession>> getWorkoutHistory() async {
    final userId = StorageService.getCurrentUserId();
    final cached = _dedupeSessions(await _getCachedWorkoutHistory());

    if (_shouldUseRemoteApi) {
      try {
        final response = await ApiClient.get(
          '/api/workout-sessions',
          queryParameters: userId.isEmpty ? null : {'user_id': userId},
        );

        if (response['success'] == true) {
          final sessionItems = List<dynamic>.from(response['data'] as List? ?? const []);
          final remote = _dedupeSessions(
            sessionItems
                .map((item) => WorkoutSession.fromJson(Map<String, dynamic>.from(item as Map)))
                .toList(),
          );

          final merged = _dedupeSessions([...cached, ...remote])
            ..sort((a, b) => b.startTime.compareTo(a.startTime));

          await _cacheWorkoutHistory(merged);
          return merged;
        }
      } catch (_) {}
    }

    return cached;
  }

  static Future<bool> addWorkoutHistory(WorkoutSession session) async {
    try {
      final history = await _getCachedWorkoutHistory();
      await _cacheWorkoutHistory([...history, session]);
    } catch (_) {
      return false;
    }

    if (_shouldUseRemoteApi) {
      try {
        await ApiClient.post('/api/workout-sessions', body: session.toJson());
      } catch (_) {}
    }

    final userId = StorageService.getCurrentUserId();
    if (userId.isNotEmpty) {
      await syncUserData(userId);
    }

    return true;
  }

  static Future<void> syncUserData(String userId) async {
    if (userId.trim().isEmpty) return;

    try {
      final cachedWorkouts = await _getCachedWorkouts();
      final cachedSessions = await _getCachedWorkoutHistory();

      final workoutsResponse = await ApiClient.get(
        '/api/workouts',
        queryParameters: {'user_id': userId},
      );

      if (workoutsResponse['success'] == true) {
        final workoutsItems = List<dynamic>.from(workoutsResponse['data'] as List? ?? const []);
        final remoteWorkouts = _dedupeWorkouts(
          workoutsItems
              .map((item) => WorkoutModel.fromJson(Map<String, dynamic>.from(item as Map)))
              .toList(),
        );

        final mergedWorkouts = _dedupeWorkouts([...cachedWorkouts, ...remoteWorkouts]);
        await _cacheWorkouts(mergedWorkouts);
      }

      final sessionsResponse = await ApiClient.get(
        '/api/workout-sessions',
        queryParameters: {'user_id': userId},
      );

      if (sessionsResponse['success'] == true) {
        final sessionsItems = List<dynamic>.from(sessionsResponse['data'] as List? ?? const []);
        final remoteSessions = _dedupeSessions(
          sessionsItems
              .map((item) => WorkoutSession.fromJson(Map<String, dynamic>.from(item as Map)))
              .toList(),
        );

        final mergedSessions = _dedupeSessions([...cachedSessions, ...remoteSessions])
          ..sort((a, b) => b.startTime.compareTo(a.startTime));

        await _cacheWorkoutHistory(mergedSessions);
      }
    } catch (_) {}
  }

  static Future<WorkoutSession?> getCurrentWorkout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = prefs.getString(_currentWorkoutKey);
      if (json != null) {
        return WorkoutSession.fromJson(jsonDecode(json));
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  static Future<bool> saveCurrentWorkout(WorkoutSession session) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.setString(_currentWorkoutKey, jsonEncode(session.toJson()));
    } catch (_) {
      return false;
    }
  }

  static Future<bool> clearCurrentWorkout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.remove(_currentWorkoutKey);
    } catch (_) {
      return false;
    }
  }

  static Future<int> getTotalWorkoutsCompleted() async {
    try {
      final history = await getWorkoutHistory();
      return history.where((w) => w.completed).length;
    } catch (_) {
      return 0;
    }
  }

  static Future<int> getTotalCaloriesBurned() async {
    try {
      final history = await getWorkoutHistory();
      return history.fold<int>(0, (total, session) => total + session.caloriesBurned);
    } catch (_) {
      return 0;
    }
  }

  static Future<List<WorkoutSession>> getThisWeekWorkouts() async {
    try {
      final history = await getWorkoutHistory();
      final weekAgo = DateTime.now().subtract(const Duration(days: 7));
      return history.where((w) => w.startTime.isAfter(weekAgo) && w.completed).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<List<WorkoutSession>> getThisMonthWorkouts() async {
    try {
      final history = await getWorkoutHistory();
      final monthAgo = DateTime.now().subtract(const Duration(days: 30));
      return history.where((w) => w.startTime.isAfter(monthAgo) && w.completed).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<int> calculateStreak() async {
    try {
      final history = await getWorkoutHistory();
      if (history.isEmpty) return 0;

      final sortedHistory = history.where((w) => w.completed).toList()
        ..sort((a, b) => b.startTime.compareTo(a.startTime));

      int streak = 0;
      DateTime? lastDate;

      for (final session in sortedHistory) {
        final sessionDate = DateTime(
          session.startTime.year,
          session.startTime.month,
          session.startTime.day,
        );
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);

        if (lastDate == null) {
          if (sessionDate == today ||
              sessionDate == today.subtract(const Duration(days: 1))) {
            streak = 1;
            lastDate = sessionDate;
          } else {
            break;
          }
        } else {
          final expectedDate = lastDate.subtract(const Duration(days: 1));
          if (sessionDate == expectedDate) {
            streak++;
            lastDate = sessionDate;
          } else {
            break;
          }
        }
      }

      return streak;
    } catch (_) {
      return 0;
    }
  }

  static Future<List<WorkoutSession>> getTodayWorkouts() async {
    try {
      final history = await getWorkoutHistory();
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      return history
          .where((w) =>
              w.startTime.isAfter(startOfDay) &&
              w.startTime.isBefore(endOfDay) &&
              w.completed)
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<double> getAverageWorkoutDuration() async {
    try {
      final history = await getWorkoutHistory();
      if (history.isEmpty) return 0;

      final completedWorkouts = history.where((w) => w.completed).toList();
      if (completedWorkouts.isEmpty) return 0;

      final totalSeconds =
          completedWorkouts.fold<int>(0, (total, w) => total + w.durationSeconds);
      return totalSeconds / completedWorkouts.length / 60;
    } catch (_) {
      return 0;
    }
  }

  static bool get _shouldUseRemoteApi =>
      StorageService.getUserLoggedIn() &&
      StorageService.getAuthToken().isNotEmpty &&
      !StorageService.getAuthToken().startsWith('guest_token_');

  static Future<void> _cacheWorkouts(List<WorkoutModel> workouts) async {
    final prefs = await SharedPreferences.getInstance();
    final workoutsJson =
        _dedupeWorkouts(workouts).map((workout) => jsonEncode(workout.toJson())).toList();
    final cacheKey = _getUserSpecificKey(_savedWorkoutsKey);
    await prefs.setStringList(cacheKey, workoutsJson);
  }

  static Future<List<WorkoutModel>> _getCachedWorkouts() async {
    final prefs = await SharedPreferences.getInstance();
    final cacheKey = _getUserSpecificKey(_savedWorkoutsKey);
    final workoutsJson = prefs.getStringList(cacheKey) ?? [];
    return _dedupeWorkouts(
      workoutsJson
          .map((json) => WorkoutModel.fromJson(Map<String, dynamic>.from(jsonDecode(json) as Map)))
          .toList(),
    );
  }

  static Future<void> _cacheWorkoutHistory(List<WorkoutSession> sessions) async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson =
        _dedupeSessions(sessions).map((session) => jsonEncode(session.toJson())).toList();
    final cacheKey = _getUserSpecificKey(_workoutHistoryKey);
    await prefs.setStringList(cacheKey, historyJson);
  }

  static Future<List<WorkoutSession>> _getCachedWorkoutHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final cacheKey = _getUserSpecificKey(_workoutHistoryKey);
    final historyJson = prefs.getStringList(cacheKey) ?? [];
    return _dedupeSessions(
      historyJson
          .map((json) => WorkoutSession.fromJson(Map<String, dynamic>.from(jsonDecode(json) as Map)))
          .toList(),
    );
  }

  static List<WorkoutModel> _dedupeWorkouts(List<WorkoutModel> workouts) {
    final byId = <String, WorkoutModel>{};
    for (final workout in workouts) {
      final key = workout.id.trim().isNotEmpty
          ? 'id:${workout.id.trim()}'
          : 'fp:${workout.name.trim().toLowerCase()}|${workout.duration}|${workout.difficulty}|${workout.exercises.length}';
      byId[key] = workout;
    }
    return byId.values.toList();
  }

  static List<WorkoutSession> _dedupeSessions(List<WorkoutSession> sessions) {
    final byId = <String, WorkoutSession>{};
    for (final session in sessions) {
      final key = session.id.trim().isNotEmpty
          ? 'id:${session.id.trim()}'
          : 'fp:${session.workoutId}|${session.workoutName.trim().toLowerCase()}|${session.startTime.toIso8601String()}|${session.durationSeconds}|${session.caloriesBurned}';
      byId[key] = session;
    }
    return byId.values.toList();
  }
}