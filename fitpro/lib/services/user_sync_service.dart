import '../utils/logger.dart';
import 'meal_sync_service.dart';
import 'workout_service.dart';

class UserSyncService {
  static final Logger _logger = Logger();

  static Future<void> syncUserData(
    String userId, {
    bool syncMeals = true,
    bool syncWorkouts = true,
  }) async {
    final normalizedUserId = userId.trim();
    if (normalizedUserId.isEmpty) {
      _logger.warning('syncUserData skipped: empty userId');
      return;
    }

    _logger.info(
      '🔄 syncUserData start: userId=$normalizedUserId, '
      'syncMeals=$syncMeals, syncWorkouts=$syncWorkouts',
    );

    final futures = <Future<void>>[];

    if (syncMeals) {
      futures.add(
        MealSyncService.fetchAndCacheMealsForUser(normalizedUserId),
      );
    }

    if (syncWorkouts) {
      futures.add(
        WorkoutService.syncUserData(normalizedUserId),
      );
    }

    // Run in parallel for faster sync and wait for both
    await Future.wait(futures);

    _logger.info('✅ syncUserData complete: userId=$normalizedUserId');
  }
}