import 'package:flutter/material.dart';
import '../data/basic_interest_interpretation.dart';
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

/// Satu blok teks interpretasi Basic Interest (Bagian B) pada halaman hasil.
class InterestInterpretation {
  final String? heading;
  final String? level;
  final String text;

  const InterestInterpretation({this.heading, this.level, required this.text});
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

  final Map<String, dynamic> _result;

  /// Tanpa argumen memakai hasil tes yang sedang aktif. [result] dipakai untuk
  /// menyusun hasil satu riwayat tertentu (misalnya untuk PDF).
  HasilTesViewModel([Map<String, dynamic>? result])
      : _result = result ?? TestSession.instance.result ?? {};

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

  

  List<Map<String, dynamic>> get _rankedInterests {
    final list = [
      for (final b in ((_result['basic_interests'] as List?) ?? const []))
        if (b is Map) Map<String, dynamic>.from(b),
    ];
    list.sort((a, b) =>
        ((a['rank'] as num?) ?? 0).compareTo((b['rank'] as num?) ?? 0));
    return list;
  }

  /// "A", "A dan B", atau "A, B, dan C".
  String _joinNames(List<String> names) {
    if (names.length <= 1) return names.join();
    if (names.length == 2) return '${names[0]} dan ${names[1]}';
    return '${names.sublist(0, names.length - 1).join(', ')}, '
        'dan ${names.last}';
  }

  /// Interpretasi untuk hasil tes yang sedang ditampilkan:
  /// B1 (tiga minat teratas), B2 (pola tiga minat teratas), B3 (profil khusus).
  late final List<InterestInterpretation> interpretations =
      _buildInterpretations();

  List<InterestInterpretation> _buildInterpretations() {
    final ranked = _rankedInterests;
    if (ranked.isEmpty) return const [];

    final top = ranked.take(3).toList();
    final percents = [for (final b in ranked) (b['percent'] as num?) ?? 0];
    final rawList = [for (final b in ranked) b['raw'] as num?];
    final hasRaw = rawList.every((r) => r != null);

    // B3: semua Basic Interest bernilai sama (dibandingkan lewat skor mentah).
    final allEqual = hasRaw && rawList.every((r) => r == rawList.first);

    final out = <InterestInterpretation>[];

    // B1: tingkat skor tiap minat teratas, dari persen hasil scoring.
    for (var i = 0; i < top.length; i++) {
      final b = top[i];
      final info = basicInterestInterpretations[b['code']];
      final pct = b['percent'];
      if (info == null || pct is! num) continue;
      final level = basicInterestLevelFromPercent(pct);
      out.add(InterestInterpretation(
        heading: '${i + 1}. ${b['name']} (${info.nameId})',
        level: level.label,
        text: info.textFor(level),
      ));
    }

    // B2: pola tiga minat teratas (tidak bermakna bila semua skor sama).
    if (!allEqual && top.length == 3) {
      final codes = <String>[];
      for (final b in top) {
        final d = '${b['domain']}';
        if (!codes.contains(d)) codes.add(d);
      }
      final n = [for (final c in codes) _domainNames[c] ?? c];
      String? pattern;
      if (n.length == 1) {
        pattern = patternOneDomain.replaceAll('{DOMAIN}', n[0]);
      } else if (n.length == 2) {
        pattern = patternTwoDomains
            .replaceAll('{DOMAIN_1}', n[0])
            .replaceAll('{DOMAIN_2}', n[1]);
      } else if (n.length == 3) {
        pattern = patternThreeDomains
            .replaceAll('{DOMAIN_1}', n[0])
            .replaceAll('{DOMAIN_2}', n[1])
            .replaceAll('{DOMAIN_3}', n[2]);
      }
      if (pattern != null) {
        out.add(InterestInterpretation(
          heading: 'Pola Tiga Minat Teratas',
          text: pattern,
        ));
      }
    }

    // B3: profil khusus.
    final special = <String>[];
    if (allEqual) {
      special.add(specialAllEqual);
    } else {
      final highest = percents.reduce((a, b) => a > b ? a : b);
      final highCount = percents.where((p) => p > 50).length;

      if (highest <= 50) special.add(specialNoneHigh);

      if (highCount >= 10) {
        special.add(specialManyHigh.replaceAll('{JUMLAH}', '$highCount'));
      }

      // Peringkat ke-3 seri dengan peringkat berikutnya (skor mentah sama).
      if (hasRaw && ranked.length > 3 && rawList[2] == rawList[3]) {
        final tied = <String>[];
        for (var i = 3; i < ranked.length && rawList[i] == rawList[2]; i++) {
          tied.add('${ranked[i]['name']}');
        }
        special.add(specialThirdTie
            .replaceAll('{BI_3}', '${ranked[2]['name']}')
            .replaceAll('{BI_SERI}', _joinNames(tied)));
      }
    }
    for (final t in special) {
      out.add(InterestInterpretation(heading: 'Catatan Profil Minat', text: t));
    }

    return out;
  }

  String get completedDateText {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
    ];
    final d = completedAt;
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }
}