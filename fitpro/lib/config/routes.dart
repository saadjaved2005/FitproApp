import 'package:flutter/material.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/workouts/workouts_screen.dart';
import '../screens/exercise_details/exercise_details_screen.dart';
import '../screens/timer/timer_screen.dart';
import '../screens/progress/progress_screen.dart';
import '../screens/meals/meals_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/achievements/achievements_screen.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/settings/settings_screen.dart';

class Routes {
  // Route Names
  static const String splash = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot_password';
  static const String home = '/home';
  static const String workouts = '/workouts';
  static const String exerciseDetails = '/exercise_details';
  static const String timer = '/timer';
  static const String progress = '/progress';
  static const String meals = '/meals';
  static const String profile = '/profile';
  static const String achievements = '/achievements';
  static const String notifications = '/notifications';
  static const String settings = '/settings';

  static Map<String, WidgetBuilder> getRoutes() {
    return {
      splash: (context) => const SplashScreen(),
      login: (context) => const LoginScreen(),
      signup: (context) => const SignupScreen(),
      forgotPassword: (context) => const ForgotPasswordScreen(),
      home: (context) => const HomeScreen(),
      workouts: (context) => const WorkoutsScreen(),
      timer: (context) => const TimerScreen(),
      progress: (context) => const ProgressScreen(),
      meals: (context) => const MealsScreen(),
      profile: (context) => const ProfileScreen(),
      achievements: (context) => const AchievementsScreen(),
      notifications: (context) => const NotificationsScreen(),
      settings: (context) => const SettingsScreen(),
    };
  }

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case exerciseDetails:
        final workoutId = settings.arguments as String?;
        return MaterialPageRoute(
          builder: (context) => ExerciseDetailsScreen(workoutId: workoutId ?? ''),
        );
      default:
        return MaterialPageRoute(
          builder: (context) => const SplashScreen(),
        );
    }
  }
}
