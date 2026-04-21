import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../models/workout_model.dart';
import '../../providers/workout_provider.dart';
import '../../widgets/reusable_widgets.dart';

class WorkoutsScreen extends StatefulWidget {
  const WorkoutsScreen({Key? key}) : super(key: key);

  @override
  State<WorkoutsScreen> createState() => _WorkoutsScreenState();
}

class _WorkoutsScreenState extends State<WorkoutsScreen> {
  int _selectedIndex = 1;

  void _onNavItemTapped(int index) {
    switch (index) {
      case 0:
        Navigator.of(context).pushNamedAndRemoveUntil(Routes.home, (route) => false);
        break;
      case 1:
        break;
      case 2:
        Navigator.of(context).pushNamedAndRemoveUntil(Routes.meals, (route) => false);
        break;
      case 3:
        Navigator.of(context).pushNamedAndRemoveUntil(Routes.profile, (route) => false);
        break;
    }
  }

  Future<void> _showAddWorkoutDialog() async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    final durationController = TextEditingController();
    final difficultyController = TextEditingController(text: '1');
    final exercisesController = TextEditingController();

    final workoutData = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Add Workout'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Workout name',
                      prefixIcon: Icon(Icons.fitness_center),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter a workout name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextFormField(
                    controller: descriptionController,
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      prefixIcon: Icon(Icons.description),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter a short description';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextFormField(
                    controller: durationController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Duration (minutes)',
                      prefixIcon: Icon(Icons.schedule),
                    ),
                    validator: (value) {
                      final duration = int.tryParse(value?.trim() ?? '');
                      if (duration == null || duration <= 0) {
                        return 'Enter a valid duration';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextFormField(
                    controller: difficultyController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Difficulty (1-5)',
                      prefixIcon: Icon(Icons.trending_up),
                    ),
                    validator: (value) {
                      final difficulty = int.tryParse(value?.trim() ?? '');
                      if (difficulty == null || difficulty < 1 || difficulty > 5) {
                        return 'Choose a difficulty from 1 to 5';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextFormField(
                    controller: exercisesController,
                    maxLines: 3,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Exercises',
                      hintText: 'Push Ups, Squats, Plank',
                      prefixIcon: Icon(Icons.list_alt),
                    ),
                    validator: (value) {
                      final exercises = (value ?? '')
                          .split(',')
                          .map((exercise) => exercise.trim())
                          .where((exercise) => exercise.isNotEmpty)
                          .toList();
                      if (exercises.isEmpty) {
                        return 'Add at least one exercise';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) {
                  return;
                }

                Navigator.pop(dialogContext, {
                  'name': nameController.text.trim(),
                  'description': descriptionController.text.trim(),
                  'duration': int.parse(durationController.text.trim()),
                  'difficulty': int.parse(difficultyController.text.trim()),
                  'exercises': exercisesController.text
                      .split(',')
                      .map((exercise) => exercise.trim())
                      .where((exercise) => exercise.isNotEmpty)
                      .toList(),
                });
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    Future.delayed(const Duration(milliseconds: 300), () {
      nameController.dispose();
      descriptionController.dispose();
      durationController.dispose();
      difficultyController.dispose();
      exercisesController.dispose();
    });

    if (workoutData == null || !mounted) {
      return;
    }

    final success = await context.read<WorkoutProvider>().addWorkout(
          name: workoutData['name'] as String,
          description: workoutData['description'] as String,
          duration: workoutData['duration'] as int,
          difficulty: workoutData['difficulty'] as int,
          exercises: (workoutData['exercises'] as List<dynamic>).cast<String>(),
        );

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Workout added' : 'Unable to add workout',
        ),
      ),
    );
  }

  Future<void> _deleteWorkout(WorkoutModel workout) async {
    final shouldDelete = await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              title: const Text('Delete Workout'),
              content: Text('Remove "${workout.name}" from your workout list?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('Delete'),
                ),
              ],
            );
          },
        ) ??
        false;

    if (!shouldDelete || !mounted) {
      return;
    }

    final success =
        await context.read<WorkoutProvider>().deleteWorkout(workout.id);

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Workout deleted' : 'Unable to delete workout',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text('Workouts'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddWorkoutDialog,
          ),
        ],
      ),
      body: SafeArea(
        child: Consumer<WorkoutProvider>(
          builder: (context, workoutProvider, _) {
            final workouts = workoutProvider.workouts;

            if (workoutProvider.isLoading && workouts.isEmpty) {
              return const Center(child: LoadingWidget());
            }

            if (workouts.isEmpty) {
              return Center(
                child: EmptyStateWidget(
                  icon: Icons.fitness_center,
                  title: 'No Workouts Yet',
                  message: 'Add your first workout to start sharing progress across the app',
                  actionLabel: 'Add Workout',
                  onAction: _showAddWorkoutDialog,
                ),
              );
            }

            return ListView.builder(
              padding: EdgeInsets.only(
                left: AppSpacing.lg,
                right: AppSpacing.lg,
                top: AppSpacing.lg,
                bottom: 120 + bottomInset, // overflow-safe without UI change
              ),
              itemCount: workouts.length,
              itemBuilder: (context, index) {
                final workout = workouts[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                  child: _WorkoutCard(
                    workout: workout,
                    onTap: () {
                      context.read<WorkoutProvider>().selectWorkout(workout);
                      Navigator.of(context).pushNamed(
                        Routes.exerciseDetails,
                        arguments: workout.id,
                      );
                    },
                    onDelete: () => _deleteWorkout(workout),
                  ),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddWorkoutDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add Workout'),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _selectedIndex,
        onTap: _onNavItemTapped,
      ),
    );
  }
}

class _WorkoutCard extends StatelessWidget {
  final WorkoutModel workout;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _WorkoutCard({
    required this.workout,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CustomCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        workout.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        workout.description,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline),
                      tooltip: 'Delete workout',
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Theme.of(context).primaryColor,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Icon(
                  Icons.schedule,
                  size: 16,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  '${workout.duration} min',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(width: AppSpacing.lg),
                BadgeWidget(
                  label: 'Level ${workout.difficulty}',
                  icon: Icons.trending_up,
                  size: 12,
                ),
                const Spacer(),
                Text(
                  '${workout.exercises.length} exercises',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}