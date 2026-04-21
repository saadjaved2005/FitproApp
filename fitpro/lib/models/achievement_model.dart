class Achievement {
  final String id;
  final String title;
  final String description;
  final String icon;
  final bool unlocked;
  final DateTime? unlockedDate;
  final int progress;
  final int required;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.unlocked,
    this.unlockedDate,
    required this.progress,
    required this.required,
  });

  double get progressPercent => (progress / required).clamp(0.0, 1.0);

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'icon': icon,
    'unlocked': unlocked,
    'unlocked_date': unlockedDate?.toIso8601String(),
    'progress': progress,
    'required': required,
  };

  factory Achievement.fromJson(Map<String, dynamic> json) => Achievement(
    id: json['id'] ?? '',
    title: json['title'] ?? '',
    description: json['description'] ?? '',
    icon: json['icon'] ?? '',
    unlocked: json['unlocked'] ?? false,
    unlockedDate: json['unlocked_date'] != null
        ? DateTime.tryParse(json['unlocked_date'])
        : null,
    progress: json['progress'] ?? 0,
    required: json['required'] ?? 1,
  );
}

class AchievementList {
  static final List<Achievement> achievements = [
    Achievement(
      id: '1',
      title: 'First Step',
      description: 'Complete your first workout',
      icon: '🚀',
      unlocked: true,
      unlockedDate: DateTime.now().subtract(const Duration(days: 5)),
      progress: 1,
      required: 1,
    ),
    Achievement(
      id: '2',
      title: 'Week Warrior',
      description: 'Complete 7 workouts in a week',
      icon: '⚡',
      unlocked: false,
      progress: 3,
      required: 7,
    ),
    Achievement(
      id: '3',
      title: 'Fire Streak',
      description: 'Maintain a 7-day workout streak',
      icon: '🔥',
      unlocked: false,
      progress: 0,
      required: 7,
    ),
    Achievement(
      id: '4',
      title: 'Calorie Crusher',
      description: 'Burn 5000 calories',
      icon: '💪',
      unlocked: false,
      progress: 1300,
      required: 5000,
    ),
    Achievement(
      id: '5',
      title: 'Consistency King',
      description: 'Complete 30 workouts',
      icon: '👑',
      unlocked: false,
      progress: 12,
      required: 30,
    ),
    Achievement(
      id: '6',
      title: 'Marathon Runner',
      description: 'Complete 100 workouts',
      icon: '🏃',
      unlocked: false,
      progress: 12,
      required: 100,
    ),
  ];
}