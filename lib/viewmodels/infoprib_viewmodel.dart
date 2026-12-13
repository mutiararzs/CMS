import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../services/user_session.dart';

class InformasiPribadiViewModel extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();
  final fullNameController = TextEditingController();
  final birthDateController = TextEditingController();
  final phoneController = TextEditingController();
  final schoolController = TextEditingController();
  final levelController = TextEditingController();
  final classController = TextEditingController();
  final cityController = TextEditingController();

  static const levelOptions = ['SMA', 'SMK', 'MA'];
  static const classOptions = ['10', '11', '12'];

  DateTime? _birthDate;
  bool _isLoading = false;
  bool _disposed = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  DateTime? get birthDate => _birthDate;

  InformasiPribadiViewModel() {
    final u = UserSession.instance.user;
    if (u == null) return;

    fullNameController.text = u.fullName;
    phoneController.text = u.phone ?? '';
    schoolController.text = u.school ?? '';
    levelController.text = u.level ?? '';
    // Data lama seperti "10 IPA" diambil angkanya saja.
    final grade = u.className?.split(' ').first ?? '';
    classController.text = classOptions.contains(grade) ? grade : '';
    cityController.text = u.city ?? '';
    _birthDate = u.birthDate;
    if (_birthDate != null) {
      birthDateController.text = _formatDate(_birthDate!);
    }
  }

  void setBirthDate(DateTime date) {
    _birthDate = date;
    birthDateController.text = _formatDate(date);
    notifyListeners();
  }

  void setLevel(String value) {
    levelController.text = value;
    notifyListeners();
  }

  void setClass(String value) {
    classController.text = value;
    notifyListeners();
  }

  /// Mengembalikan true jika data berhasil disimpan.
  Future<bool> save() async {
    if (_isLoading) return false;
    if (!(formKey.currentState?.validate() ?? false)) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await UserSession.instance.update({
        'name': fullNameController.text.trim(),
        'birth_date': _birthDate == null ? null : _isoDate(_birthDate!),
        'phone': phoneController.text.trim(),
        'school': schoolController.text.trim(),
        'level': levelController.text,
        'class_name': classController.text,
        'city': cityController.text.trim(),
      });
      return true;
    } on DioException catch (e) {
      _errorMessage = e.response?.statusCode == 422
          ? (e.response?.data?['message'] ?? 'Data tidak valid.')
          : 'Gagal menyimpan. Periksa koneksi internet lalu coba lagi.';
      return false;
    } catch (_) {
      _errorMessage = 'Terjadi kesalahan. Silakan coba lagi.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _isoDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String _formatDate(DateTime d) {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    fullNameController.dispose();
    birthDateController.dispose();
    phoneController.dispose();
    schoolController.dispose();
    levelController.dispose();
    classController.dispose();
    cityController.dispose();
    super.dispose();
  }
}