import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../models/login_request.dart';
import '../services/auth_services.dart';

class LoginViewModel extends ChangeNotifier {
  LoginViewModel({AuthService? authService})
      : _authService = authService ?? AuthService();

  final AuthService _authService;

  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool _rememberMe = false;
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _disposed = false;
  String? _errorMessage;

  bool get rememberMe => _rememberMe;
  bool get obscurePassword => _obscurePassword;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void toggleRememberMe(bool? value) {
    _rememberMe = value ?? false;
    notifyListeners();
  }

  void togglePasswordVisibility() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  Future<bool> login() async {
    // Cegah submit ganda saat proses login masih berjalan.
    if (_isLoading) return false;
    if (!(formKey.currentState?.validate() ?? false)) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _authService.login(
        LoginRequest(
          email: emailController.text.trim(),
          password: passwordController.text,
          rememberMe: _rememberMe,
        ),
      );
      if (!success) {
        _errorMessage = 'Email atau kata sandi salah.';
      }
      return success;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final body = e.response?.data;
      if (body is Map && body['code'] == 'ACCOUNT_DELETED') {
        // Pesan berasal dari backend (AuthController::AKUN_DIHAPUS).
        _errorMessage = body['message']?.toString() ??
            'Akun tidak ditemukan. Silakan daftar terlebih dahulu untuk melanjutkan.';
      } else if (status == 401 || status == 422) {
        _errorMessage = 'Email atau kata sandi salah.';
      } else if (status == 429) {
        _errorMessage =
            'Terlalu banyak percobaan. Tunggu 1 menit lalu coba lagi.';
      } else if (status != null) {
        _errorMessage = 'Server sedang bermasalah. Silakan coba lagi nanti.';
      } else {
        _errorMessage = 'Gagal masuk. Periksa koneksi internet lalu coba lagi.';
      }
      return false;
    } catch (_) {
      _errorMessage = 'Terjadi kesalahan. Silakan coba lagi.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loginWithSocial(String providerName) async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.loginWithSocial(providerName);
    } catch (_) {
      _errorMessage = 'Gagal masuk dengan $providerName. Silakan coba lagi.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Hindari error "notifyListeners after dispose" jika halaman sudah ditutup
  // saat proses async masih berjalan.
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}