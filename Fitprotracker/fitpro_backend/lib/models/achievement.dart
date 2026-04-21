class Achievement {
  final int? id;
  final String title;
  final String description;
  final String icon;
  final String requirementType;
  final int requirementValue;
  final int points;
  final DateTime? createdAt;

  Achievement({
    this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.requirementType,
    required this.requirementValue,
    required this.points,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'icon': icon,
      'requirement_type': requirementType,
      'requirement_value': requirementValue,
      'points': points,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  factory Achievement.fromMap(Map<String, dynamic> row) {
    return Achievement(
      id: row['id'] as int?,
      title: row['title'] as String,
      description: row['description'] as String,
      icon: row['icon'] as String,
      requirementType: row['requirement_type'] as String,
      requirementValue: row['requirement_value'] as int,
      points: row['points'] as int,
      createdAt: row['created_at'] is DateTime
          ? row['created_at'] as DateTime
          : (row['created_at'] is String ? DateTime.parse(row['created_at'] as String) : null),
    );
  }
}