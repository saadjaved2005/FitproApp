import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../models/exercise_model.dart';
import '../../models/workout_model.dart';
import '../../providers/workout_provider.dart';
import '../../widgets/reusable_widgets.dart';

class ExerciseDetailsScreen extends StatefulWidget {
  final String workoutId;

  const ExerciseDetailsScreen({
    Key? key,
    required this.workoutId,
  }) : super(key: key);

  @override
  State<ExerciseDetailsScreen> createState() => _ExerciseDetailsScreenState();
}

class _ExerciseDetailsScreenState extends State<ExerciseDetailsScreen> {
  late List<ExerciseModel> exercises;
  WorkoutModel? _workout;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final workoutProvider = context.read<WorkoutProvider>();
      final workout = workoutProvider.getWorkoutById(widget.workoutId) ??
          workoutProvider.activeWorkout;

      if (!mounted) {
        return;
      }

      setState(() {
        _workout = workout;
        exercises = _buildExercises(workout);
      });
    });
    exercises = [];
  }

  List<ExerciseModel> _buildExercises(WorkoutModel? workout) {
    if (workout == null || workout.exercises.isEmpty) {
      return [];
    }

    return List<ExerciseModel>.generate(
      workout.exercises.length,
      (index) => ExerciseModel(
        id: '${workout.id}_${index + 1}',
        name: workout.exercises[index],
        sets: workout.difficulty + 2,
        reps: 8 + (workout.difficulty * 2),
        restSeconds: 30 + ((workout.difficulty - 1) * 15),
        instructions:
            'Complete each rep with control and maintain steady breathing.',
        imageUrl: workout.imageUrl,
      ),
    );
  }

  void _nextExercise() {
    if (_currentIndex < exercises.length - 1) {
      setState(() => _currentIndex++);
    }
  }

  void _previousExercise() {
    if (_currentIndex > 0) {
      setState(() => _currentIndex--);
    }
  }

  void _startTimer() {
    if (_workout != null) {
      context.read<WorkoutProvider>().selectWorkout(_workout);
    }
    Navigator.of(context).pushNamed(Routes.timer);
  }

  @override
  Widget build(BuildContext context) {
    if (_workout == null || exercises.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Exercise Details'),
        ),
        body: const EmptyStateWidget(
          icon: Icons.fitness_center,
          title: 'Workout Not Found',
          message: 'Select a workout from the workout tab to view its exercises.',
        ),
      );
    }

    final exercise = exercises[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(_workout!.name),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Container
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                gradient: Brightness.light == Theme.of(context).brightness
                    ? AppColors.primaryGradientLight
                    : AppColors.primaryGradientDark,
              ),
              child: ClipRRect(
                child: Image.asset(
                  'assets/images/w1.png',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Icon(
                    Icons.image,
                    size: 100,
                    color: Colors.white.withOpacity(0.3),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Exercise Name
                  Text(
                    exercise.name,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    _workout!.description,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Exercise Details Card
                  CustomCard(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _InfoColumn(
                          label: 'Sets',
                          value: '${exercise.sets}',
                          icon: Icons.repeat,
                        ),
                        _InfoColumn(
                          label: 'Reps',
                          value: '${exercise.reps}',
                          icon: Icons.fitness_center,
                        ),
                        _InfoColumn(
                          label: 'Rest',
                          value: '${exercise.restSeconds}s',
                          icon: Icons.access_time,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Instructions
                  Text(
                    'Instructions',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CustomCard(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Text(
                      exercise.instructions,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // Action Buttons
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _startTimer,
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                      ),
                      child: const Text('Start Exercise'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Navigation Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed:
                              _currentIndex > 0 ? _previousExercise : null,
                          icon: const Icon(Icons.arrow_back),
                          label: const Text('Previous'),
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppRadius.md),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _currentIndex < exercises.length - 1
                              ? _nextExercise
                              : null,
                          icon: const Icon(Icons.arrow_forward),
                          label: const Text('Next'),
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppRadius.md),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Exercise counter
                  const SizedBox(height: AppSpacing.lg),
                  Center(
                    child: Text(
                      'Exercise ${_currentIndex + 1} of ${exercises.length}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoColumn extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _InfoColumn({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(
          icon,
          size: 24,
          color: Theme.of(context).primaryColor,
        ),
        const SizedBox(height: AppSpacing.md),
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
