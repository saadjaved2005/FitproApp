import 'package:flutter/foundation.dart';

class PerformanceMetric {
  final String name;
  final DateTime startTime;
  late final DateTime endTime;
  late final Duration duration;

  PerformanceMetric({required this.name, required this.startTime});

  void end() {
    endTime = DateTime.now();
    duration = endTime.difference(startTime);
  }

  String get summary => '$name: ${duration.inMilliseconds}ms';
}

class PerformanceMonitor {
  static final PerformanceMonitor _instance = PerformanceMonitor._internal();
  final Map<String, PerformanceMetric> _metrics = {};

  factory PerformanceMonitor() {
    return _instance;
  }

  PerformanceMonitor._internal();

  // Start measuring
  void start(String name) {
    _metrics[name] = PerformanceMetric(
      name: name,
      startTime: DateTime.now(),
    );
    if (kDebugMode) {
      debugPrint('[PerformanceMonitor] Started: $name');
    }
  }

  // End measuring
  Duration? end(String name) {
    final metric = _metrics[name];
    if (metric != null) {
      metric.end();
      if (kDebugMode) {
        debugPrint('[PerformanceMonitor] ${metric.summary}');
      }
      return metric.duration;
    }
    return null;
  }

  // Get metric
  PerformanceMetric? getMetric(String name) => _metrics[name];

  // Get all metrics
  Map<String, PerformanceMetric> getAllMetrics() => Map.unmodifiable(_metrics);

  // Clear metrics
  void clear() {
    _metrics.clear();
    if (kDebugMode) {
      debugPrint('[PerformanceMonitor] Cleared all metrics');
    }
  }

  // Get summary
  String getSummary() {
    final buffer = StringBuffer('Performance Summary:\n');
    for (final metric in _metrics.values) {
      buffer.writeln(metric.summary);
    }
    return buffer.toString();
  }
}