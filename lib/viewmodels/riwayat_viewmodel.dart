import 'package:flutter/material.dart';
import '../services/test_session.dart';

enum RiwayatStatus { selesai, dalamProses }

class RiwayatItem {
  final String dateText;
  final RiwayatStatus status;
  final IconData icon;
  final String title;
  final String description;

  /// Kotak hasil: label kecil, nilai utama, dan persentase.
  final String detailLabel;
  final String detailValue;
  final int percent;

  /// Pil putih di kanan kotak hasil. [pillPrefix] opsional (mis. "Holland:").
  final String? pillPrefix;
  final IconData? pillIcon;
  final String pillText;

  /// true jika halaman detail hasil untuk tes ini sudah tersedia.
  final bool hasResultPage;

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
  });

  bool get isDone => status == RiwayatStatus.selesai;
}

class RiwayatViewModel extends ChangeNotifier {
  // TODO: ganti data dummy ini dengan data dari REST API saat backend siap.
  final List<RiwayatItem> _doneItems = const [
    RiwayatItem(
      dateText: '18 Mei 2024',
      status: RiwayatStatus.selesai,
      icon: Icons.explore_outlined,
      title: 'Tes Minat RIASEC & Bakat',
      description: 'Pemetaan karir dan preferensi lingkungan\nkerja',
      detailLabel: 'Hasil Dominan',
      detailValue: 'Investigative',
      percent: 92,
      pillPrefix: 'Holland:',
      pillText: 'IRE',
      hasResultPage: true,
    ),
    RiwayatItem(
      dateText: '10 Januari 2024',
      status: RiwayatStatus.selesai,
      icon: Icons.lightbulb_outline_rounded,
      title: 'Tes Kecerdasan Majemuk',
      description: 'Analisis 8 Spektrum Inteligensi Gardner',
      detailLabel: 'Inteligensi Tertinggi',
      detailValue: 'Logis-Matematik',
      percent: 88,
      pillIcon: Icons.psychology_outlined,
      pillText: 'Analitis',
    ),
  ];

  /// Tes yang sedang dikerjakan, dibaca dari draft di perangkat.
  RiwayatItem? _inProgress;

  List<RiwayatItem> get _items => [
        ..._doneItems,
        if (_inProgress != null) _inProgress!,
      ];

  static const _months = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  bool _disposed = false;

  /// Muat ulang status tes yang sedang berjalan.
  Future<void> refresh() async {
    final d = await TestSession.instance.loadDraftSummary();
    if (d == null) {
      _inProgress = null;
    } else {
      final current = (d.index + 1).clamp(1, d.total);
      _inProgress = RiwayatItem(
        dateText:
            '${d.updatedAt.day} ${_months[d.updatedAt.month - 1]} ${d.updatedAt.year}',
        status: RiwayatStatus.dalamProses,
        icon: Icons.explore_outlined,
        title: 'Tes Minat RIASEC & Bakat',
        description: 'Pemetaan karir dan preferensi lingkungan\nkerja',
        detailLabel: 'Progres Pengerjaan',
        detailValue: 'Soal $current dari ${d.total}',
        percent: (current * 100 / d.total).round(),
        pillIcon: Icons.timelapse_rounded,
        pillText: 'Belum selesai',
      );
    }
    if (_disposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  RiwayatStatus? _filter; // null = Semua

  RiwayatStatus? get filter => _filter;
  int get totalCount => _items.length;
  int get doneCount => _items.where((e) => e.isDone).length;
  int get inProgressCount => totalCount - doneCount;

  List<RiwayatItem> get visibleItems =>
      _filter == null ? _items : _items.where((e) => e.status == _filter).toList();

  void setFilter(RiwayatStatus? value) {
    if (value == _filter) return;
    _filter = value;
    notifyListeners();
  }
}