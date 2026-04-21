import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../../config/theme.dart';
import '../../providers/workout_provider.dart';
import '../../widgets/reusable_widgets.dart';

class TimerScreen extends StatefulWidget {
  const TimerScreen({Key? key}) : super(key: key);

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  static const int _defaultExerciseSeconds = 60;
  static const int _restSeconds = 30;

  Timer? _timer;
  int _remainingSeconds = _defaultExerciseSeconds;
  int _totalSeconds = 0;
  bool _isRunning = false;
  bool _isResting = false;
  int _completedSets = 0;
  double _caloriesBurned = 0;

  @override
  void initState() {
    super.initState();
    final exerciseSeconds = _getExerciseDurationSeconds();
    _remainingSeconds = exerciseSeconds;
    _totalSeconds = exerciseSeconds;
  }

  int _getExerciseDurationSeconds([dynamic activeWorkout]) {
    final workout =
        activeWorkout ?? context.read<WorkoutProvider>().activeWorkout;
    final minutes = (workout?.duration as int?) ?? 0;
    if (minutes <= 0) {
      return _defaultExerciseSeconds;
    }
    return minutes * 60;
  }

  void _startTimer() {
    if (_isRunning) return;

    _isRunning = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
          if (!_isResting) {
            _caloriesBurned += 0.10;
          }
        } else {
          _timer?.cancel();
          _isRunning = false;
          if (!_isResting) {
            _completedSets++;
            _showSetCompleteDialog();
          }
        }
      });
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  void _resetTimer() {
    _timer?.cancel();
    final nextSeconds =
        _isResting ? _restSeconds : _getExerciseDurationSeconds();
    setState(() {
      _remainingSeconds = nextSeconds;
      _totalSeconds = nextSeconds;
      _isRunning = false;
    });
  }

  void _toggleRest() {
    _pauseTimer();
    final exerciseSeconds = _getExerciseDurationSeconds();
    setState(() {
      _isResting = !_isResting;
      _remainingSeconds = _isResting ? _restSeconds : exerciseSeconds;
      _totalSeconds = _remainingSeconds;
    });
  }

  void _showSetCompleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set Complete!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Set $_completedSets completed'),
            const SizedBox(height: AppSpacing.md),
            Text('Calories burned: ${_caloriesBurned.toStringAsFixed(1)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _resetTimer();
              _toggleRest();
            },
            child: const Text('Rest'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _resetTimer();
            },
            child: const Text('Skip Rest'),
          ),
        ],
      ),
    );
  }

  void _completeWorkout() async {
    final workoutProvider = context.read<WorkoutProvider>();
    final activeWorkout = workoutProvider.activeWorkout;
    final perSetDurationSeconds = _getExerciseDurationSeconds(activeWorkout);
    final calculatedDuration = perSetDurationSeconds * _completedSets;
    final fallbackDurationSeconds = perSetDurationSeconds;
    final scaffoldMessenger = ScaffoldMessenger.maybeOf(context);

    // Return to the previous screen (Exercise Details) immediately.
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }

    try {
      final success = await workoutProvider.completeWorkout(
        workoutId: activeWorkout?.id ?? '',
        workoutName: activeWorkout?.name ?? 'Current Workout',
        durationSeconds: math.max(calculatedDuration, fallbackDurationSeconds),
        caloriesBurned: _caloriesBurned.round(),
      );

      if (success) {
        scaffoldMessenger?.hideCurrentSnackBar();
        scaffoldMessenger?.showSnackBar(
          const SnackBar(content: Text('Workout completed successfully!')),
        );
      } else {
        scaffoldMessenger?.showSnackBar(
          const SnackBar(content: Text('Failed to save workout')),
        );
      }
    } catch (e) {
      scaffoldMessenger?.showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeWorkout = context.watch<WorkoutProvider>().activeWorkout;
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    final timeDisplay =
        '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    final safeTotalSeconds = _totalSeconds <= 0 ? 1 : _totalSeconds;
    final progressValue =
        (1 - (_remainingSeconds / safeTotalSeconds)).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: Text(activeWorkout?.name ?? 'Workout Timer'),
        elevation: 0,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompactHeight = constraints.maxHeight < 760;
            final timerSize = isCompactHeight
                ? math.min(260.0, constraints.maxWidth * 0.72)
                : 300.0;
            final ringSize = timerSize - 20;
            final largeGap = isCompactHeight ? AppSpacing.xl : AppSpacing.huge;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight:
                      math.max(0, constraints.maxHeight - (AppSpacing.xl * 2)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Status Badge
                    BadgeWidget(
                      label: _isResting ? 'Rest Time' : 'Exercise Time',
                      icon: _isResting
                          ? Icons.favorite_border
                          : Icons.local_fire_department,
                    ),
                    SizedBox(height: largeGap),

                    // Timer Display with Progress Ring
                    SizedBox(
                      width: timerSize,
                      height: timerSize,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: Brightness.light ==
                                      Theme.of(context).brightness
                                  ? AppColors.primaryGradientLight
                                  : AppColors.primaryGradientDark,
                              boxShadow: [
                                BoxShadow(
                                  color: Theme.of(context)
                                      .primaryColor
                                      .withOpacity(0.3),
                                  blurRadius: AppElevations.xl,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: ringSize,
                            height: ringSize,
                            child: CircularProgressIndicator(
                              value: progressValue,
                              strokeWidth: 12,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                              backgroundColor: Colors.white.withOpacity(0.2),
                            ),
                          ),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                timeDisplay,
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                activeWorkout == null
                                    ? 'Set ${_completedSets + 1}'
                                    : '${activeWorkout.exercises.length} exercises planned',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      color: Colors.white.withOpacity(0.8),
                                    ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: largeGap),

                    // Stats
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            Text(
                              _completedSets.toString(),
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            Text(
                              'Sets',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            Text(
                              _caloriesBurned.toStringAsFixed(1),
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            Text(
                              'Calories',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: largeGap),

                    // Control Buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton.icon(
                          onPressed: _isRunning ? _pauseTimer : _startTimer,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xl,
                              vertical: AppSpacing.md,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                          ),
                          icon: Icon(
                            _isRunning ? Icons.pause : Icons.play_arrow,
                          ),
                          label: Text(
                            _isRunning ? 'Pause' : 'Start',
                          ),
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        OutlinedButton.icon(
                          onPressed: _resetTimer,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xl,
                              vertical: AppSpacing.md,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                          ),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Reset'),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Rest Toggle
                    OutlinedButton(
                      onPressed: _toggleRest,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xl,
                          vertical: AppSpacing.md,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                      ),
                      child: Text(
                        _isResting ? 'Back to Exercise' : 'Start Rest',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Complete Workout
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _completeWorkout,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                        ),
                        icon: const Icon(Icons.check),
                        label: const Text('Complete Workout'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
