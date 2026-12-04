import 'package:flutter/material.dart';
import '../services/test_session.dart';

enum RiwayatStatus { selesai, dalamProses }

class RiwayatItem {
  final String dateText;
  final RiwayatStatus status;
  final IconData icon;
  final String title;
  final String description;
  final String detailLabel;
  final String detailValue;
  final int percent;
  final String? pillPrefix;
  final IconData? pillIcon;
  final String pillText;
  final bool hasResultPage;

  // Menyimpan data hasil dari API untuk dibuka saat kartu dipilih.
  final Map<String, dynamic>? resultData;

  const RiwayatItem({
    required this.dateText,
    required this.status,
    required this.icon,
    required this.title,
    required this.description,
    required this.detailLabel,
    required this.detailValue,
    required this.percent,
    this.pillPrefix,
    this.pillIcon,
    required this.pillText,
    this.hasResultPage = false,
    this.resultData,
  });

  bool get isDone => status == RiwayatStatus.selesai;
}

class RiwayatViewModel extends ChangeNotifier {
  List<RiwayatItem> _doneItems = [];

  RiwayatItem? _inProgress;

  List<RiwayatItem> get _items => [
        ..._doneItems,
        if (_inProgress != null) _inProgress!,
      ];

  static const _months = [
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

  bool _disposed = false;
  RiwayatStatus? _filter;

  RiwayatStatus? get filter => _filter;
  int get totalCount => _items.length;
  int get doneCount => _items.where((e) => e.isDone).length;
  int get inProgressCount => totalCount - doneCount;

  List<RiwayatItem> get visibleItems => _filter == null
      ? _items
      : _items.where((e) => e.status == _filter).toList();

  String _formatDate(DateTime? date) {
    if (date == null) return '-';

    return '${date.day} ${_months[date.month - 1]} ${date.year}';
  }

  Future<void> refresh() async {
    // Ambil hasil tes yang benar-benar tersimpan di backend.
    try {
      final results = await TestSession.instance.loadResults();

      _doneItems = results.map((result) {
        final createdAt = DateTime.tryParse(
          result['created_at']?.toString() ?? '',
        )?.toLocal();

        final domains = (result['domains'] as List?) ?? [];
        final topDomain = domains.isNotEmpty
            ? Map<String, dynamic>.from(domains.first as Map)
            : <String, dynamic>{};

        final rawPercent = topDomain['percent'];
        final percent = rawPercent is num
            ? rawPercent.round().clamp(0, 100)
            : 0;

        return RiwayatItem(
          dateText: _formatDate(createdAt),
          status: RiwayatStatus.selesai,
          icon: Icons.explore_outlined,
          title: 'Tes Minat RIASEC',
          description: 'Pemetaan minat dan preferensi karier',
          detailLabel: 'Hasil Dominan',
          detailValue: topDomain['name']?.toString() ?? '-',
          percent: percent,
          pillPrefix: 'Holland:',
          pillText: result['holland_code']?.toString() ?? '-',
          hasResultPage: true,
          resultData: result,
        );
      }).toList();
    } catch (_) {
      // Jika API gagal, jangan menghapus data yang sudah berhasil dimuat.
    }

    // Draft tetap menggunakan penyimpanan lokal seperti sebelumnya.
    try {
      final d = await TestSession.instance.loadDraftSummary();

      if (d == null) {
        _inProgress = null;
      } else {
        final current = (d.index + 1).clamp(1, d.total);

        _inProgress = RiwayatItem(
          dateText: _formatDate(d.updatedAt),
          status: RiwayatStatus.dalamProses,
          icon: Icons.explore_outlined,
          title: 'Tes Minat RIASEC',
          description: 'Pemetaan minat dan preferensi karier',
          detailLabel: 'Progres Pengerjaan',
          detailValue: 'Soal $current dari ${d.total}',
          percent: (current * 100 / d.total).round(),
          pillIcon: Icons.timelapse_rounded,
          pillText: 'Belum selesai',
        );
      }
    } catch (_) {
      _inProgress = null;
    }

    if (_disposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void setFilter(RiwayatStatus? value) {
    if (value == _filter) return;
    _filter = value;
    notifyListeners();
  }
}