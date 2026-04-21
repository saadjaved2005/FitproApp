import '../database.dart';
import '../database_config.dart';
import '../models/notification.dart' as NotifModel;

class NotificationRepository {
  final Database db = Database();

  // Get all notifications
  Future<List<NotifModel.Notification>> getAllNotifications() async {
    try {
      final results = await db.queryMap(
        'SELECT * FROM ${DatabaseConfig.notificationsTable} ORDER BY created_at DESC',
      );
      return results.map((row) => NotifModel.Notification.fromMap(row)).toList();
    } catch (e) {
      print('Error getting notifications: $e');
      return [];
    }
  }

  // Get user notifications
  Future<List<NotifModel.Notification>> getUserNotifications(int userId) async {
    try {
      final results = await db.queryMap(
        'SELECT * FROM ${DatabaseConfig.notificationsTable} WHERE user_id = ? ORDER BY created_at DESC',
        [userId],
      );
      return results.map((row) => NotifModel.Notification.fromMap(row)).toList();
    } catch (e) {
      print('Error getting notifications: $e');
      return [];
    }
  }

  // Get unread notifications
  Future<List<NotifModel.Notification>> getUnreadNotifications(int userId) async {
    try {
      final results = await db.queryMap(
        'SELECT * FROM ${DatabaseConfig.notificationsTable} WHERE user_id = ? AND read_status = 0 ORDER BY created_at DESC',
        [userId],
      );
      return results.map((row) => NotifModel.Notification.fromMap(row)).toList();
    } catch (e) {
      print('Error getting unread notifications: $e');
      return [];
    }
  }

  // Create notification
  Future<int?> createNotification(NotifModel.Notification notification) async {
    try {
      await db.execute(
        'INSERT INTO ${DatabaseConfig.notificationsTable} '
        '(user_id, title, body, type) '
        'VALUES (?, ?, ?, ?)',
        [
          notification.userId,
          notification.title,
          notification.body,
          notification.type,
        ],
      );
      return await db.getLastInsertId();
    } catch (e) {
      print('Error creating notification: $e');
      return null;
    }
  }

  // Mark as read
  Future<bool> markAsRead(int notificationId) async {
    try {
      await db.execute(
        'UPDATE ${DatabaseConfig.notificationsTable} SET read_status = 1 WHERE id = ?',
        [notificationId],
      );
      return true;
    } catch (e) {
      print('Error marking notification as read: $e');
      return false;
    }
  }

  // Delete notification
  Future<bool> deleteNotification(int id) async {
    try {
      await db.execute(
        'DELETE FROM ${DatabaseConfig.notificationsTable} WHERE id = ?',
        [id],
      );
      return true;
    } catch (e) {
      print('Error deleting notification: $e');
      return false;
    }
  }

  // Get unread count
  Future<int> getUnreadCount(int userId) async {
    try {
      final results = await db.query(
        'SELECT COUNT(*) FROM ${DatabaseConfig.notificationsTable} WHERE user_id = ? AND read_status = 0',
        [userId],
      );
      return results.first[0] ?? 0;
    } catch (e) {
      print('Error getting unread count: $e');
      return 0;
    }
  }
}