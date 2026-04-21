import 'dart:convert';

import '../models/user_model.dart';
import 'api_client.dart';
import 'storage_service.dart';

class ProfileService {
  static Future<UserModel?> fetchProfile() async {
    try {
      final response = await ApiClient.get('/api/profile');
      final payload = Map<String, dynamic>.from(
        response['data'] as Map? ?? <String, dynamic>{},
      );
      final user = UserModel.fromJson(payload);
      await _persistUser(user);
      return user;
    } catch (_) {
      final userData = StorageService.getUserData();
      if (userData == null || userData.isEmpty) {
        return null;
      }
      return UserModel.fromJson(jsonDecode(userData));
    }
  }

  static Future<UserModel> updateProfile(UserModel user) async {
    try {
      final response = await ApiClient.put(
        '/api/profile',
        body: user.toJson(),
      );
      final payload = Map<String, dynamic>.from(
        response['data'] as Map? ?? user.toJson(),
      );
      final savedUser = UserModel.fromJson(payload);
      await _persistUser(savedUser);
      return savedUser;
    } catch (_) {
      await _persistUser(user);
      return user;
    }
  }

  static Future<void> _persistUser(UserModel user) async {
    await StorageService.setUserData(jsonEncode(user.toJson()));
    await StorageService.setUserName(user.name);
    await StorageService.setUserEmail(user.email);
    await StorageService.setUserWeight(user.weight);
    await StorageService.setUserGoal(user.fitnessGoal);
  }
}
