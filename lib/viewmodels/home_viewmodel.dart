import 'package:flutter/material.dart';
import 'soal_tes_viewmodel.dart';
import '../services/user_session.dart';
import '../services/test_session.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel() {
    UserSession.instance.addListener(notifyListeners);
    loadLatestTest();
  }

  String get name => UserSession.instance.user?.firstName ?? '';
  String get studentInfo => UserSession.instance.user?.studentInfo ?? '';

  final int totalQuestions = SoalTesViewModel.questionLimit;
  final int estimatedMinutes = SoalTesViewModel.estimatedMinutes;

  Map<String, dynamic>? _latestResult;
  DateTime? _lastTestDate;
  bool _disposed = false;

  // Tes yang belum selesai (dari simpanan lokal): nomor soal terakhir yang
  // dibuka dan jumlah soal. _draftCurrent = 0 berarti tidak ada tes yang
  // belum selesai.
  int _draftCurrent = 0;
  int _draftTotal = 0;

  // Tanggal hari ini pada bagian Asesmen Tersedia.
  String get assessmentDateText => formatDate(DateTime.now());

  // Judul tes pada kartu Riwayat Tes Terbaru.
  String get lastTestTitle => 'Tes Minat RIASEC';

  // Tanggal penyelesaian tes terakhir dari database.
  String get lastTestDateText => formatDate(_lastTestDate);

  // Persentase domain RIASEC dengan skor tertinggi.
  int get matchPercent {
    final domains = (_latestResult?['domains'] as List?) ?? [];
    if (domains.isEmpty) return 0;

    final topDomain = Map<String, dynamic>.from(domains.first as Map);
    final percent = topDomain['percent'];

    return percent is num
        ? percent.round().clamp(0, 100).toInt()
        : 0;
  }

  // Nama domain RIASEC yang paling dominan.
  String get dominantType {
    final domains = (_latestResult?['domains'] as List?) ?? [];
    if (domains.isEmpty) return '-';

    final topDomain = Map<String, dynamic>.from(domains.first as Map);
    return topDomain['name']?.toString() ?? '-';
  }

  bool get hasLatestTest => _latestResult != null;
  Map<String, dynamic>? get latestResult => _latestResult;

  bool get hasUnfinishedTest => _draftCurrent > 0;

  // Kartu riwayat tampil jika ada hasil tes atau tes yang belum selesai.
  bool get hasHistory => hasLatestTest || hasUnfinishedTest;

  // Isi kartu riwayat: tes yang belum selesai didahulukan dari hasil lama.
  String get cardSubtitle => hasUnfinishedTest
      ? 'Belum selesai'
      : 'Selesai pada $lastTestDateText';

  String get cardBadge =>
      hasUnfinishedTest ? 'Dalam Proses' : '$matchPercent% Cocok';

  String get cardDetailLabel =>
      hasUnfinishedTest ? 'Progres Pengerjaan' : 'Tipe Dominan';

  String get cardDetailValue => hasUnfinishedTest
      ? 'Soal $_draftCurrent dari $_draftTotal'
      : dominantType;

  int get cardPercent => hasUnfinishedTest
      ? (_draftCurrent * 100 / _draftTotal).round()
      : matchPercent;

  int _tabIndex = 0;
  int get tabIndex => _tabIndex;

  Future<void> loadLatestTest() async {
    try {
      final results = await TestSession.instance.loadResults();

      if (_disposed) return;

      if (results.isEmpty) {
        _latestResult = null;
        _lastTestDate = null;
      } else {
        // API sudah mengurutkan hasil dari yang terbaru.
        // Beranda hanya mengambil satu hasil paling baru.
        _latestResult = Map<String, dynamic>.from(results.first);

        _lastTestDate = DateTime.tryParse(
          _latestResult?['created_at']?.toString() ?? '',
        )?.toLocal();
      }
    } catch (e) {
      // Jika API gagal, data yang sudah dimuat sebelumnya dipertahankan.
      debugPrint('Gagal mengambil hasil tes terbaru: $e');
    }

    // Tes yang belum selesai (draft lokal).
    try {
      final d = await TestSession.instance.loadDraftSummary();

      if (d == null) {
        _draftCurrent = 0;
        _draftTotal = 0;
      } else {
        _draftTotal = d.total;
        _draftCurrent = (d.index + 1).clamp(1, d.total).toInt();
      }
    } catch (_) {
      _draftCurrent = 0;
      _draftTotal = 0;
    }

    if (_disposed) return;
    notifyListeners();
  }

  String get greeting {
    final h = DateTime.now().hour;
    final salam = h < 11
        ? 'Selamat Pagi'
        : h < 15
            ? 'Selamat Siang'
            : h < 18
                ? 'Selamat Sore'
                : 'Selamat Malam';

    return '$salam, $name!';
  }

  @override
  void dispose() {
    _disposed = true;
    UserSession.instance.removeListener(notifyListeners);
    super.dispose();
  }

  void selectTab(int index) {
    if (index == _tabIndex) return;
    _tabIndex = index;
    notifyListeners();
  }

  String formatDate(DateTime? date) {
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
}