import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_client.dart';
import 'user_session.dart';

class DraftSummary {
  final int total;
  final int index;
  final int answered;
  final DateTime updatedAt;

  const DraftSummary({
    required this.total,
    required this.index,
    required this.answered,
    required this.updatedAt,
  });
}

class TestSession {
  TestSession._();
  static final TestSession instance = TestSession._();

  List<dynamic> questionData = [];
  Map<String, dynamic>? result;

  /// Jawaban, posisi soal, dan sisa waktu yang tersimpan di perangkat,
  /// untuk melanjutkan tes.
  List<int?> draftAnswers = [];
  int draftIndex = 0;
  int? draftRemaining; 
  bool draftExtended = false; // tambahan waktu 5 menit sudah dipakai

  /// Bersihkan data tes di memori saat logout.
  void clear() {
    questionData = [];
    result = null;
    draftAnswers = [];
    draftIndex = 0;
    draftRemaining = null;
    draftExtended = false;
  }
  /// Hapus draft di perangkat (dipakai saat keluar karena waktu habis).
  Future<void> clearDraft() async {
    draftAnswers = [];
    draftIndex = 0;
    draftRemaining = null;
    draftExtended = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_draftKey);
  }

  String get _draftKey =>
      'test_draft_${UserSession.instance.user?.email ?? ''}';

  Future<void> loadQuestions() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final res = await ApiClient.create().get('/test/questions');
      questionData = res.data;
      await prefs.setString('test_questions', jsonEncode(questionData));
    } catch (_) {
      // Tanpa jaringan: pakai soal yang pernah dimuat sebelumnya.
      final cached = prefs.getString('test_questions');
      if (cached == null) rethrow;
      questionData = jsonDecode(cached);
    }
    _restoreDraft(prefs);
  }

  void _restoreDraft(SharedPreferences prefs) {
    draftAnswers = List<int?>.filled(questionData.length, null);
    draftIndex = 0;
    draftRemaining = null;
    draftExtended = false;
    final raw = prefs.getString(_draftKey);
    if (raw == null) return;

    final saved = jsonDecode(raw);
    final answers = saved['answers'] as List;
    if (answers.length != questionData.length) return;

    draftAnswers = [for (final a in answers) a as int?];
    draftIndex = saved['index'] as int;
    draftRemaining = saved['remaining'] as int?;
    draftExtended = saved['extended'] as bool? ?? false;
  }

  Future<void> saveDraft(
    List<int?> answers,
    int index,
    int remaining, {
    bool extended = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _draftKey,
      jsonEncode({
        'answers': answers,
        'index': index,
        'remaining': remaining,
        'extended': extended,
        'updatedAt': DateTime.now().toIso8601String(),
      }),
    );
  }

  Future<DraftSummary?> loadDraftSummary() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_draftKey);
    if (raw == null) return null;

    final saved = jsonDecode(raw);
    final answers = saved['answers'] as List;
    final index = saved['index'] as int;
    final answered = answers.where((a) => a != null).length;
    if (answered == 0 && index == 0) return null;

    return DraftSummary(
      total: answers.length,
      index: index,
      answered: answered,
      updatedAt: DateTime.tryParse(saved['updatedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  /// Mengambil semua hasil tes RIASEC milik pengguna dari backend.
  Future<List<Map<String, dynamic>>> loadResults() async {
    final res = await ApiClient.create().get('/test/results');

    if (res.data is! List) {
      throw Exception('Format data riwayat tidak valid');
    }

    return (res.data as List)
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  Future<void> submit(List<int> answers) async {
    final res = await ApiClient.create()
        .post('/test/submit', data: {'answers': answers});
    result = Map<String, dynamic>.from(res.data);

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_draftKey);
  }
}
