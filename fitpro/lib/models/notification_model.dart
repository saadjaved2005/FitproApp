enum NotificationType { workout, achievement, reminder, message }

class AppNotification {
  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final DateTime timestamp;
  final bool read;
  final Map<String, dynamic>? data;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.timestamp,
    this.read = false,
    this.data,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'type': type.toString(),
    'timestamp': timestamp.toIso8601String(),
    'read': read,
    'data': data,
  };

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: json['id'] ?? '',
        title: json['title'] ?? '',
        body: json['body'] ?? '',
        type: _parseNotificationType(json['type'] ?? 'message'),
        timestamp: DateTime.tryParse(json['timestamp'] ?? '') ?? DateTime.now(),
        read: json['read'] ?? false,
        data: json['data'],
      );

  static NotificationType _parseNotificationType(String value) {
    switch (value) {
      case 'NotificationType.workout':
        return NotificationType.workout;
      case 'NotificationType.achievement':
        return NotificationType.achievement;
      case 'NotificationType.reminder':
        return NotificationType.reminder;
      default:
        return NotificationType.message;
    }
  }
}