import 'package:flutter/material.dart';

import '../services/user_session.dart';
import '../services/test_session.dart';

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel() {
    UserSession.instance.addListener(notifyListeners);
    loadLatestTest();
  }

  String get name => UserSession.instance.user?.fullName ?? '';
  String get studentInfo =>
      UserSession.instance.user?.studentInfo ?? '';
  String get school =>
      UserSession.instance.user?.school ?? 'Sekolah belum diisi';

  final String lastTestTitle = 'Tes RIASEC Minat\nKarir';

  final String appVersion = 'Bakat Mercu Mobile v1.0.0';

  List<Map<String, dynamic>> _results = [];

  Map<String, dynamic>? get _latestResult =>
      _results.isNotEmpty ? _results.first : null;

  bool _disposed = false;

  // Jumlah asesmen yang sudah diselesaikan.
  int get completedCount => _results.length;

  // Tanggal penyelesaian tes terakhir dari database.
  String get lastTestDate {
    final createdAt = _latestResult?['created_at'];

    if (createdAt == null) return '-';

    final date = DateTime.tryParse(createdAt.toString())?.toLocal();

    if (date == null) return '-';

    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  // Mengambil domain RIASEC dengan skor tertinggi.
  Map<String, dynamic>? get _topDomain {
    final domains = (_latestResult?['domains'] as List?) ?? [];

    if (domains.isEmpty) return null;

    return Map<String, dynamic>.from(domains.first as Map);
  }

  // Persentase skor domain tertinggi.
  String get lastTestLevel {
    final percent = _topDomain?['percent'];

    if (percent is! num) return '-';

    return '${percent.round()}%';
  }

  // Nama domain RIASEC tertinggi.
  String get lastTestType {
    return _topDomain?['name']?.toString() ?? '-';
  }

  // Mengambil seluruh riwayat asesmen dari backend.
  Future<void> loadLatestTest() async {
    try {
      final results = await TestSession.instance.loadResults();

      if (_disposed) return;

      _results = results
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      notifyListeners();
    } catch (e) {
      debugPrint('Gagal mengambil riwayat tes profil: $e');

      if (_disposed) return;

      _results = [];
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    UserSession.instance.removeListener(notifyListeners);
    super.dispose();
  }
}
