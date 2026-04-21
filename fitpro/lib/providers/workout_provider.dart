import 'package:flutter/material.dart';
import '../models/workout_model.dart';
import '../models/workout_session_model.dart';
import '../services/workout_service.dart';
import '../services/api_client.dart';
import '../services/storage_service.dart';
import '../services/user_sync_service.dart';
import '../utils/constants.dart';
import '../utils/logger.dart';
import '../utils/cache_manager.dart';

class WorkoutProvider extends ChangeNotifier {
  List<WorkoutModel> _workouts = [];
  List<WorkoutSession> _workoutHistory = [];
  List<WorkoutSession> _thisWeekWorkouts = [];
  int _totalWorkouts = 0;
  int _streak = 0;
  int _totalCalories = 0;
  double _avgDuration = 0;
  bool _isLoading = false;
  bool _isInitialized = false;
  DateTime? _lastDataSync;
  WorkoutModel? _activeWorkout;
  String _lastAuthToken = ''; // Track auth token to detect changes
  final Logger _logger = Logger();
  final CacheManager _cacheManager = CacheManager();

  // Getters
  List<WorkoutModel> get workouts => List.unmodifiable(_workouts);
  List<WorkoutSession> get workoutHistory => _workoutHistory;
  List<WorkoutSession> get thisWeekWorkouts => _thisWeekWorkouts;
  int get totalWorkouts => _totalWorkouts;
  int get streak => _streak;
  int get totalCalories => _totalCalories;
  double get avgDuration => _avgDuration;
  bool get isLoading => _isLoading;
  DateTime? get lastDataSync => _lastDataSync;
  WorkoutModel? get activeWorkout => _activeWorkout;
  int get availableWorkoutCount => _workouts.length;
  int get totalPlannedMinutes =>
      _workouts.fold<int>(0, (total, workout) => total + workout.duration);
  int get totalPlannedExercises =>
      _workouts.fold<int>(0, (total, workout) => total + workout.exercises.length);
  List<WorkoutSession> get recentWorkoutHistory {
    final sortedHistory = List<WorkoutSession>.from(_workoutHistory);
    sortedHistory.sort((a, b) => b.startTime.compareTo(a.startTime));
    return sortedHistory;
  }

  Future<void> initialize() async {
    if (_isInitialized) {
      _logger.info('WorkoutProvider already initialized, skipping');
      return;
    }

    _logger.info('🚀 Initializing WorkoutProvider...');
    _isInitialized = true;
    try {
      final userId = StorageService.getCurrentUserId();
      if (userId.isNotEmpty) {
        await syncUserData(userId);
      } else {
        await loadWorkoutData(forceRefresh: true);
      }
      _logger.info('✅ WorkoutProvider initialization complete');
    } catch (e, stackTrace) {
      _logger.error('❌ WorkoutProvider initialization failed', e);
      print('📍 Stack trace: $stackTrace');
    }
  }

  /// Requirement: Add function syncUserData(userId)
  Future<void> syncUserData(String userId) async {
    try {
      _logger.info('🔄 WorkoutProvider.syncUserData for userId=$userId');
      await UserSyncService.syncUserData(
        userId,
        syncMeals: false,
        syncWorkouts: true,
      );
      await loadWorkoutData(forceRefresh: true);
    } catch (e) {
      _logger.error('syncUserData error', e);
    }
  }

  // Clear all user data (called on login/logout)
  Future<void> clearUserData() async {
    _logger.info('Clearing user workout data');
    _workouts = [];
    _workoutHistory = [];
    _thisWeekWorkouts = [];
    _totalWorkouts = 0;
    _streak = 0;
    _totalCalories = 0;
    _avgDuration = 0;
    _activeWorkout = null;
    _lastDataSync = null;
    _isInitialized = false;
    notifyListeners();
  }

  // Check if data needs refresh
  bool get shouldRefreshData {
    if (_lastDataSync == null) return true;
    return DateTime.now().difference(_lastDataSync!) > const Duration(minutes: 5);
  }

  // Load all data
  Future<void> loadWorkoutData({bool forceRefresh = false}) async {
    final currentAuthToken = StorageService.getAuthToken();

    print('📊 loadWorkoutData started:');
    print('   forceRefresh: $forceRefresh');
    print('   _lastAuthToken: $_lastAuthToken');
    print('   currentAuthToken: $currentAuthToken');
    print('   Token changed: ${_lastAuthToken != currentAuthToken}');

    // Detect if user has changed (login/logout/switch users)
    if (_lastAuthToken.isNotEmpty && _lastAuthToken != currentAuthToken) {
      _logger.info('🔄 Auth token changed - clearing provider data');
      await clearUserData();
      forceRefresh = true; // Force refresh with new user's data
    }
    _lastAuthToken = currentAuthToken;

    if (_isLoading) {
      _logger.info('Already loading workout data, skipping duplicate request');
      return;
    }

    if (!forceRefresh && !shouldRefreshData) {
      _logger.info('Using cached workout data (within 5 min refresh window)');
      return;
    }

    _logger.info('Loading workout data (forceRefresh: $forceRefresh)');
    _isLoading = true;
    notifyListeners();

    try {
      // Get workouts (with cache fallback protection)
      print('🔄 Calling WorkoutService.getSavedWorkouts()...');
      final loadedWorkouts = await WorkoutService.getSavedWorkouts();

      // Prevent duplicates while syncing
      _workouts = _dedupeWorkouts(loadedWorkouts);
      _logger.info('✅ Loaded ${_workouts.length} workouts');
      print('✅ WorkoutProvider now has ${_workouts.length} workouts');

      // Get workout history and stats
      print('🔄 Loading workout history and stats...');
      _workoutHistory = await WorkoutService.getWorkoutHistory();
      _workoutHistory.sort((a, b) => b.startTime.compareTo(a.startTime));

      _logger.info('✅ Loaded ${_workoutHistory.length} workout sessions');

      _thisWeekWorkouts = await WorkoutService.getThisWeekWorkouts();
      _totalWorkouts = await WorkoutService.getTotalWorkoutsCompleted();
      _streak = await WorkoutService.calculateStreak();
      _totalCalories = await WorkoutService.getTotalCaloriesBurned();
      _avgDuration = await WorkoutService.getAverageWorkoutDuration();

      _lastDataSync = DateTime.now();

      // Cache the data
      _cacheManager.set(
        'workout_stats',
        {
          'total_workouts': _totalWorkouts,
          'streak': _streak,
          'total_calories': _totalCalories,
          'avg_duration': _avgDuration,
        },
        duration: const Duration(hours: 1),
      );

      _logger.info('✅ Workout data loaded successfully');
    } catch (e, stackTrace) {
      _logger.error('❌ Error loading workout data: $e');
      print('📍 Stack trace: $stackTrace');
      // Don't clear existing data on error - keep showing what we have
    } finally {
      _isLoading = false;
      print('🏁 loadWorkoutData complete, notifying listeners');
      notifyListeners();
    }
  }

  Future<bool> addWorkout({
    required String name,
    required String description,
    required int duration,
    required int difficulty,
    required List<String> exercises,
  }) async {
    print('➕ addWorkout called: name=$name, duration=$duration, exercises=${exercises.length}');
    print('📊 Current workouts before add: ${_workouts.length}');

    try {
      final workout = WorkoutModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        description: description,
        duration: duration,
        difficulty: difficulty,
        imageUrl: '',
        exercises: exercises,
      );

      print('🏋️ Created workout object: ${workout.toJson()}');

      final updatedWorkouts = _dedupeWorkouts([..._workouts, workout]);
      print('📊 Updated workouts list: ${updatedWorkouts.length} total');

      print('💾 Calling WorkoutService.saveWorkouts...');
      final success = await WorkoutService.saveWorkouts(updatedWorkouts);

      if (!success) {
        print('❌ addWorkout: WorkoutService.saveWorkouts returned false');
        _logger.warning('Failed to persist added workout');
        return false;
      }

      _workouts = updatedWorkouts;
      _lastDataSync = DateTime.now();

      // Requirement: sync after saving workout
      final userId = StorageService.getCurrentUserId();
      if (userId.isNotEmpty) {
        await syncUserData(userId);
      } else {
        await loadWorkoutData(forceRefresh: true);
      }

      print('✅ addWorkout: Successfully added and persisted');
      notifyListeners();
      return true;
    } catch (e, stackTrace) {
      print('❌ addWorkout: Exception while saving: $e');
      print('📍 Stack trace: $stackTrace');
      _logger.error('Exception while adding workout: $e');
      return false;
    }
  }

  Future<bool> deleteWorkout(String workoutId) async {
    final updatedWorkouts =
        _workouts.where((workout) => workout.id != workoutId).toList();

    if (updatedWorkouts.length == _workouts.length) {
      return false;
    }

    final success = await WorkoutService.saveWorkouts(updatedWorkouts);
    if (!success) {
      _logger.warning('Failed to persist deleted workout');
      return false;
    }

    _workouts = _dedupeWorkouts(updatedWorkouts);
    if (_activeWorkout?.id == workoutId) {
      _activeWorkout = null;
    }
    _lastDataSync = DateTime.now();

    final userId = StorageService.getCurrentUserId();
    if (userId.isNotEmpty) {
      await syncUserData(userId);
    } else {
      await loadWorkoutData(forceRefresh: true);
    }

    notifyListeners();
    return true;
  }

  WorkoutModel? getWorkoutById(String workoutId) {
    for (final workout in _workouts) {
      if (workout.id == workoutId) {
        return workout;
      }
    }
    return null;
  }

  void selectWorkoutById(String workoutId) {
    _activeWorkout = getWorkoutById(workoutId);
    notifyListeners();
  }

  void selectWorkout(WorkoutModel? workout) {
    _activeWorkout = workout;
    notifyListeners();
  }

  // Complete a workout
  Future<bool> completeWorkout({
    required String workoutId,
    required String workoutName,
    required int durationSeconds,
    required int caloriesBurned,
    List<ExerciseSet>? exerciseSets,
  }) async {
    final selectedWorkout = getWorkoutById(workoutId) ?? _activeWorkout;
    final resolvedWorkoutId = workoutId.isNotEmpty
        ? workoutId
        : (selectedWorkout?.id ?? DateTime.now().millisecondsSinceEpoch.toString());
    final resolvedWorkoutName = workoutName.isNotEmpty
        ? workoutName
        : (selectedWorkout?.name ?? 'Workout');

    _logger.info('Completing workout: $resolvedWorkoutName');
    try {
      final session = WorkoutSession(
        id: '${DateTime.now().millisecondsSinceEpoch}',
        workoutId: resolvedWorkoutId,
        workoutName: resolvedWorkoutName,
        startTime: DateTime.now(),
        endTime: DateTime.now(),
        durationSeconds: durationSeconds,
        caloriesBurned: caloriesBurned,
        completed: true,
        exerciseSets: exerciseSets ?? [],
      );

      final success = await WorkoutService.addWorkoutHistory(session);
      if (success) {
        _logger.info('Workout completed and saved successfully');

        _totalWorkouts = await WorkoutService.getTotalWorkoutsCompleted();
        _streak = await WorkoutService.calculateStreak();
        _totalCalories = await WorkoutService.getTotalCaloriesBurned();
        _avgDuration = await WorkoutService.getAverageWorkoutDuration();
        _workoutHistory = await WorkoutService.getWorkoutHistory();
        _thisWeekWorkouts = await WorkoutService.getThisWeekWorkouts();
        _lastDataSync = DateTime.now();

        // Sync workout session to backend (best-effort)
        await _syncWorkoutSessionToBackend(session);

        notifyListeners();
      } else {
        _logger.warning('Failed to save workout');
      }
      return success;
    } catch (e) {
      _logger.error('Error completing workout', e);
      return false;
    }
  }

  // ============ BACKEND SYNC ============

  /// Sync a workout session to the backend database
  Future<void> _syncWorkoutSessionToBackend(WorkoutSession session) async {
    try {
      _logger.info('🌐 Syncing workout session to backend: ${session.workoutName}');

      await ApiClient.post(
        '/api/workout-sessions',
        body: {
          'workout_id': session.workoutId,
          'workout_name': session.workoutName,
          'start_time': session.startTime.toIso8601String(),
          'end_time': session.endTime?.toIso8601String(),
          'duration_seconds': session.durationSeconds,
          'calories_burned': session.caloriesBurned,
          'completed': session.completed,
        },
      );

      _logger.info('✅ Workout session synced to backend: ${session.workoutName}');
    } catch (e) {
      _logger.error('❌ Failed to sync workout session to backend', e);
      // Don't throw - local storage is saved, backend sync is best-effort
    }
  }

  // ============ STATS & QUERIES ============

  // Get today's stats
  Future<Map<String, dynamic>> getTodayStats() async {
    _logger.info('Fetching today\'s stats');
    try {
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));
      final todayWorkouts = _workoutHistory.where((workout) {
        return workout.completed &&
            workout.startTime.isAfter(startOfDay) &&
            workout.startTime.isBefore(endOfDay);
      }).toList();
      final totalCals = todayWorkouts.fold<int>(
        0,
        (total, w) => total + w.caloriesBurned,
      );
      final totalMins = todayWorkouts.fold<int>(
        0,
        (total, w) => total + w.durationSeconds,
      );

      return {
        'workouts_completed': todayWorkouts.length,
        'calories_burned': totalCals,
        'duration_minutes': totalMins ~/ 60,
        'completed_exercises': todayWorkouts.isEmpty ? 0 : todayWorkouts.length * 3,
      };
    } catch (e) {
      _logger.error('Error fetching today\'s stats', e);
      return {
        'workouts_completed': 0,
        'calories_burned': 0,
        'duration_minutes': 0,
        'completed_exercises': 0,
      };
    }
  }

  // Get weekly activity data
  Future<List<int>> getWeeklyActivityData() async {
    _logger.info('Fetching weekly activity data');
    try {
      final weekData = List<int>.filled(7, 0);

      for (final workout in _thisWeekWorkouts) {
        final dayOfWeek = workout.startTime.weekday - 1;
        weekData[dayOfWeek]++;
      }

      return weekData;
    } catch (e) {
      _logger.error('Error fetching weekly activity data', e);
      return List<int>.filled(7, 0);
    }
  }

  // Clear all workout data
  Future<void> clearWorkoutData() async {
    _logger.info('Clearing all workout data');
    _workouts = [];
    _workoutHistory = [];
    _thisWeekWorkouts = [];
    _totalWorkouts = 0;
    _streak = 0;
    _totalCalories = 0;
    _avgDuration = 0;
    _lastDataSync = null;
    _activeWorkout = null;
    _cacheManager.clear('workout_stats');
    notifyListeners();
  }

  List<WorkoutModel> _dedupeWorkouts(List<WorkoutModel> input) {
    final merged = <String, WorkoutModel>{};

    String makeKey(WorkoutModel workout) {
      final id = workout.id.trim();
      if (id.isNotEmpty) return 'id:$id';

      final name = workout.name.trim().toLowerCase();
      final duration = workout.duration;
      final difficulty = workout.difficulty;
      final exercisesCount = workout.exercises.length;
      return 'fp:$name|$duration|$difficulty|$exercisesCount';
    }

    for (final workout in input) {
      merged[makeKey(workout)] = workout;
    }

    return merged.values.toList();
  }

  @override
  void dispose() {
    _logger.info('Disposing WorkoutProvider');
    super.dispose();
  }
}