import 'package:flutter/material.dart';
import '../models/achievement_model.dart';
import '../utils/logger.dart';

class AchievementProvider extends ChangeNotifier {
  List<Achievement> _achievements = [];
  List<Achievement> _unlockedAchievements = [];
  int _totalPoints = 0;
  bool _isLoading = false;
  final Logger _logger = Logger();

  // Getters
  List<Achievement> get achievements => _achievements;
  List<Achievement> get unlockedAchievements => _unlockedAchievements;
  int get totalPoints => _totalPoints;
  bool get isLoading => _isLoading;

  // Load achievements
  Future<void> loadAchievements() async {
    _logger.info('Loading achievements');
    _isLoading = true;
    notifyListeners();

    try {
      _achievements = AchievementList.achievements;
      _unlockedAchievements =
          _achievements.where((a) => a.unlocked).toList();
      _totalPoints = _unlockedAchievements.length * 100;

      _logger.info('Achievements loaded: ${_achievements.length}');
    } catch (e) {
      _logger.error('Error loading achievements', e);
    }

    _isLoading = false;
    notifyListeners();
  }

  // Unlock achievement
  Future<bool> unlockAchievement(String achievementId) async {
    _logger.info('Unlocking achievement: $achievementId');
    try {
      final index = _achievements.indexWhere((a) => a.id == achievementId);
      if (index != -1) {
        final achievement = _achievements[index];
        _achievements[index] = Achievement(
          id: achievement.id,
          title: achievement.title,
          description: achievement.description,
          icon: achievement.icon,
          unlocked: true,
          unlockedDate: DateTime.now(),
          progress: achievement.required,
          required: achievement.required,
        );

        _unlockedAchievements =
            _achievements.where((a) => a.unlocked).toList();
        _totalPoints = _unlockedAchievements.length * 100;

        _logger.info('Achievement unlocked: ${achievement.title}');
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _logger.error('Error unlocking achievement', e);
      return false;
    }
  }

  // Update achievement progress
  Future<bool> updateProgress(
    String achievementId,
    int progress,
  ) async {
    try {
      final index = _achievements.indexWhere((a) => a.id == achievementId);
      if (index != -1) {
        final achievement = _achievements[index];
        final newProgress = progress > achievement.required
            ? achievement.required
            : progress;

        _achievements[index] = Achievement(
          id: achievement.id,
          title: achievement.title,
          description: achievement.description,
          icon: achievement.icon,
          unlocked: newProgress >= achievement.required,
          unlockedDate: newProgress >= achievement.required
              ? DateTime.now()
              : achievement.unlockedDate,
          progress: newProgress,
          required: achievement.required,
        );

        _unlockedAchievements =
            _achievements.where((a) => a.unlocked).toList();
        _totalPoints = _unlockedAchievements.length * 100;

        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _logger.error('Error updating achievement progress', e);
      return false;
    }
  }

  // Get achievement by id
  Achievement? getAchievementById(String id) {
    try {
      return _achievements.firstWhere((a) => a.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  void dispose() {
    _logger.info('Disposing AchievementProvider');
    super.dispose();
  }
}