import 'package:flutter/material.dart';
import '../services/storage_service.dart';

enum AppThemeMode { light, dark, system }

class AppProvider extends ChangeNotifier {
  AppThemeMode _themeMode = AppThemeMode.system;
  bool _isOnline = true;
  String _appVersion = '1.0.0';
  DateTime? _lastSyncTime;
  bool _isInitialized = false;

  // Getters
  AppThemeMode get themeMode => _themeMode;
  bool get isOnline => _isOnline;
  String get appVersion => _appVersion;
  DateTime? get lastSyncTime => _lastSyncTime;
  bool get isInitialized => _isInitialized;

  ThemeMode get flutterThemeMode {
    switch (_themeMode) {
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
      case AppThemeMode.system:
        return ThemeMode.system;
    }
  }

  // Initialize app
  Future<void> initialize() async {
    try {
      await _loadAppSettings();
      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Error initializing app: $e');
      _isInitialized = false;
      notifyListeners();
    }
  }

  // Load app settings
  Future<void> _loadAppSettings() async {
    if (StorageService.hasAppThemePreference()) {
      final savedTheme = StorageService.getAppTheme();
      _themeMode = _stringToThemeMode(savedTheme);
    } else if (StorageService.hasDarkModePreference()) {
      _themeMode = StorageService.getDarkMode()
          ? AppThemeMode.dark
          : AppThemeMode.light;
    } else {
      _themeMode = AppThemeMode.system;
    }
    notifyListeners();
  }

  // Set theme mode
  Future<void> setThemeMode(AppThemeMode mode) async {
    _themeMode = mode;
    await StorageService.setAppTheme(_themeModeToString(mode));
    await StorageService.setDarkMode(mode == AppThemeMode.dark);
    notifyListeners();
  }

  // Set online status
  void setOnlineStatus(bool isOnline) {
    if (_isOnline != isOnline) {
      _isOnline = isOnline;
      notifyListeners();

      if (isOnline) {
        _lastSyncTime = DateTime.now();
      }
    }
  }

  // Update last sync time
  void updateLastSyncTime() {
    _lastSyncTime = DateTime.now();
    notifyListeners();
  }

  // Helper methods
  AppThemeMode _stringToThemeMode(String value) {
    switch (value) {
      case 'light':
        return AppThemeMode.light;
      case 'dark':
        return AppThemeMode.dark;
      default:
        return AppThemeMode.system;
    }
  }

  String _themeModeToString(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.light:
        return 'light';
      case AppThemeMode.dark:
        return 'dark';
      case AppThemeMode.system:
        return 'system';
    }
  }

  // Reset app state (for logout)
  Future<void> resetAppState() async {
    _lastSyncTime = null;
    notifyListeners();
  }
}
