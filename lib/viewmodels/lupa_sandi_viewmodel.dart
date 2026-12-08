import 'package:flutter/material.dart';

class LupaSandiViewModel extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();

  bool _isLoading = false;
  bool _isSent = false;
  bool _disposed = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get isSent => _isSent;
  String? get errorMessage => _errorMessage;

  /// TODO: backend belum punya endpoint lupa kata sandi. Saat siap
  /// (mis. POST /forgot-password), ganti simulasi di bawah dengan API.
  Future<bool> sendResetLink() async {
    if (_isLoading) return false;
    if (!(formKey.currentState?.validate() ?? false)) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 800));
      _isSent = true;
      return true;
    } catch (_) {
      _errorMessage = 'Gagal mengirim permintaan. Silakan coba lagi.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    emailController.dispose();
    super.dispose();
  }
}