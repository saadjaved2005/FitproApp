import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Mobile-only packages (safe to import in Flutter projects;
// logic below avoids using them on web)
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';

class StepProvider extends ChangeNotifier {
  static const String _kSavedDateKey = 'steps_saved_date';
  static const String _kBaselineKey = 'steps_baseline_sensor_value';
  static const String _kTodayStepsKey = 'steps_today_value';

  StreamSubscription<StepCount>? _stepSub;
  Timer? _demoTimer;

  int _todaySteps = 0;
  int _baselineSensorSteps = -1;
  bool _isTracking = false;
  bool _permissionGranted = false;
  bool _isDemoMode = false;
  String? _error;

  int get todaySteps => _todaySteps;
  bool get isTracking => _isTracking;
  bool get permissionGranted => _permissionGranted;
  bool get isDemoMode => _isDemoMode;
  String? get error => _error;

  Future<void> initialize() async {
    await _loadSavedState();
    await startTracking();
  }

  Future<void> _loadSavedState() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _todayString();

    final savedDate = prefs.getString(_kSavedDateKey);
    if (savedDate == today) {
      _baselineSensorSteps = prefs.getInt(_kBaselineKey) ?? -1;
      _todaySteps = prefs.getInt(_kTodayStepsKey) ?? 0;
    } else {
      _baselineSensorSteps = -1;
      _todaySteps = 0;
      await prefs.setString(_kSavedDateKey, today);
      await prefs.setInt(_kTodayStepsKey, 0);
      await prefs.remove(_kBaselineKey);
    }

    notifyListeners();
  }

  Future<void> startTracking() async {
    _error = null;

    // Chrome/Web demo fallback
    if (kIsWeb) {
      _startWebDemoMode();
      return;
    }

    final granted = await _requestPermission();
    _permissionGranted = granted;
    _isDemoMode = false;

    if (!granted) {
      _isTracking = false;
      _error = 'Activity permission denied';
      notifyListeners();
      return;
    }

    await _stepSub?.cancel();
    _stepSub = Pedometer.stepCountStream.listen(
      _onStepEvent,
      onError: (e) {
        _isTracking = false;
        _error = e.toString();
        notifyListeners();
      },
      cancelOnError: false,
    );

    _isTracking = true;
    notifyListeners();
  }

  void _startWebDemoMode() {
    _isDemoMode = true;
    _permissionGranted = true;
    _isTracking = true;
    _error = null;

    _demoTimer?.cancel();
    _demoTimer = Timer.periodic(const Duration(seconds: 2), (_) async {
      await _ensureDailyResetForStoredSteps();
      _todaySteps += 3; // smooth demo increments
      await _saveTodayStepsOnly();
      notifyListeners();
    });

    notifyListeners();
  }

  Future<void> stopTracking() async {
    await _stepSub?.cancel();
    _stepSub = null;
    _demoTimer?.cancel();
    _demoTimer = null;
    _isTracking = false;
    notifyListeners();
  }

  Future<bool> _requestPermission() async {
    final status = await Permission.activityRecognition.request();
    return status.isGranted;
  }

  Future<void> _onStepEvent(StepCount event) async {
    final prefs = await SharedPreferences.getInstance();

    final today = _todayString();
    final savedDate = prefs.getString(_kSavedDateKey);

    // Reset when date changes
    if (savedDate != today) {
      _baselineSensorSteps = -1;
      _todaySteps = 0;
      await prefs.setString(_kSavedDateKey, today);
      await prefs.setInt(_kTodayStepsKey, 0);
      await prefs.remove(_kBaselineKey);
    }

    // Set baseline once for the day
    if (_baselineSensorSteps < 0) {
      _baselineSensorSteps = event.steps;
      await prefs.setInt(_kBaselineKey, _baselineSensorSteps);
      await prefs.setString(_kSavedDateKey, today);
    }

    final calculated = event.steps - _baselineSensorSteps;
    _todaySteps = calculated < 0 ? 0 : calculated;

    await prefs.setInt(_kTodayStepsKey, _todaySteps);
    notifyListeners();
  }

  Future<void> _ensureDailyResetForStoredSteps() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _todayString();
    final savedDate = prefs.getString(_kSavedDateKey);

    if (savedDate != today) {
      _todaySteps = 0;
      _baselineSensorSteps = -1;
      await prefs.setString(_kSavedDateKey, today);
      await prefs.setInt(_kTodayStepsKey, 0);
      await prefs.remove(_kBaselineKey);
    }
  }

  Future<void> _saveTodayStepsOnly() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kSavedDateKey, _todayString());
    await prefs.setInt(_kTodayStepsKey, _todaySteps);
  }

  String _todayString() {
    return DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  @override
  void dispose() {
    _stepSub?.cancel();
    _demoTimer?.cancel();
    super.dispose();
  }
}