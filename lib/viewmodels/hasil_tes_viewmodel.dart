import 'package:flutter/material.dart';
import '../data/riasec_mapping.dart';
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

  /// Tiga domain teratas dari hasil scoring, urut sesuai `rank` dari backend.
  List<dynamic> get _topDomains {
    final domains = List<dynamic>.from((_result['domains'] as List?) ?? const []);
    domains.sort((a, b) => (a['rank'] as num).compareTo(b['rank'] as num));
    return domains.take(3).toList();
  }

  List<dynamic> get _topInterests =>
      ((_result['basic_interests'] as List?) ?? const []).take(3).toList();

  DateTime get completedAt =>
      DateTime.tryParse((_result['created_at'] as String?) ?? '')?.toLocal() ??
      DateTime.now();

  /// Kode Holland, contoh: S • A • I
  String get dominantCode => _topDomains.map((d) => d['code']).join(' • ');

  /// Contoh: Sosial - Artistik - Investigatif
  String get dominantLabel =>
      _topDomains.map((d) => _domainNames[d['code']]).join(' - ');

  /// Persen dari backend apa adanya, hanya diformat: 100 -> "100", 91.7 -> "91,7".
  String _formatPercent(num p) =>
      p == p.roundToDouble() ? '${p.round()}' : p.toStringAsFixed(1).replaceAll('.', ',');

  /// Profil minat teratas, contoh: 1. Counseling — 100%
  List<String> get traits => [
        for (var i = 0; i < _topInterests.length; i++)
          '${i + 1}. ${_topInterests[i]['name']} — '
              '${_formatPercent(_topInterests[i]['percent'] as num)}%',
      ];

  static const _domainIcons = {
    'R': Icons.construction_rounded,
    'I': Icons.science_outlined,
    'A': Icons.palette_outlined,
    'S': Icons.groups_outlined,
    'E': Icons.business_center_outlined,
    'C': Icons.computer_outlined,
  };

  /// Pemetaan Basic Interest teratas hasil tes, urut sesuai peringkat scoring.
  List<BasicInterestMapping> get _mappedInterests => [
        for (final b in _topInterests)
          if (basicInterestMappings.containsKey(b['code']))
            basicInterestMappings[b['code']]!,
      ];

  /// Satu kartu per Basic Interest teratas; tag = daftar profesinya.
  late final List<CareerRecommendation> careers = [
    for (final m in _mappedInterests)
      CareerRecommendation(
        title: m.name,
        subtitle: '${_domainNames[m.domain]} • ${m.code}',
        icon: _domainIcons[m.domain] ?? Icons.work_outline_rounded,
        tags: m.careers,
      ),
  ];

  /// Jurusan dari Basic Interest teratas; subjudul = nama Basic Interest-nya.
  late final List<MajorRecommendation> majors = [
    for (final m in _mappedInterests)
      for (final major in m.majors)
        MajorRecommendation(title: major, faculty: m.name),
  ];

  String get completedDateText {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
    ];
    final d = completedAt;
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }
}
