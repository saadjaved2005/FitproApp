import 'package:flutter/material.dart';

class CacheEntry {
  final dynamic data;
  final DateTime timestamp;
  final Duration duration;

  CacheEntry({
    required this.data,
    required this.timestamp,
    required this.duration,
  });

  bool get isExpired {
    return DateTime.now().difference(timestamp) > duration;
  }
}

class CacheManager {
  static final CacheManager _instance = CacheManager._internal();
  final Map<String, CacheEntry> _cache = {};
  final Duration _defaultCacheDuration = const Duration(hours: 1);

  factory CacheManager() {
    return _instance;
  }

  CacheManager._internal();

  // Set cache
  void set(
    String key,
    dynamic value, {
    Duration? duration,
  }) {
    _cache[key] = CacheEntry(
      data: value,
      timestamp: DateTime.now(),
      duration: duration ?? _defaultCacheDuration,
    );
    debugPrint('[CacheManager] Cached: $key');
  }

  // Get cache
  dynamic get(String key) {
    final entry = _cache[key];
    if (entry == null) {
      debugPrint('[CacheManager] Cache miss: $key');
      return null;
    }

    if (entry.isExpired) {
      _cache.remove(key);
      debugPrint('[CacheManager] Cache expired: $key');
      return null;
    }

    debugPrint('[CacheManager] Cache hit: $key');
    return entry.data;
  }

  // Clear specific cache
  void clear(String key) {
    _cache.remove(key);
    debugPrint('[CacheManager] Cleared: $key');
  }

  // Clear all cache
  void clearAll() {
    _cache.clear();
    debugPrint('[CacheManager] Cleared all cache');
  }

  // Get cache size
  int get cacheSize => _cache.length;

  // Remove expired entries
  void removeExpired() {
    _cache.removeWhere((key, entry) => entry.isExpired);
    debugPrint('[CacheManager] Removed expired entries');
  }
}