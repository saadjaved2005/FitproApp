import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../config/api_config.dart';
import '../models/user_model.dart';
import 'api_client.dart';
import 'storage_service.dart';
import 'workout_service.dart';
import 'user_sync_service.dart';

class AuthService {
  static String _normalizeEmail(String email) => email.trim().toLowerCase();
  static String _normalizePassword(String password) => password.trim();
  static String _normalizeName(String name) => name.trim();

  static Future<({bool success, String message, UserModel? user})> login({
    required String email,
    required String password,
  }) async {
    try {
      final normalizedEmail = _normalizeEmail(email);
      final normalizedPassword = _normalizePassword(password);

      if (normalizedEmail.isEmpty || normalizedPassword.isEmpty) {
        return (
          success: false,
          message: 'Email and password are required',
          user: null,
        );
      }

      final response = await ApiClient.post(
        '/api/auth/login',
        body: {'email': normalizedEmail, 'password': normalizedPassword},
      );

      final payload = Map<String, dynamic>.from(
        response['data'] as Map? ?? <String, dynamic>{},
      );

      final userMap = Map<String, dynamic>.from(
        payload['user'] as Map? ?? <String, dynamic>{},
      );

      if (userMap.isEmpty) {
        return (
          success: false,
          message: 'Invalid server response. User data missing.',
          user: null,
        );
      }

      final user = UserModel.fromJson(userMap);

      final token = payload['token']?.toString() ?? '';
      if (token.isEmpty) {
        return (
          success: false,
          message: 'Invalid server response. Token missing.',
          user: null,
        );
      }

      // CRITICAL: persist auth context first
      await _saveAuthData(token: token, user: user);

      // Extra safety: ensure auth-visible flags are definitely set
      await StorageService.setAuthToken(token);
      await StorageService.setUserData(jsonEncode(user.toJson()));
      await StorageService.setUserLoggedIn(true);

      await WorkoutService.clearGuestData();

      // Sync after auth is persisted
      await UserSyncService.syncUserData(
        user.id,
        syncMeals: true,
        syncWorkouts: true,
      );

      return (success: true, message: 'Login successful', user: user);
    } on ApiException catch (e) {
      String errorMsg = e.message;
      if (e.statusCode == 401) {
        errorMsg = 'Invalid email or password. Please check your details.';
      } else if (e.statusCode == 400) {
        errorMsg = 'Email and password are required';
      }
      return (success: false, message: errorMsg, user: null);
    } on TimeoutException {
      return (
        success: false,
        message:
            'Could not reach any configured server within 30s. Tried: ${ApiConfig.baseUrls.join(', ')}',
        user: null,
      );
    } on SocketException {
      return (
        success: false,
        message:
            'Network connection failed. Tried: ${ApiConfig.baseUrls.join(', ')}.',
        user: null,
      );
    } on http.ClientException {
      return (
        success: false,
        message: 'Could not reach server (browser/network blocked request).',
        user: null,
      );
    } catch (e) {
      return (success: false, message: 'Login failed: $e', user: null);
    }
  }

  static Future<({bool success, String message, UserModel? user})> signup({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    try {
      final normalizedName = _normalizeName(name);
      final normalizedEmail = _normalizeEmail(email);
      final normalizedPassword = _normalizePassword(password);
      final normalizedConfirmPassword = _normalizePassword(confirmPassword);

      if (normalizedName.isEmpty ||
          normalizedEmail.isEmpty ||
          normalizedPassword.isEmpty) {
        return (success: false, message: 'All fields are required', user: null);
      }
      if (normalizedPassword != normalizedConfirmPassword) {
        return (success: false, message: 'Passwords do not match', user: null);
      }
      if (normalizedPassword.length < 6) {
        return (
          success: false,
          message: 'Password must be at least 6 characters',
          user: null,
        );
      }

      final response = await ApiClient.post(
        '/api/auth/signup',
        body: {
          'name': normalizedName,
          'email': normalizedEmail,
          'password': normalizedPassword
        },
      );

      final payload = Map<String, dynamic>.from(
        response['data'] as Map? ?? <String, dynamic>{},
      );

      final userMap = Map<String, dynamic>.from(
        payload['user'] as Map? ?? <String, dynamic>{},
      );

      if (userMap.isEmpty) {
        return (
          success: false,
          message: 'Invalid server response. User data missing.',
          user: null,
        );
      }

      final user = UserModel.fromJson(userMap);

      final token = payload['token']?.toString() ?? '';
      if (token.isEmpty) {
        return (
          success: false,
          message: 'Invalid server response. Token missing.',
          user: null,
        );
      }

      await _saveAuthData(token: token, user: user);

      // Extra safety
      await StorageService.setAuthToken(token);
      await StorageService.setUserData(jsonEncode(user.toJson()));
      await StorageService.setUserLoggedIn(true);

      await UserSyncService.syncUserData(
        user.id,
        syncMeals: true,
        syncWorkouts: true,
      );

      return (success: true, message: 'Signup successful', user: user);
    } catch (e) {
      return (success: false, message: 'Signup failed: $e', user: null);
    }
  }

  static Future<({bool success, String message, UserModel? user})> guestLogin() async {
    try {
      final user = UserModel(
        id: 'guest_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Guest User',
        email: 'guest@fitpro.app',
        weight: 0.0,
        fitnessGoal: 'Explore',
        createdAt: DateTime.now(),
      );

      await _saveAuthData(
        token: 'guest_token_${DateTime.now().millisecondsSinceEpoch}',
        user: user,
      );

      return (success: true, message: 'Guest login successful', user: user);
    } catch (e) {
      return (success: false, message: 'Guest login failed: $e', user: null);
    }
  }

  static Future<({bool success, String message})> forgotPassword({
    required String email,
  }) async {
    try {
      final normalizedEmail = _normalizeEmail(email);
      if (normalizedEmail.isEmpty) {
        return (success: false, message: 'Email is required');
      }

      final response = await ApiClient.post(
        '/api/auth/forgot-password',
        body: {'email': normalizedEmail},
      );
      final message =
          response['message']?.toString() ?? 'Password reset request received';
      return (success: true, message: message);
    } catch (e) {
      return (success: false, message: 'Failed to send reset link: $e');
    }
  }

  static Future<bool> logout() async {
    try {
      await WorkoutService.clearGuestData();
      await StorageService.clearAll();
      return true;
    } catch (_) {
      return false;
    }
  }

  static bool isAuthenticated() => StorageService.getUserLoggedIn();

  static UserModel? getCurrentUser() {
    try {
      final userData = StorageService.getUserData();
      if (userData != null) return UserModel.fromJson(jsonDecode(userData));
      return null;
    } catch (_) {
      return null;
    }
  }

  static Future<void> _saveAuthData({
    required String token,
    required UserModel user,
  }) async {
    await StorageService.setAuthToken(token);
    await StorageService.setUserData(jsonEncode(user.toJson()));
    await StorageService.setUserLoggedIn(true);
    await StorageService.setUserName(user.name);
    await StorageService.setUserEmail(user.email);
    await StorageService.setUserWeight(user.weight);
    await StorageService.setUserGoal(user.fitnessGoal);
  }

  static Future<bool> refreshToken() async {
    try {
      final response = await ApiClient.get('/api/profile');
      return response['data'] is Map<String, dynamic>;
    } catch (_) {
      return false;
    }
  }
}