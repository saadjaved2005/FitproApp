class Notification {
  final int? id;
  final int userId;
  final String title;
  final String body;
  final String type;
  final bool readStatus;
  final DateTime? createdAt;

  Notification({
    this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    required this.readStatus,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'body': body,
      'type': type,
      'read_status': readStatus ? 1 : 0,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  factory Notification.fromMap(Map<String, dynamic> row) {
    return Notification(
      id: row['id'] as int?,
      userId: row['user_id'] as int,
      title: row['title'] as String,
      body: row['body'] as String,
      type: row['type'] as String,
      readStatus: (row['read_status'] as int?) == 1,
      createdAt: row['created_at'] is DateTime
          ? row['created_at'] as DateTime
          : (row['created_at'] is String ? DateTime.parse(row['created_at'] as String) : null),
    );
  }
}