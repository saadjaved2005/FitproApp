import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

class ApiConfig {
  /// Set this at run time when needed:
  /// flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8080
  /// or
  /// flutter run --dart-define=API_BASE_URLS=http://localhost:8080,http://192.168.1.12:8080
  /// On Android emulator, localhost/127.0.0.1 are rewritten to 10.0.2.2.
  static String get baseUrl {
    return baseUrls.first;
  }

  static List<String> get baseUrls {
    const configured = String.fromEnvironment('API_BASE_URL', defaultValue: '');
    if (configured.isNotEmpty) {
      return _mergeWithDefaults([configured]);
    }

    const configuredList =
        String.fromEnvironment('API_BASE_URLS', defaultValue: '');
    if (configuredList.isNotEmpty) {
      final values = configuredList
          .split(',')
          .map((value) => value.trim())
          .where((value) => value.isNotEmpty)
          .toList();
      if (values.isNotEmpty) {
        return _mergeWithDefaults(values);
      }
    }

    return _defaultBaseUrls;
  }

  static List<String> get _defaultBaseUrls {
    if (kIsWeb) {
      return const ['http://localhost:8080', 'http:// 10.2.204.19:8080','http://192.168.1.12:8080'];
    }

    if (Platform.isAndroid) {
     return const ['http://localhost:8080', 'http:// 10.2.204.19:8080','http://192.168.1.12:8080'];
    }

    return const ['http://localhost:8080', 'http:// 10.2.204.19:8080','http://192.168.1.12:8080'];
  }

  static List<String> _mergeWithDefaults(List<String> values) {
    final normalized = [
      ...values.map(_normalizeBaseUrl),
      ..._defaultBaseUrls,
    ];

    // Preserve order while removing duplicates.
    return normalized.toSet().toList();
  }

  static String _normalizeBaseUrl(String value) {
    final trimmed = value.trim();
    final normalized =
        trimmed.endsWith('/') ? trimmed.substring(0, trimmed.length - 1) : trimmed;

    if (!kIsWeb && Platform.isAndroid) {
      final parsed = Uri.tryParse(normalized);
      if (parsed != null &&
          (parsed.host == 'localhost' || parsed.host == '127.0.0.1')) {
        return parsed.replace(host: '10.0.2.2').toString();
      }
    }

    return normalized;
  }
}