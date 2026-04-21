import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/notification_model.dart';

class NotificationService {
  static const String _notificationsKey = 'notifications';

  // Get all notifications
  static Future<List<AppNotification>> getNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notificationsJson = prefs.getStringList(_notificationsKey) ?? [];

      return notificationsJson
          .map((json) => AppNotification.fromJson(jsonDecode(json)))
          .toList()
          .reversed
          .toList();
    } catch (e) {
      return [];
    }
  }

  // Add notification
  static Future<bool> addNotification(AppNotification notification) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notificationsJson = prefs.getStringList(_notificationsKey) ?? [];
      notificationsJson.add(jsonEncode(notification.toJson()));

      // Keep only last 50 notifications
      if (notificationsJson.length > 50) {
        notificationsJson.removeAt(0);
      }

      return await prefs.setStringList(_notificationsKey, notificationsJson);
    } catch (e) {
      return false;
    }
  }

  // Mark as read
  static Future<bool> markAsRead(String notificationId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notificationsJson = prefs.getStringList(_notificationsKey) ?? [];

      final updatedNotifications = notificationsJson.map((json) {
        final notification = AppNotification.fromJson(jsonDecode(json));
        if (notification.id == notificationId) {
          final updated = AppNotification(
            id: notification.id,
            title: notification.title,
            body: notification.body,
            type: notification.type,
            timestamp: notification.timestamp,
            read: true,
            data: notification.data,
          );
          return jsonEncode(updated.toJson());
        }
        return json;
      }).toList();

      return await prefs.setStringList(_notificationsKey, updatedNotifications);
    } catch (e) {
      return false;
    }
  }

  // Get unread count
  static Future<int> getUnreadCount() async {
    try {
      final notifications = await getNotifications();
      return notifications.where((n) => !n.read).length;
    } catch (e) {
      return 0;
    }
  }

  // Clear all notifications
  static Future<bool> clearAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.remove(_notificationsKey);
    } catch (e) {
      return false;
    }
  }
}