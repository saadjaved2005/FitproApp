import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../providers/meal_provider.dart';
import '../../providers/workout_provider.dart';
import '../../providers/daily_goal_provider.dart';
import '../../providers/step_provider.dart';
import '../../widgets/reusable_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<WorkoutProvider>().loadWorkoutData();
      context.read<MealProvider>().loadMeals();
      context.read<StepProvider>().initialize();
    });
  }

  void _onNavItemTapped(int index) {
    // BottomNavBar order:
    // 0 = Home, 1 = Workouts, 2 = Meals, 3 = Profile
    switch (index) {
      case 0:
        break;
      case 1:
        Navigator.of(context)
            .pushNamedAndRemoveUntil(Routes.workouts, (route) => false);
        break;
      case 2:
        Navigator.of(context)
            .pushNamedAndRemoveUntil(Routes.meals, (route) => false);
        break;
      case 3:
        Navigator.of(context)
            .pushNamedAndRemoveUntil(Routes.profile, (route) => false);
        break;
    }
  }

  void _openQuickLogSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) => _QuickLogSheet(
        onLogWorkout: () {
          Navigator.pop(context);
          Navigator.of(context).pushNamed(Routes.workouts);
        },
        onLogMeal: () {
          Navigator.pop(context);
          Navigator.of(context).pushNamed(Routes.meals);
        },
        onOpenProgress: () {
          Navigator.pop(context);
          Navigator.of(context).pushNamed(Routes.progress);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _HomeTopBar(
        onAchievements: () =>
            Navigator.of(context).pushNamed(Routes.achievements),
        onNotifications: () =>
            Navigator.of(context).pushNamed(Routes.notifications),
        onSettings: () => Navigator.of(context).pushNamed(Routes.settings),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                _WelcomeSection(),
                SizedBox(height: AppSpacing.xl),
                _DailyScoreSection(),
                SizedBox(height: AppSpacing.xl),
                _CalorieGoalCard(),
                SizedBox(height: AppSpacing.xl),
                _QuickActionsSection(),
                SizedBox(height: AppSpacing.xl),
                _NutritionSnapshot(),
                SizedBox(height: AppSpacing.xl),
                _WorkoutSummarySection(),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _selectedIndex,
        onTap: _onNavItemTapped,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: _openQuickLogSheet,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _HomeTopBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback onAchievements;
  final VoidCallback onNotifications;
  final VoidCallback onSettings;

  const _HomeTopBar({
    required this.onAchievements,
    required this.onNotifications,
    required this.onSettings,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text('Home'),
      elevation: 0,
      actions: [
        IconButton(
          icon: const Icon(Icons.emoji_events_outlined),
          onPressed: onAchievements,
        ),
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          onPressed: onNotifications,
        ),
        IconButton(
          icon: const Icon(Icons.settings),
          onPressed: onSettings,
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _WelcomeSection extends StatelessWidget {
  const _WelcomeSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome back! 👋',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Let’s crush your fitness goals today',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).hintColor,
              ),
        ),
      ],
    );
  }
}

class _DailyScoreSection extends StatelessWidget {
  const _DailyScoreSection();

  void _showMetricInfo(
    BuildContext context, {
    required String title,
    required String value,
    required List<String> details,
    String? primaryActionLabel,
    VoidCallback? onPrimaryAction,
    String? secondaryActionLabel,
    VoidCallback? onSecondaryAction,
  }) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: AppSpacing.md),
              ...details.map(
                (line) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Text(line),
                ),
              ),
            ],
          ),
          actions: [
            if (secondaryActionLabel != null && onSecondaryAction != null)
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  onSecondaryAction();
                },
                child: Text(secondaryActionLabel),
              ),
            if (primaryActionLabel != null && onPrimaryAction != null)
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  onPrimaryAction();
                },
                child: Text(primaryActionLabel),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<WorkoutProvider, MealProvider, StepProvider>(
      builder: (context, workoutProvider, mealProvider, stepProvider, _) {
        final now = DateTime.now();
        final dayStart = DateTime(now.year, now.month, now.day);
        final dayEnd = dayStart.add(const Duration(days: 1));

        final todayCompleted = workoutProvider.workoutHistory.where((w) {
          return w.completed &&
              w.startTime.isAfter(dayStart) &&
              w.startTime.isBefore(dayEnd);
        }).toList();

        final workoutCalories =
            todayCompleted.fold<int>(0, (sum, item) => sum + item.caloriesBurned);
        final workoutMinutes =
            todayCompleted.fold<int>(0, (sum, item) => sum + (item.durationSeconds ~/ 60));

        final mealCalories = mealProvider.todayCalories;
        final netCalories = (mealCalories - workoutCalories).clamp(0, 99999);

        final stepsToday = stepProvider.todaySteps;
        final hydration = (mealProvider.todayMealCount * 250).clamp(0, 3000);

        final stepsSubtitle = stepProvider.permissionGranted ? 'Today' : 'Permission needed';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Daily Snapshot',
              subtitle: 'At a glance',
              onViewAll: () => Navigator.of(context).pushNamed(Routes.progress),
              actionLabel: 'Progress',
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).pushNamed(Routes.meals),
                    icon: const Icon(Icons.restaurant_rounded),
                    label: Text('Meals (${mealProvider.todayMealCount})'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).pushNamed(Routes.workouts),
                    icon: const Icon(Icons.fitness_center_rounded),
                    label: Text('Workouts (${todayCompleted.length})'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 170,
              child: Row(
                children: [
                  Expanded(
                    child: ModernStatCard(
                      title: 'Net Calories',
                      value: '$netCalories',
                      subtitle: 'Meal - Burn',
                      icon: Icons.local_fire_department_rounded,
                      primaryColor: Colors.deepOrange,
                      onTap: () => _showMetricInfo(
                        context,
                        title: 'Net Calories',
                        value: '$netCalories cal',
                        details: [
                          'Meals consumed: $mealCalories cal',
                          'Workout burned: $workoutCalories cal',
                          'Formula: meals - burned',
                        ],
                        primaryActionLabel: 'Open Meals',
                        onPrimaryAction: () => Navigator.of(context).pushNamed(Routes.meals),
                        secondaryActionLabel: 'Open Workouts',
                        onSecondaryAction:
                            () => Navigator.of(context).pushNamed(Routes.workouts),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: ModernStatCard(
                      title: 'Workout',
                      value: '${workoutMinutes}m',
                      subtitle: '${todayCompleted.length} sessions',
                      icon: Icons.fitness_center_rounded,
                      primaryColor: Colors.blue,
                      onTap: () => _showMetricInfo(
                        context,
                        title: 'Workout Snapshot',
                        value: '${todayCompleted.length} sessions',
                        details: [
                          'Total workout time: ${workoutMinutes} min',
                          'Calories burned: $workoutCalories cal',
                          'Based on completed workouts today',
                        ],
                        primaryActionLabel: 'Open Workouts',
                        onPrimaryAction:
                            () => Navigator.of(context).pushNamed(Routes.workouts),
                        secondaryActionLabel: 'Open Progress',
                        onSecondaryAction:
                            () => Navigator.of(context).pushNamed(Routes.progress),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 170,
              child: Row(
                children: [
                  Expanded(
                    child: ModernStatCard(
                      title: 'Steps',
                      value: '$stepsToday',
                      subtitle: stepsSubtitle,
                      icon: Icons.directions_walk_rounded,
                      primaryColor: Colors.green,
                      onTap: () => _showMetricInfo(
                        context,
                        title: 'Steps Today',
                        value: '$stepsToday steps',
                        details: [
                          if (stepProvider.permissionGranted)
                            'Source: phone motion sensor',
                          if (!stepProvider.permissionGranted)
                            'Permission is required to read real steps',
                          'Resets daily at midnight',
                          if (stepProvider.error != null && stepProvider.error!.isNotEmpty)
                            'Status: ${stepProvider.error}',
                        ],
                        primaryActionLabel: 'Open Progress',
                        onPrimaryAction:
                            () => Navigator.of(context).pushNamed(Routes.progress),
                        secondaryActionLabel: 'Open Workouts',
                        onSecondaryAction:
                            () => Navigator.of(context).pushNamed(Routes.workouts),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: ModernStatCard(
                      title: 'Hydration',
                      value: '${hydration}ml',
                      subtitle: 'Estimated',
                      icon: Icons.water_drop_rounded,
                      primaryColor: Colors.cyan,
                      onTap: () => _showMetricInfo(
                        context,
                        title: 'Hydration Estimate',
                        value: '${hydration} ml',
                        details: [
                          'Estimated from meals logged today',
                          'Meals today: ${mealProvider.todayMealCount}',
                          'Estimate rule: meals x 250 ml',
                        ],
                        primaryActionLabel: 'Open Meals',
                        onPrimaryAction: () => Navigator.of(context).pushNamed(Routes.meals),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CalorieGoalCard extends StatefulWidget {
  const _CalorieGoalCard();

  @override
  State<_CalorieGoalCard> createState() => _CalorieGoalCardState();
}

class _CalorieGoalCardState extends State<_CalorieGoalCard> {
  late TextEditingController _goalController;

  @override
  void initState() {
    super.initState();
    _goalController = TextEditingController();
  }

  @override
  void dispose() {
    _goalController.dispose();
    super.dispose();
  }

  void _showEditGoalDialog(BuildContext context, int currentGoal) {
    _goalController.text = currentGoal.toString();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Edit Daily Calorie Goal"),
          content: TextField(
            controller: _goalController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: 'Enter daily calorie goal',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              prefixIcon: const Icon(Icons.local_fire_department),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final newGoal = int.tryParse(_goalController.text);
                if (newGoal != null && newGoal > 0) {
                  context.read<DailyGoalProvider>().setCalorieGoal(newGoal);
                  Navigator.pop(dialogContext);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Daily goal updated to $newGoal calories')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter a valid number')),
                  );
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<WorkoutProvider, DailyGoalProvider>(
      builder: (context, workoutProvider, dailyGoalProvider, _) {
        final today = DateTime.now();
        final startOfDay = DateTime(today.year, today.month, today.day);
        final endOfDay = startOfDay.add(const Duration(days: 1));

        final todayWorkouts = workoutProvider.workoutHistory.where((workout) {
          return workout.completed &&
              workout.startTime.isAfter(startOfDay) &&
              workout.startTime.isBefore(endOfDay);
        }).toList();

        final todayCalories =
            todayWorkouts.fold<int>(0, (total, w) => total + w.caloriesBurned);
        final completedWorkouts = todayWorkouts.length;

        final targetCalories = dailyGoalProvider.calorieGoal;
        final progress = targetCalories == 0
            ? 0.0
            : (todayCalories / targetCalories).clamp(0.0, 1.0);

        return GradientCard(
          gradient: Theme.of(context).brightness == Brightness.light
              ? AppColors.primaryGradientLight
              : AppColors.primaryGradientDark,
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Today's Goal",
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.white,
                        ),
                  ),
                  IconButton(
                    icon: Icon(Icons.edit, color: Colors.white.withOpacity(0.9), size: 20),
                    onPressed: () => _showEditGoalDialog(context, targetCalories),
                    tooltip: 'Edit daily goal',
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              GestureDetector(
                onTap: () => _showEditGoalDialog(context, targetCalories),
                child: Text(
                  '$targetCalories Calories',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '$completedWorkouts workout${completedWorkouts == 1 ? '' : 's'} completed today',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white.withOpacity(0.85),
                    ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: LinearProgressIndicator(
                  minHeight: 8,
                  value: progress,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                '$todayCalories / $targetCalories',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white.withOpacity(0.85),
                    ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _QuickActionsSection extends StatelessWidget {
  const _QuickActionsSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Quick Actions',
          subtitle: 'Get things done faster',
        ),
        const SizedBox(height: AppSpacing.lg),
        HorizontalScrollList(
          items: [
            QuickActionChip(
              label: 'Start Workout',
              icon: Icons.play_arrow_rounded,
              onTap: () => Navigator.of(context).pushNamed(Routes.workouts),
            ),
            QuickActionChip(
              label: 'Add Meal',
              icon: Icons.restaurant_rounded,
              onTap: () => Navigator.of(context).pushNamed(Routes.meals),
            ),
            QuickActionChip(
              label: 'Progress',
              icon: Icons.trending_up_rounded,
              onTap: () => Navigator.of(context).pushNamed(Routes.progress),
            ),
            QuickActionChip(
              label: 'Achievements',
              icon: Icons.emoji_events_rounded,
              onTap: () => Navigator.of(context).pushNamed(Routes.achievements),
            ),
          ],
        ),
      ],
    );
  }
}

class _NutritionSnapshot extends StatelessWidget {
  const _NutritionSnapshot();

  @override
  Widget build(BuildContext context) {
    return Consumer<MealProvider>(
      builder: (context, mealProvider, _) {
        final recentMeal =
            mealProvider.recentMeals.isEmpty ? null : mealProvider.recentMeals.first;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Nutrition Snapshot',
              subtitle: 'Updated from your meals tab',
              onViewAll: () => Navigator.of(context).pushNamed(Routes.meals),
            ),
            const SizedBox(height: AppSpacing.lg),
            CustomCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: 'Today Calories',
                          value: mealProvider.todayCalories.toString(),
                          icon: Icons.local_fire_department,
                          iconColor: Colors.orange,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: StatCard(
                          title: 'Meals Today',
                          value: mealProvider.todayMealCount.toString(),
                          icon: Icons.restaurant_menu,
                          iconColor: Colors.green,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const CustomDivider(),
                  const SizedBox(height: AppSpacing.lg),
                  if (recentMeal == null)
                    const EmptyStateWidget(
                      icon: Icons.restaurant,
                      title: 'No Meals Logged',
                      message:
                          'Add a meal from the meals tab to see today\'s nutrition here.',
                    )
                  else
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.restaurant),
                      title: Text(recentMeal.name),
                      subtitle: Text(
                        '${recentMeal.mealType} | ${recentMeal.calories} cal',
                      ),
                      trailing: TextButton(
                        onPressed: () =>
                            Navigator.of(context).pushNamed(Routes.meals),
                        child: const Text('Open'),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _WorkoutSummarySection extends StatelessWidget {
  const _WorkoutSummarySection();

  @override
  Widget build(BuildContext context) {
    return Consumer<WorkoutProvider>(
      builder: (context, workoutProvider, _) {
        final workouts = workoutProvider.workouts.take(3).toList();
        final recentSession = workoutProvider.recentWorkoutHistory.isEmpty
            ? null
            : workoutProvider.recentWorkoutHistory.first;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Workout Library',
              subtitle: 'Shared with your workout tab',
              onViewAll: () => Navigator.of(context).pushNamed(Routes.workouts),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (workouts.isEmpty)
              const EmptyStateWidget(
                icon: Icons.playlist_add,
                title: 'No Workout Plans',
                message:
                    'Create a workout from the workout tab and it will show up here.',
              )
            else
              Column(
                children: workouts
                    .map(
                      (workout) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                        child: CustomCard(
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(workout.name),
                            subtitle: Text(
                              '${workout.duration} min | ${workout.exercises.length} exercises',
                            ),
                            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                            onTap: () {
                              context.read<WorkoutProvider>().selectWorkout(workout);
                              Navigator.of(context).pushNamed(
                                Routes.exerciseDetails,
                                arguments: workout.id,
                              );
                            },
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            const SizedBox(height: AppSpacing.lg),
            const SectionHeader(
              title: 'Recent Activity',
              subtitle: 'Synced from your progress history',
            ),
            const SizedBox(height: AppSpacing.lg),
            if (recentSession == null)
              const EmptyStateWidget(
                icon: Icons.history,
                title: 'No Activity Yet',
                message:
                    'Finish a workout and your latest session will appear here.',
              )
            else
              CustomCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.check_circle, color: Colors.green),
                  title: Text(recentSession.workoutName),
                  subtitle: Text(
                    '${recentSession.durationSeconds ~/ 60} min | ${recentSession.caloriesBurned} cal',
                  ),
                  trailing: Text(
                    '${recentSession.startTime.day}/${recentSession.startTime.month}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.of(context).pushNamed(Routes.workouts),
                icon: const Icon(Icons.play_arrow),
                label: const Text('Start Workout'),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _QuickLogSheet extends StatelessWidget {
  final VoidCallback onLogWorkout;
  final VoidCallback onLogMeal;
  final VoidCallback onOpenProgress;

  const _QuickLogSheet({
    required this.onLogWorkout,
    required this.onLogMeal,
    required this.onOpenProgress,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Quick Log',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: AppSpacing.sm),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              leading: const Icon(Icons.fitness_center_rounded),
              title: const Text('Start Workout'),
              onTap: onLogWorkout,
            ),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              leading: const Icon(Icons.restaurant_rounded),
              title: const Text('Log Meal'),
              onTap: onLogMeal,
            ),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              leading: const Icon(Icons.trending_up_rounded),
              title: const Text('View Progress'),
              onTap: onOpenProgress,
            ),
          ],
        ),
      ),
    );
  }
}