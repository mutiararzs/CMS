import 'package:flutter/material.dart';
import '../services/test_session.dart';

class CareerRecommendation {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<String> tags;

  const CareerRecommendation({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.tags,
  });
}

class MajorRecommendation {
  final String title;
  final String faculty;

  const MajorRecommendation({required this.title, required this.faculty});
}

class HasilTesViewModel extends ChangeNotifier {
  static const _domainNames = {
    'R': 'Realistik',
    'I': 'Investigatif',
    'A': 'Artistik',
    'S': 'Sosial',
    'E': 'Enterprising',
    'C': 'Konvensional',
  };

  final Map<String, dynamic> _result = TestSession.instance.result ?? {};

  List<String> get _codes =>
      ((_result['holland_code'] as String?) ?? '')
          .split('-')
          .where((c) => c.isNotEmpty)
          .toList();

  List<dynamic> get _topInterests =>
      ((_result['basic_interests'] as List?) ?? const []).take(3).toList();

  DateTime get completedAt =>
      DateTime.tryParse((_result['created_at'] as String?) ?? '')?.toLocal() ??
      DateTime.now();

  /// Contoh: S • A • I
  String get dominantCode => _codes.join(' • ');

  /// Contoh: Sosial - Artistik - Investigatif
  String get dominantLabel => _codes.map((c) => _domainNames[c]).join(' - ');

  /// Contoh: Profil Utama: Sosial & Artistik
  String get profileTitle => _codes.length < 2
      ? ''
      : 'Profil Utama: ${_domainNames[_codes[0]]} & ${_domainNames[_codes[1]]}';

  String get profileDescription => _topInterests.isEmpty
      ? ''
      : 'Berdasarkan jawaban Anda, minat terkuat Anda ada pada '
          '${_topInterests.map((b) => b['name']).join(', ')}.';

  /// Tiga minat teratas, contoh: Counseling 100%
  List<String> get traits => [
        for (final b in _topInterests)
          '${b['name']} ${(b['percent'] as num).round()}%',
      ];

  // TODO: isi dari tabel pemetaan jurusan & karier setelah datanya tersedia.
  final List<CareerRecommendation> careers = const [];
  final List<MajorRecommendation> majors = const [];

  String get completedDateText {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
    ];
    final d = completedAt;
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }
}