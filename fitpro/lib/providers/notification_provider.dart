import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../services/notification_service.dart';
import '../utils/logger.dart';

class NotificationProvider extends ChangeNotifier {
  List<AppNotification> _notifications = [];
  int _unreadCount = 0;
  bool _isLoading = false;
  final Logger _logger = Logger();

  // Getters
  List<AppNotification> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;

  // Load notifications
  Future<void> loadNotifications() async {
    _logger.info('Loading notifications');
    _isLoading = true;
    notifyListeners();

    try {
      _notifications = await NotificationService.getNotifications();
      _unreadCount = await NotificationService.getUnreadCount();

      _logger.info('Notifications loaded: ${_notifications.length}');
    } catch (e) {
      _logger.error('Error loading notifications', e);
    }

    _isLoading = false;
    notifyListeners();
  }

  // Add notification
  Future<bool> addNotification(AppNotification notification) async {
    _logger.info('Adding notification: ${notification.title}');
    try {
      final success =
          await NotificationService.addNotification(notification);
      if (success) {
        _notifications.insert(0, notification);
        _unreadCount++;
        notifyListeners();
      }
      return success;
    } catch (e) {
      _logger.error('Error adding notification', e);
      return false;
    }
  }

  // Mark as read
  Future<bool> markAsRead(String notificationId) async {
    _logger.info('Marking notification as read: $notificationId');
    try {
      final success =
          await NotificationService.markAsRead(notificationId);
      if (success) {
        final index =
            _notifications.indexWhere((n) => n.id == notificationId);
        if (index != -1) {
          _notifications[index] = AppNotification(
            id: _notifications[index].id,
            title: _notifications[index].title,
            body: _notifications[index].body,
            type: _notifications[index].type,
            timestamp: _notifications[index].timestamp,
            read: true,
            data: _notifications[index].data,
          );
          _unreadCount = _notifications.where((n) => !n.read).length;
          notifyListeners();
        }
      }
      return success;
    } catch (e) {
      _logger.error('Error marking notification as read', e);
      return false;
    }
  }

  // Clear all notifications
  Future<bool> clearAll() async {
    _logger.info('Clearing all notifications');
    try {
      final success = await NotificationService.clearAll();
      if (success) {
        _notifications.clear();
        _unreadCount = 0;
        notifyListeners();
      }
      return success;
    } catch (e) {
      _logger.error('Error clearing notifications', e);
      return false;
    }
  }

  // Send workout reminder
  Future<void> sendWorkoutReminder() async {
    _logger.info('Sending workout reminder');
    final notification = AppNotification(
      id: '${DateTime.now().millisecondsSinceEpoch}',
      title: 'Time to Workout! 💪',
      body: 'You have a scheduled workout. Let\'s get moving!',
      type: NotificationType.reminder,
      timestamp: DateTime.now(),
    );
    await addNotification(notification);
  }

  // Send achievement notification
  Future<void> sendAchievementNotification(String title, String body) async {
    _logger.info('Sending achievement notification: $title');
    final notification = AppNotification(
      id: '${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      body: body,
      type: NotificationType.achievement,
      timestamp: DateTime.now(),
    );
    await addNotification(notification);
  }

  @override
  void dispose() {
    _logger.info('Disposing NotificationProvider');
    super.dispose();
  }
}