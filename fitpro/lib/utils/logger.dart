import 'package:flutter/foundation.dart';

enum LogLevel { debug, info, warning, error }

class Logger {
  static final Logger _instance = Logger._internal();
  final List<String> _logs = [];
  static const int _maxLogs = 100;

  factory Logger() {
    return _instance;
  }

  Logger._internal();

  void log(
    String message, {
    LogLevel level = LogLevel.info,
    dynamic error,
    StackTrace? stackTrace,
  }) {
    final timestamp = DateTime.now().toString();
    final logMessage = '[$timestamp] [${level.toString().split('.').last.toUpperCase()}] $message';

    _logs.add(logMessage);

    // Keep only last 100 logs
    if (_logs.length > _maxLogs) {
      _logs.removeAt(0);
    }

    if (kDebugMode) {
      debugPrint(logMessage);
      if (error != null) {
        debugPrint('Error: $error');
      }
      if (stackTrace != null) {
        debugPrintStack(stackTrace: stackTrace);
      }
    }
  }

  void debug(String message) => log(message, level: LogLevel.debug);
  void info(String message) => log(message, level: LogLevel.info);
  void warning(String message) => log(message, level: LogLevel.warning);
  void error(String message, [dynamic error, StackTrace? stackTrace]) =>
      log(message, level: LogLevel.error, error: error, stackTrace: stackTrace);

  List<String> getLogs() => List.unmodifiable(_logs);
  void clearLogs() => _logs.clear();
}