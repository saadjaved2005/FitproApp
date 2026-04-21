import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../providers/meal_provider.dart';
import '../../providers/workout_provider.dart';
import '../../services/storage_services.dart';
import '../../widgets/reusable_widgets.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({Key? key}) : super(key: key);

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  int _selectedIndex = -1;
  int _monthlyWorkoutGoal = 20;

  @override
  void initState() {
    super.initState();
    _monthlyWorkoutGoal = StorageService.getMonthlyWorkoutGoal();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WorkoutProvider>().loadWorkoutData();
      context.read<MealProvider>().loadMeals();
    });
  }

  Future<void> _editMonthlyGoal() async {
    final controller = TextEditingController(
      text: _monthlyWorkoutGoal.toString(),
    );

    final newGoal = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Monthly Goal'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Workouts per month',
            hintText: 'Enter a number',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final parsed = int.tryParse(controller.text.trim());
              if (parsed == null || parsed <= 0) {
                return;
              }
              Navigator.pop(context, parsed);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (newGoal == null || !mounted) {
      return;
    }

    await StorageService.setMonthlyWorkoutGoal(newGoal);
    setState(() {
      _monthlyWorkoutGoal = newGoal;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Monthly goal set to $newGoal workouts')),
    );
  }

  void _onNavItemTapped(int index) {
    switch (index) {
      case 0:
        Navigator.of(context).pushNamedAndRemoveUntil(Routes.home, (route) => false);
        break;
      case 1:
        Navigator.of(context).pushNamedAndRemoveUntil(Routes.workouts, (route) => false);
        break;
      case 2:
        Navigator.of(context).pushNamedAndRemoveUntil(Routes.meals, (route) => false);
        break;
      case 3:
        Navigator.of(context).pushNamedAndRemoveUntil(Routes.profile, (route) => false);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Consumer<WorkoutProvider>(
            builder: (context, workoutProvider, _) {
              final mealProvider = context.watch<MealProvider>();
              final goalValue = _monthlyWorkoutGoal <= 0 ? 1 : _monthlyWorkoutGoal;
              final goalProgress =
                  (workoutProvider.totalWorkouts / goalValue).clamp(0.0, 1.0);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title: 'Your Progress',
                    subtitle: 'Keep pushing forward!',
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // Weekly Stats
                  GradientCard(
                    gradient: Brightness.light == Theme.of(context).brightness
                        ? AppColors.accentGradientLight
                        : AppColors.accentGradientDark,
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'This Week',
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _ProgressStatItem(
                              value: workoutProvider.thisWeekWorkouts.length
                                  .toString(),
                              label: 'Workouts',
                              icon: Icons.fitness_center,
                            ),
                            _ProgressStatItem(
                              value: '${workoutProvider.streak} days',
                              label: 'Streak',
                              icon: Icons.local_fire_department,
                            ),
                            _ProgressStatItem(
                              value: workoutProvider.totalWorkouts > 0
                                  ? (workoutProvider.totalCalories ~/ 1000)
                                      .toString()
                                  : '0',
                              label: 'k Calories',
                              icon: Icons.local_fire_department,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  SectionHeader(
                    title: 'Workout Plans',
                    subtitle: 'Live from your workout library',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  CustomCard(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _PlanStatItem(
                          value: workoutProvider.availableWorkoutCount.toString(),
                          label: 'Plans',
                        ),
                        _PlanStatItem(
                          value: workoutProvider.totalPlannedMinutes.toString(),
                          label: 'Minutes',
                        ),
                        _PlanStatItem(
                          value:
                              workoutProvider.totalPlannedExercises.toString(),
                          label: 'Exercises',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  SectionHeader(
                    title: 'Nutrition Progress',
                    subtitle: 'Synced from your meals tab',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  CustomCard(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _PlanStatItem(
                          value: mealProvider.todayCalories.toString(),
                          label: 'Today Cal',
                        ),
                        _PlanStatItem(
                          value: mealProvider.todayMealCount.toString(),
                          label: 'Meals Today',
                        ),
                        _PlanStatItem(
                          value: mealProvider.totalMeals.toString(),
                          label: 'All Meals',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // Progress Ring
                  SectionHeader(
                    title: 'Monthly Goal',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: _editMonthlyGoal,
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit Goal'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Center(
                    child: ProgressRing(
                      value: goalProgress,
                      size: 150,
                      label: '${workoutProvider.totalWorkouts} / $goalValue',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // Activity Chart
                  SectionHeader(
                    title: 'Activity Chart',
                    subtitle: 'Last 7 days',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  CustomCard(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: FutureBuilder<List<int>>(
                      future: workoutProvider.getWeeklyActivityData(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const LoadingWidget();
                        }

                        final data = snapshot.data ?? List<int>.filled(7, 0);
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: List.generate(
                            7,
                            (index) => _DayChart(
                              day: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat',
                                'Sun'][index],
                              value: data[index].toDouble(),
                              maxValue:
                                  data.reduce((a, b) => a > b ? a : b).toDouble(),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // Goals Section
                  SectionHeader(
                    title: 'Goals',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  CustomCard(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '$goalValue Workouts This Month',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            Text(
                              '${(goalProgress * 100).toStringAsFixed(0)}%',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: LinearProgressIndicator(
                            minHeight: 8,
                          value: goalProgress,
                            backgroundColor:
                                Theme.of(context).dividerColor,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Theme.of(context).primaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // Workout History
                  SectionHeader(
                    title: 'Recent Workouts',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (workoutProvider.recentWorkoutHistory.isEmpty)
                    EmptyStateWidget(
                      icon: Icons.history,
                      title: 'No Workout History',
                      message:
                          'Start a workout to see your history here',
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: workoutProvider.recentWorkoutHistory.length,
                      itemBuilder: (context, index) {
                        final workout =
                            workoutProvider.recentWorkoutHistory[index];
                        return CustomCard(
                          margin: const EdgeInsets.only(bottom: AppSpacing.lg),
                          child: Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      workout.workoutName,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyLarge,
                                    ),
                                    const SizedBox(
                                        height: AppSpacing.xs),
                                    Text(
                                      '${workout.durationSeconds ~/ 60} min | ${workout.caloriesBurned} cal',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.check_circle,
                                color: Colors.green,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                ],
              );
            },
          ),
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _selectedIndex,
        onTap: _onNavItemTapped,
      ),
    );
  }
}

class _ProgressStatItem extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;

  const _ProgressStatItem({
    required this.value,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(
          icon,
          size: 32,
          color: Colors.white,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: Colors.white,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.white.withOpacity(0.8),
          ),
        ),
      ],
    );
  }
}

class _PlanStatItem extends StatelessWidget {
  final String value;
  final String label;

  const _PlanStatItem({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _DayChart extends StatelessWidget {
  final String day;
  final double value;
  final double maxValue;

  const _DayChart({
    required this.day,
    required this.value,
    this.maxValue = 5.0,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 30,
          height: maxValue > 0 ? (100 * (value / maxValue)) : 0,
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor,
            borderRadius: BorderRadius.circular(AppRadius.xs),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          day,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
