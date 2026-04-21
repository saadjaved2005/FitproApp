import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../config/api_config.dart';
import 'storage_service.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiClient {
  static Uri _buildUri(
    String baseUrl,
    String path, [
    Map<String, dynamic>? queryParameters,
  ]) {
    String normalizedPath = path.startsWith('/') ? path : '/$path';
    final baseUri = Uri.parse(baseUrl);

    // Prevent /api/api/* when base URL already includes the API prefix.
    if (baseUri.path.endsWith('/api') && normalizedPath.startsWith('/api/')) {
      normalizedPath = normalizedPath.substring(4);
    }

    final uri = baseUri.replace(
      path: _joinPaths(baseUri.path, normalizedPath),
    );
    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }

    return uri.replace(
      queryParameters: queryParameters.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
    );
  }

  static String _joinPaths(String basePath, String endpointPath) {
    final normalizedBase = basePath.endsWith('/')
        ? basePath.substring(0, basePath.length - 1)
        : basePath;
    final normalizedEndpoint = endpointPath.startsWith('/')
        ? endpointPath
        : '/$endpointPath';

    final joined = '$normalizedBase$normalizedEndpoint';
    return joined.isEmpty ? '/' : joined;
  }

  static Future<Map<String, String>> _buildHeaders() async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    final token = StorageService.getAuthToken();
    if (token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  static Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final headers = await _buildHeaders();
    return _sendWithBaseUrlFallback((baseUrl) {
      return http
          .get(_buildUri(baseUrl, path, queryParameters), headers: headers)
          .timeout(AppConfig.connectionTimeout);
    });
  }

  static Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final headers = await _buildHeaders();
    final encodedBody = jsonEncode(body ?? <String, dynamic>{});

    return _sendWithBaseUrlFallback((baseUrl) {
      final uri = _buildUri(baseUrl, path);
      print('🌐 POST 📤 Sending request to: $uri');
      print('📋 Headers: $headers');
      print('📝 Body: $encodedBody');

      return http
          .post(
            uri,
            headers: headers,
            body: encodedBody,
          )
          .timeout(AppConfig.connectionTimeout);
    });
  }

  static Future<dynamic> put(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final headers = await _buildHeaders();
    return _sendWithBaseUrlFallback((baseUrl) {
      return http
          .put(
            _buildUri(baseUrl, path),
            headers: headers,
            body: jsonEncode(body ?? <String, dynamic>{}),
          )
          .timeout(AppConfig.connectionTimeout);
    });
  }

  static Future<dynamic> delete(String path) async {
    final headers = await _buildHeaders();
    return _sendWithBaseUrlFallback((baseUrl) {
      return http
          .delete(
            _buildUri(baseUrl, path),
            headers: headers,
          )
          .timeout(AppConfig.connectionTimeout);
    });
  }

  static Future<dynamic> _sendWithBaseUrlFallback(
    Future<http.Response> Function(String baseUrl) sender,
  ) async {
    final candidates = ApiConfig.baseUrls.toSet().toList();
    Object? lastError;

    for (var i = 0; i < candidates.length; i++) {
      final baseUrl = candidates[i];
      try {
        final response = await sender(baseUrl);
        final hasNext = i < candidates.length - 1;
        if (_shouldRetryResponseStatus(response.statusCode) && hasNext) {
          print(
            '⚠️ $baseUrl returned ${response.statusCode}, trying next base URL...',
          );
          continue;
        }

        return _handleResponse(response);
      } catch (error) {
        final canRetry = _isRetryableConnectionError(error);
        final hasNext = i < candidates.length - 1;
        if (!canRetry || !hasNext) {
          rethrow;
        }

        lastError = error;
        print('⚠️ Request failed on $baseUrl, trying next base URL...');
      }
    }

    if (lastError != null) {
      throw lastError;
    }

    throw ApiException('No API base URLs configured');
  }

  static bool _isRetryableConnectionError(Object error) {
    if (error is TimeoutException || error is http.ClientException) {
      return true;
    }

    final message = error.toString().toLowerCase();
    return message.contains('failed to fetch') ||
        message.contains('connection refused') ||
        message.contains('socketexception');
  }

  static bool _shouldRetryResponseStatus(int statusCode) {
    return statusCode == 404 || statusCode >= 500;
  }

  static dynamic _tryDecodeJson(String raw) {
    try {
      return jsonDecode(raw);
    } catch (_) {
      return null;
    }
  }

  static dynamic _handleResponse(http.Response response) {
    print(
      '🔍 _handleResponse: Status=${response.statusCode}, Body length=${response.body.length}',
    );

    final rawBody = response.body.trim();
    final hasBody = rawBody.isNotEmpty;
    final decodedBody = hasBody ? _tryDecodeJson(rawBody) : null;

    if (response.statusCode >= 200 && response.statusCode < 300) {
      print('✅ Success response: $decodedBody');
      return decodedBody ?? <String, dynamic>{};
    }

    String errorMessage = 'Request failed';
    if (decodedBody is Map<String, dynamic>) {
      errorMessage = decodedBody['error']?.toString() ??
          decodedBody['message']?.toString() ??
          'Request failed';
    } else if (hasBody) {
      errorMessage = rawBody;
    }

    print(
      '❌ Error response: statusCode=${response.statusCode}, message=$errorMessage',
    );
    throw ApiException(
      errorMessage,
      statusCode: response.statusCode,
    );
  }
}