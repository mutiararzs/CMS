import 'dart:async';
import 'package:flutter/material.dart';
import '../services/test_session.dart';

class RiasecQuestion {
  final String text;

  const RiasecQuestion(this.text);
}

class SoalTesViewModel extends ChangeNotifier {
  static const scaleLabels = [
    'Sangat Tidak Suka',
    'Tidak Suka',
    'Netral',
    'Suka',
    'Sangat Suka',
  ];

  static const pageSize = 10;
  static const questionLimit = 60;
  static const estimatedMinutes = 25;
  static const totalSeconds = estimatedMinutes * 60;

  /// Tambahan waktu yang bisa dipakai satu kali saat waktu utama habis.
  static const extraMinutes = 5;
  static const extraSeconds = extraMinutes * 60;

  /// 60 soal CABIN-NET, urut nomor item 1-60. Dimuat saat tombol Mulai
  /// ditekan (InformasiTesViewModel.startTest).
  late final List<RiasecQuestion> questions = [
    for (final q in TestSession.instance.questionData)
      RiasecQuestion(q['text']),
  ];

  late final List<int?> _answers =
      List<int?>.of(TestSession.instance.draftAnswers);
  int _index = TestSession.instance.draftIndex;
  int _remaining = TestSession.instance.draftRemaining ?? totalSeconds;
  Timer? _timer;
  bool _extended = TestSession.instance.draftExtended;
  bool _discarded = false;
  bool _isSubmitting = false;
  bool _submitted = false;
  bool _disposed = false;
  String? _errorMessage;

  SoalTesViewModel() {
    _startTimer();
  }
  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remaining > 0) _remaining--;
      if (_remaining == 0) t.cancel();
      notifyListeners();
    });
  }

  int get total => questions.length;
  int get index => _index;
  RiasecQuestion get current => questions[_index];
  int? get currentAnswer => _answers[_index];
  bool get isFirst => _index == 0;
  bool get isLast => _index == total - 1;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  int get answeredCount => _answers.where((a) => a != null).length;
  int get unansweredCount => total - answeredCount;

  bool get isTimeUp => _remaining == 0;
  bool get isExtended => _extended;
  bool get isTimeLow => _remaining <= 60;

  /// Sisa waktu, contoh: 14:32
  String get remainingText {
    final m = (_remaining ~/ 60).toString().padLeft(2, '0');
    final s = (_remaining % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  bool isAnswered(int i) => _answers[i] != null;

  /// Rentang nomor soal yang ditampilkan di panel Nomor Soal.
  int get pageStart => (_index ~/ pageSize) * pageSize;
  int get pageEnd => (pageStart + pageSize).clamp(0, total);

  /// Simpan jawaban, posisi soal, dan sisa waktu di perangkat, supaya tes bisa
  /// dilanjutkan jika jaringan terputus atau aplikasi tertutup mendadak.
  void _saveDraft() {
    TestSession.instance
        .saveDraft(_answers, _index, _remaining, extended: _extended);
  }

  void selectAnswer(int value) {
    _answers[_index] = value;
    _saveDraft();
    notifyListeners();
  }

  bool _advancing = false;

  Future<void> answerAndNext(int value) async {
    selectAnswer(value);
    if (isLast || _advancing) return;

    _advancing = true;
    final from = _index;
    await Future.delayed(const Duration(milliseconds: 300));

    if (!_disposed && !_discarded && _index == from) next();
    _advancing = false;
  }

  void next() {
    if (isLast) return;
    _index++;
    _saveDraft();
    notifyListeners();
  }

  void previous() {
    if (isFirst) return;
    _index--;
    _saveDraft();
    notifyListeners();
  }

  void goTo(int i) {
    if (i < 0 || i >= total || i == _index) return;
    _index = i;
    _saveDraft();
    notifyListeners();
  }

  /// Mengembalikan true jika seluruh jawaban berhasil dikirim.
  Future<bool> submit() async {
    if (_isSubmitting || unansweredCount > 0) return false;
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await TestSession.instance.submit([for (final a in _answers) a!]);
      _submitted = true;
      return true;
    } catch (_) {
      _errorMessage =
          'Gagal mengirim jawaban. Periksa koneksi internet lalu coba lagi.';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  // ===== Waktu habis =====
  bool _timeUpShown = false;

  /// true sekali saja saat waktu habis, supaya popup tidak muncul berulang.
  bool get shouldShowTimeUp => isTimeUp && !_timeUpShown;

  void markTimeUpShown() => _timeUpShown = true;

  /// Pilihan "Lanjutkan": tambahan waktu 5 menit (hanya satu kali).
  void extendTime() {
    if (_extended) return;
    _extended = true;
    _remaining = extraSeconds;
    _timeUpShown = false;
    _saveDraft();
    _startTimer();
    notifyListeners();
  }

  /// Pilihan "Keluar": buang progres, tidak dikirim ke server (tidak masuk
  /// riwayat), dan draft dihapus.
  void resetAfterTimeUp() {
    _timer?.cancel();
    _discarded = true;
    _answers.fillRange(0, _answers.length, null);
    _index = 0;
    _remaining = totalSeconds;
    _extended = false;
    TestSession.instance.clearDraft();
  }
  // ===== Akhir waktu habis =====

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    // Simpan sisa waktu terakhir saat keluar dari tes (kecuali sudah terkirim).
    if (!_submitted && !_discarded) _saveDraft();
    super.dispose();
  }
}
