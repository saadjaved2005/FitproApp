import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'api_config.dart';

enum Environment { development, staging, production }

class AppConfig {
  // API Base URL - Points to Dart Backend
  static String get _developmentApiBaseUrl {
    if (!kIsWeb && Platform.isAndroid) {
      return const String.fromEnvironment('API_BASE_URL',
          defaultValue: 'http://10.0.2.2:8080');
    }
    return const String.fromEnvironment('API_BASE_URL',
        defaultValue: 'http://localhost:8080');
  }

  static const String _stagingApiBaseUrl =
      'http://192.168.1.100:8080'; // Change to your machine IP
  static const String _productionApiBaseUrl = 'https://api.fitpro.app';

  // Database Configuration (for backend)
  static const String databaseHost = 'localhost';
  static const int databasePort = 3306;
  static const String databaseUser = 'root';
  static const String databasePassword = '';
  static const String databaseName = 'fitpro_db';

  // Environment detection
  static const Environment environment =
      kDebugMode ? Environment.development : Environment.production;

  // Logging
  static const bool enableLogging = kDebugMode;
  static const bool enablePerformanceMonitoring = kDebugMode;
  static const bool enableErrorReporting = !kDebugMode;
  static const bool enableAnalytics = !kDebugMode;

  // API Configuration
  static String get apiBaseUrl {
    return ApiConfig.baseUrl;
  }

  // API Endpoints (matching Dart backend)
  static const String authLoginEndpoint = '/api/auth/login';
  static const String authSignupEndpoint = '/api/auth/signup';

  static const String usersEndpoint = '/api/users';
  static const String userStatsEndpoint = '/api/users/<id>/stats';

  static const String workoutsEndpoint = '/api/workouts';
  static const String exercisesEndpoint = '/api/exercises';

  static const String workoutSessionsEndpoint = '/api/workout-sessions';

  static const String achievementsEndpoint = '/api/achievements';
  static const String userAchievementsEndpoint =
      '/api/users/<userId>/achievements/<achievementId>';

  static const String notificationsEndpoint = '/api/notifications';

  // ✅ ADD THIS - Meals Endpoint
  static const String mealsEndpoint = '/api/meals';

  // Feature flags
  static const bool enableAchievements = true;
  static const bool enableSocialSharing = true;
  static const bool enableOfflineMode = true;
  static const bool enablePushNotifications = true;

  // Cache configuration
  static const Duration defaultCacheDuration = Duration(hours: 1);
  static const int maxCacheSize = 100;

  // Timeout configuration
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Server configuration
  static const int serverPort = 8080;
  static const String serverHost = 'localhost';
  static const String serverHostLan = '192.168.1.12';

  // App versioning
  static const String appVersion = '1.0.0';
  static const int buildNumber = 1;

  // App information
  static const String appName = 'Fitpro';
  static const String appPackage = 'com.fitpro.app';

  // Feature configuration
  static const int maxUploadSize = 10485760; // 10MB
  static const List<String> supportedImageFormats = [
    'jpg',
    'jpeg',
    'png',
    'gif'
  ];

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Rate limiting
  static const int requestsPerMinute = 60;
  static const Duration rateLimitWindow = Duration(minutes: 1);

  // Error handling
  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 2);

  // Logger configuration
  static const String logFilePath = 'logs/app.log';
  static const int maxLogFileSize = 5242880; // 5MB
  static const int maxLogFiles = 5;

  // Authentication
  static const Duration tokenExpirationDuration = Duration(hours: 24);
  static const Duration tokenRefreshThreshold = Duration(hours: 1);

  /// Get environment name
  static String getEnvironmentName() {
    switch (environment) {
      case Environment.development:
        return 'Development';
      case Environment.staging:
        return 'Staging';
      case Environment.production:
        return 'Production';
    }
  }

  /// Get full API URL
  static String getFullUrl(String endpoint) {
    return '$apiBaseUrl$endpoint';
  }

  /// Get API endpoint with ID
  static String getEndpointWithId(String endpoint, String id) {
    return endpoint.replaceAll('<id>', id);
  }

  /// Get API endpoint with parameters
  static String getEndpointWithParams(
      String endpoint, Map<String, String> params) {
    String url = endpoint;
    params.forEach((key, value) {
      url = url.replaceAll('<$key>', value);
    });
    return url;
  }

  /// Check if app is in development mode
  static bool isDevelopment() {
    return environment == Environment.development;
  }

  /// Check if app is in staging mode
  static bool isStaging() {
    return environment == Environment.staging;
  }

  /// Check if app is in production mode
  static bool isProduction() {
    return environment == Environment.production;
  }

  /// Get server URL
  static String getServerUrl({bool useLan = false}) {
    final host = useLan ? serverHostLan : serverHost;
    return 'http://$host:$serverPort';
  }

  /// Log configuration (for debugging)
  static void printConfig() {
    if (kDebugMode) {
      print('''
      ╔════════════════════════════════════════╗
      ║       FITPRO APP CONFIGURATION          ║
      ╠════════════════════════════════════════╣
      ║ Environment: ${getEnvironmentName()}
      ║ API Base URL: $apiBaseUrl
      ║ Database Host: $databaseHost
      ║ Database Port: $databasePort
      ║ Database Name: $databaseName
      ║ App Version: $appVersion (Build #$buildNumber)
      ║ Logging Enabled: $enableLogging
      ║ Performance Monitoring: $enablePerformanceMonitoring
      ╚════════════════════════════════════════╝
      ''');
    }
  }
}
