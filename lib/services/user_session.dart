import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import 'api_client.dart';

class UserSession extends ChangeNotifier {
  UserSession._();

  static final UserSession instance = UserSession._();

  UserModel? user;

  void setUser(Map<String, dynamic> json) {
    user = UserModel.fromJson(json);
    notifyListeners();
  }

  Future<bool> restore() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null || token.isEmpty) {
      return false;
    }

    try {
      final response = await ApiClient.create().get('/me');

      final responseData =
          Map<String, dynamic>.from(response.data as Map);

      final userData = responseData['user'] is Map
          ? Map<String, dynamic>.from(responseData['user'] as Map)
          : responseData;

      setUser(userData);
      return true;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await clear();
        return false;
      }

      rethrow;
    }
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('token');

    user = null;
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      await ApiClient.create().post('/logout');
    } catch (e) {
      debugPrint('Logout backend gagal: $e');
    }

    await clear();
  }

  Future<void> update(Map<String, dynamic> data) async {
    final response = await ApiClient.create().put(
      '/profile',
      data: data,
    );

    setUser(Map<String, dynamic>.from(response.data as Map));
  }
}
