import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../viewmodels/hasil_tes_viewmodel.dart';

/// Membuat PDF hasil SATU riwayat asesmen: data tersimpan di backend
/// (GET /api/test/results) ditambah isi halaman detail hasil.
class RiwayatPdfService {
  RiwayatPdfService._();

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

  static const _assessmentName = 'Tes Minat RIASEC';

  static final _dark = PdfColor.fromHex('#1F2937');
  static final _muted = PdfColor.fromHex('#6B7280');
  static final _border = PdfColor.fromHex('#D1D5DB');
  static final _headerBg = PdfColor.fromHex('#E5E7EB');

  /// Web: file terunduh. Android/iOS: lembar berbagi untuk menyimpan PDF.
  static Future<void> share({
    required String name,
    required String email,
    required Map<String, dynamic> result,
    required HasilTesViewModel content,
  }) async {
    final bytes = await build(
      name: name,
      email: email,
      result: result,
      content: content,
    );
    final d = content.completedAt;
    final date = '${d.year}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'hasil-asesmen-$date-${result['id']}.pdf',
    );
  }

  static Future<Uint8List> build({
    required String name,
    required String email,
    required Map<String, dynamic> result,
    required HasilTesViewModel content,
  }) async {
    final doc = pw.Document(title: 'Hasil Asesmen');
    final domains = _sorted(result['domains']);
    final interests = _sorted(result['basic_interests']);
    final createdAt = DateTime.tryParse(
      result['created_at']?.toString() ?? '',
    )?.toLocal();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        maxPages: 50,
        footer: (ctx) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            'Halaman ${ctx.pageNumber} dari ${ctx.pagesCount}',
            style: pw.TextStyle(fontSize: 9, color: _muted),
          ),
        ),
        build: (ctx) => [
          pw.Center(
            child: pw.Text(
              'HASIL ASESMEN',
              style: pw.TextStyle(
                fontSize: 20,
                fontWeight: pw.FontWeight.bold,
                color: _dark,
              ),
            ),
          ),
          pw.SizedBox(height: 16),
          _row('Nama', name.isEmpty ? '-' : name),
          _row('Email', email.isEmpty ? '-' : email),
          _row('Jenis asesmen', _assessmentName),
          _row('Tanggal pengerjaan', _formatDateTime(createdAt)),
          if (domains.isNotEmpty)
            _row(
              'Kode Holland',
              '${content.dominantCode} (${content.dominantLabel})',
            ),
          if (domains.isNotEmpty) ...[
            _heading('Skor Domain RIASEC'),
            _scoreTable(
              ['Peringkat', 'Kode', 'Domain', 'Skor', 'Persentase'],
              [
                for (final d in domains)
                  [
                    '${d['rank'] ?? '-'}',
                    '${d['code'] ?? '-'}',
                    '${d['name'] ?? '-'}',
                    '${d['raw'] ?? '-'}',
                    _formatPercent(d['percent']),
                  ],
              ],
            ),
          ],
          if (content.traits.isNotEmpty) ...[
            _heading('Profil Minat Teratas'),
            for (final t in content.traits) _text(t),
          ],
          if (interests.isNotEmpty) ...[
            _heading('Skor Seluruh Minat Dasar'),
            _scoreTable(
              ['Peringkat', 'Domain', 'Minat Dasar', 'Skor', 'Persentase'],
              [
                for (final b in interests)
                  [
                    '${b['rank'] ?? '-'}',
                    '${b['domain'] ?? '-'}',
                    '${b['name'] ?? '-'}',
                    '${b['raw'] ?? '-'}',
                    _formatPercent(b['percent']),
                  ],
              ],
            ),
          ],
          if (content.interpretations.isNotEmpty) ...[
            _heading('Interpretasi Minat Dasar'),
            for (final item in content.interpretations) ...[
              if (item.heading != null)
                _text(
                  item.level == null
                      ? item.heading!
                      : '${item.heading} - ${item.level}',
                  bold: true,
                ),
              _text(item.text),
              pw.SizedBox(height: 4),
            ],
          ],
          if (content.careers.isNotEmpty) ...[
            _heading('Top Profesi Rekomendasi'),
            for (final c in content.careers) ...[
              _text('${c.title} (${c.subtitle})', bold: true),
              _text(c.tags.join(', ')),
              pw.SizedBox(height: 4),
            ],
          ],
          if (content.majors.isNotEmpty) ...[
            _heading('Top Jurusan Rekomendasi'),
            for (var i = 0; i < content.majors.length; i++)
              _text(
                '${i + 1}. ${content.majors[i].title} '
                '(${content.majors[i].faculty})',
              ),
          ],
        ],
      ),
    );

    return doc.save();
  }

  static List<Map<String, dynamic>> _sorted(dynamic list) =>
      ((list as List?) ?? const [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList()
        ..sort((a, b) => _rank(a).compareTo(_rank(b)));

  /// Font bawaan PDF hanya mendukung Latin-1.
  static String _safe(String s) => s
      .replaceAll(RegExp('[\u2022\u2013\u2014]'), '-')
      .replaceAll(RegExp('[\u2018\u2019]'), "'")
      .replaceAll(RegExp('[\u201C\u201D]'), '"')
      .replaceAll('\u2026', '...')
      .replaceAll('\u2265', '>=')
      .replaceAll('\u2264', '<=')
      .replaceAll(RegExp(r'[^\x00-\xFF]'), '?');

  static pw.Widget _heading(String title) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 12, bottom: 6),
        child: pw.Text(
          title,
          style: pw.TextStyle(
            fontSize: 13,
            fontWeight: pw.FontWeight.bold,
            color: _dark,
          ),
        ),
      );

  static pw.Widget _text(String value, {bool bold = false}) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 2),
        child: pw.Text(
          _safe(value),
          style: pw.TextStyle(
            fontSize: 10,
            color: _dark,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
      );

  static pw.Widget _scoreTable(List<String> header, List<List<String>> rows) {
    pw.Widget cell(String text, {bool bold = false}) => pw.Padding(
          padding: const pw.EdgeInsets.all(4),
          child: pw.Text(
            _safe(text),
            style: pw.TextStyle(
              fontSize: 10,
              color: _dark,
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
        );

    return pw.Table(
      border: pw.TableBorder.all(color: _border, width: 0.5),
      columnWidths: {
        0: const pw.FixedColumnWidth(60),
        1: const pw.FixedColumnWidth(50),
        2: const pw.FlexColumnWidth(),
        3: const pw.FixedColumnWidth(40),
        4: const pw.FixedColumnWidth(75),
      },
      children: [
        pw.TableRow(
          repeat: true,
          decoration: pw.BoxDecoration(color: _headerBg),
          children: [for (final h in header) cell(h, bold: true)],
        ),
        for (final row in rows)
          pw.TableRow(children: [for (final v in row) cell(v)]),
      ],
    );
  }

  static pw.Widget _row(String label, String value) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 3),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.SizedBox(
              width: 120,
              child: pw.Text(
                label,
                style: pw.TextStyle(fontSize: 10, color: _muted),
              ),
            ),
            pw.Text(': ', style: pw.TextStyle(fontSize: 10, color: _muted)),
            pw.Expanded(
              child: pw.Text(
                _safe(value),
                style: pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                  color: _dark,
                ),
              ),
            ),
          ],
        ),
      );

  static num _rank(Map<String, dynamic> m) =>
      m['rank'] is num ? m['rank'] as num : 999;

  static String _formatPercent(dynamic value) {
    if (value is! num) return '-';
    return '${value.toStringAsFixed(1).replaceAll('.', ',')}%';
  }

  static String _formatDateTime(DateTime? d) {
    if (d == null) return '-';
    final h = d.hour.toString().padLeft(2, '0');
    final m = d.minute.toString().padLeft(2, '0');
    return '${d.day} ${_months[d.month - 1]} ${d.year}, $h.$m';
  }
}