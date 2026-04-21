import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../../utils/logger.dart';
import '../../utils/performance_monitor.dart';
import '../../utils/cache_manager.dart';

class DebugScreen extends StatefulWidget {
  const DebugScreen({Key? key}) : super(key: key);

  @override
  State<DebugScreen> createState() => _DebugScreenState();
}

class _DebugScreenState extends State<DebugScreen> {
  late Logger _logger;
  late PerformanceMonitor _performanceMonitor;
  late CacheManager _cacheManager;

  @override
  void initState() {
    super.initState();
    _logger = Logger();
    _performanceMonitor = PerformanceMonitor();
    _cacheManager = CacheManager();
  }

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) {
      return const Scaffold(
        body: Center(
          child: Text('Debug Screen only available in debug mode'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Debug Menu'),
      ),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Logs'),
            subtitle: Text('${_logger.getLogs().length} logs'),
            onTap: () => _showLogs(),
          ),
          ListTile(
            title: const Text('Performance Metrics'),
            subtitle: Text('${_performanceMonitor.getAllMetrics().length} metrics'),
            onTap: () => _showMetrics(),
          ),
          ListTile(
            title: const Text('Cache'),
            subtitle: Text('${_cacheManager.cacheSize} items'),
            onTap: () => _showCache(),
          ),
          const Divider(),
          ListTile(
            title: const Text('Clear Logs'),
            onTap: () {
              _logger.clearLogs();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Logs cleared')),
              );
            },
          ),
          ListTile(
            title: const Text('Clear Cache'),
            onTap: () {
              _cacheManager.clearAll();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cache cleared')),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showLogs() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logs'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            children: _logger.getLogs()
                .map((log) => Text(log, style: const TextStyle(fontSize: 10)))
                .toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showMetrics() {
    final metrics = _performanceMonitor.getAllMetrics();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Performance Metrics'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            children: metrics.values
                .map((metric) => Text(metric.summary))
                .toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showCache() {
    final cacheManager = CacheManager();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cache Info'),
        content: Text('Cache size: ${cacheManager.cacheSize} items'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}