import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/login_request.dart';
import '../models/register_request.dart';
import 'user_session.dart';

class AuthService {
  static const bool useDummy = false;

  static const String baseUrl =
      kIsWeb ? 'http://127.0.0.1:8000/api' : 'http://10.0.2.2:8000/api';

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      headers: {'Accept': 'application/json'},
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  /// Login menggunakan backend Laravel.
  Future<bool> login(LoginRequest request) async {
    if (useDummy) {
      await Future.delayed(const Duration(milliseconds: 800));
      return true;
    }

    final res = await _dio.post(
      '/login',
      data: request.toJson(),
    );

    if (res.statusCode == 200) {
      await _saveToken(res.data['token']);
      UserSession.instance.setUser(res.data['user']);
      return true;
    }

    return false;
  }

  /// Register menggunakan backend Laravel.
  Future<bool> register(RegisterRequest request) async {
    if (useDummy) {
      await Future.delayed(const Duration(milliseconds: 800));
      return true;
    }

    final res = await _dio.post(
      '/register',
      data: request.toJson(),
    );

    if (res.statusCode == 200 || res.statusCode == 201) {
      await _saveToken(res.data['token']);
      UserSession.instance.setUser(res.data['user']);
      return true;
    }

    return false;
  }

  Future<void> loginWithSocial(String providerName) async {
    // TODO: sambungkan ke Google/Apple sign-in saat backend siap.
    await Future.delayed(const Duration(milliseconds: 500));
  }
}
