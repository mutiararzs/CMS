import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../services/api_client.dart';

class UbahSandiViewModel extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();

  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool obscureCurrent = true;
  bool obscureNew = true;
  bool obscureConfirm = true;
  bool isLoading = false;
  bool _disposed = false;

  String? errorMessage;

  void toggleObscure(String field) {
    switch (field) {
      case 'current':
        obscureCurrent = !obscureCurrent;
        break;
      case 'new':
        obscureNew = !obscureNew;
        break;
      case 'confirm':
        obscureConfirm = !obscureConfirm;
        break;
    }
    notifyListeners();
  }

  Future<bool> save() async {
    if (!formKey.currentState!.validate()) return false;

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final response = await ApiClient.create().put(
        '/password',
        data: {
          'current_password': currentPasswordController.text,
          'password': newPasswordController.text,
          'password_confirmation': confirmPasswordController.text,
        },
      );

      return response.statusCode == 200;
    } on DioException catch (e) {
      final data = e.response?.data;

      if (data is Map && data['message'] != null) {
        errorMessage = data['message'].toString();
      } else {
        errorMessage = 'Gagal mengubah kata sandi. Silakan coba lagi.';
      }

      return false;
    } catch (_) {
      errorMessage = 'Terjadi kesalahan. Silakan coba lagi.';
      return false;
    } finally {
      isLoading = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}
