import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config/app_config.dart';
import '../utils/logger.dart';

class HttpClient {
  static final HttpClient _instance = HttpClient._internal();
  final Logger _logger = Logger();

  factory HttpClient() {
    return _instance;
  }

  HttpClient._internal();

  // Get base URL from AppConfig
  String get baseUrl => AppConfig.apiBaseUrl;

  // GET request
  Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      _logger.info('GET: $endpoint');
      
      final url = Uri.parse('$baseUrl$endpoint');
      _logger.debug('Full URL: $url');

      final response = await http
          .get(url)
          .timeout(AppConfig.connectionTimeout, onTimeout: () {
            throw Exception('Request timeout');
          });

      return _handleResponse(response);
    } catch (e) {
      _logger.error('GET Error', e);
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
        'data': null,
      };
    }
  }

  // POST request
  Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      _logger.info('POST: $endpoint');
      _logger.debug('Body: $body');

      final url = Uri.parse('$baseUrl$endpoint');

      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(AppConfig.connectionTimeout, onTimeout: () {
            throw Exception('Request timeout');
          });

      return _handleResponse(response);
    } catch (e) {
      _logger.error('POST Error', e);
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
        'data': null,
      };
    }
  }

  // PUT request
  Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      _logger.info('PUT: $endpoint');
      _logger.debug('Body: $body');

      final url = Uri.parse('$baseUrl$endpoint');

      final response = await http
          .put(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(AppConfig.connectionTimeout, onTimeout: () {
            throw Exception('Request timeout');
          });

      return _handleResponse(response);
    } catch (e) {
      _logger.error('PUT Error', e);
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
        'data': null,
      };
    }
  }

  // DELETE request
  Future<Map<String, dynamic>> delete(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      _logger.info('DELETE: $endpoint');

      final url = Uri.parse('$baseUrl$endpoint');

      final response = await http
          .delete(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(AppConfig.connectionTimeout, onTimeout: () {
            throw Exception('Request timeout');
          });

      return _handleResponse(response);
    } catch (e) {
      _logger.error('DELETE Error', e);
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
        'data': null,
      };
    }
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    _logger.info('Response Status: ${response.statusCode}');

    try {
      final jsonResponse = jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {
          'success': true,
          'message': jsonResponse['message'] ?? 'Success',
          'data': jsonResponse['data'],
        };
      } else if (response.statusCode == 401) {
        return {
          'success': false,
          'message': 'Unauthorized. Please login again.',
          'data': null,
        };
      } else if (response.statusCode == 404) {
        return {
          'success': false,
          'message': jsonResponse['message'] ?? 'Resource not found',
          'data': null,
        };
      } else {
        return {
          'success': false,
          'message': jsonResponse['message'] ?? 'An error occurred',
          'data': null,
        };
      }
    } catch (e) {
      _logger.error('Response parsing error', e);
      return {
        'success': false,
        'message': 'Failed to parse response',
        'data': null,
      };
    }
  }
}