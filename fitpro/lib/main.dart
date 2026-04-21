import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'config/theme.dart';
import 'config/routes.dart';
import 'services/storage_service.dart';
import 'services/user_sync_service.dart';
import 'providers/auth_provider.dart';
import 'providers/workout_provider.dart';
import 'providers/app_provider.dart';
import 'providers/achievement_provider.dart';
import 'providers/meal_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/daily_goal_provider.dart';
import 'providers/step_provider.dart';
import 'utils/network_connectivity.dart';
import 'utils/logger.dart';
import 'widgets/network_status_widget.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Only do minimum blocking init before runApp
  try {
    await StorageService.init();
  } catch (e) {
    debugPrint('Storage init failed: $e');
  }

  runApp(const FitproApp());
}

class FitproApp extends StatefulWidget {
  const FitproApp({Key? key}) : super(key: key);

  @override
  State<FitproApp> createState() => _FitproAppState();
}

class _FitproAppState extends State<FitproApp> {
  late NetworkConnectivity _networkConnectivity;
  final Logger _logger = Logger();
  bool _backgroundInitStarted = false;

  @override
  void initState() {
    super.initState();
    _networkConnectivity = NetworkConnectivity();
    _networkConnectivity.startMonitoring();
    _logger.info('NetworkConnectivity monitoring started');

    // Defer heavy startup work until after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startBackgroundInitialization();
    });
  }

  Future<void> _startBackgroundInitialization() async {
    if (_backgroundInitStarted) return;
    _backgroundInitStarted = true;

    _logger.info('🚀 Fitpro background initialization started');

    // Run independently so one failure doesn't block others
    unawaited(_safeTask(() async {
      final startupUserId = StorageService.getCurrentUserId();
      if (startupUserId.isNotEmpty) {
        await UserSyncService.syncUserData(startupUserId);
        _logger.info('✅ Startup user sync completed for userId=$startupUserId');
      }
    }, taskName: 'Startup sync'));

    unawaited(_safeTask(() async {
      await context.read<MealProvider>().initialize();
      _logger.info('✅ MealProvider initialized');
    }, taskName: 'MealProvider init'));

    unawaited(_safeTask(() async {
      await context.read<WorkoutProvider>().initialize();
      _logger.info('✅ WorkoutProvider initialized');
    }, taskName: 'WorkoutProvider init'));

    unawaited(_safeTask(() async {
      await context.read<DailyGoalProvider>().initialize();
      _logger.info('✅ DailyGoalProvider initialized');
    }, taskName: 'DailyGoalProvider init'));

    unawaited(_safeTask(() async {
      await context.read<StepProvider>().initialize();
      _logger.info('✅ StepProvider initialized');
    }, taskName: 'StepProvider init'));
  }

  Future<void> _safeTask(
    Future<void> Function() task, {
    required String taskName,
  }) async {
    try {
      await task();
    } catch (e) {
      _logger.error('❌ $taskName failed', e);
    }
  }

  @override
  void dispose() {
    _networkConnectivity.stopMonitoring();
    _logger.info('App disposed');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(
          create: (_) => WorkoutProvider(),
          lazy: false,
        ),
        ChangeNotifierProvider(
          create: (_) => MealProvider(),
          lazy: false,
        ),
        ChangeNotifierProvider(create: (_) => AchievementProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(
          create: (_) => DailyGoalProvider(),
          lazy: false,
        ),
        ChangeNotifierProvider(
          create: (_) => StepProvider(),
          lazy: false,
        ),
        StreamProvider<bool>(
          create: (_) => _networkConnectivity.onConnectivityChanged,
          initialData: true,
          catchError: (_, __) => true,
        ),
      ],
      child: Consumer<AppProvider>(
        builder: (context, appProvider, _) {
          return MaterialApp(
            title: 'Fitpro - Fitness Tracker',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: appProvider.flutterThemeMode,
            debugShowCheckedModeBanner: false,
            initialRoute: Routes.splash,
            routes: Routes.getRoutes(),
            onGenerateRoute: Routes.onGenerateRoute,
            builder: (context, child) {
              final safeChild = child ?? const SizedBox.shrink();
              return NetworkStatusWidget(child: safeChild);
            },
          );
        },
      ),
    );
  }
}

class ErrorApp extends StatelessWidget {
  const ErrorApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.error_outline, size: 64, color: Colors.red),
                  SizedBox(height: 16),
                  Text(
                    'Error initializing app',
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Please restart the app',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}