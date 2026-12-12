import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/legal_texts.dart';
import '../utils/login_colors.dart';

/// Halaman baca untuk Ketentuan Layanan / Kebijakan Privasi.
/// Isinya panjang sehingga dibuat bisa di-scroll, dengan penanda
/// kemajuan membaca di bawah judul.
class LegalView extends StatefulWidget {
  const LegalView({super.key, required this.document});

  final LegalDocument document;

  @override
  State<LegalView> createState() => _LegalViewState();
}

class _LegalViewState extends State<LegalView> {
  final _controller = ScrollController();
  double _progress = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  @override
  void dispose() {
    _controller.removeListener(_onScroll);
    _controller.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_controller.hasClients) return;
    final max = _controller.position.maxScrollExtent;
    final p = max <= 0 ? 1.0 : (_controller.offset / max).clamp(0.0, 1.0);
    if ((p - _progress).abs() > 0.005) setState(() => _progress = p);
  }

  @override
  Widget build(BuildContext context) {
    final doc = widget.document;

    return Scaffold(
      backgroundColor: LoginColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              children: [
                _buildAppBar(context, doc.title),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: _progress,
                      minHeight: 3,
                      backgroundColor: LoginColors.divider,
                      color: LoginColors.link,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Scrollbar(
                    controller: _controller,
                    thumbVisibility: true,
                    child: ListView(
                      controller: _controller,
                      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                      children: [
                        _buildHeader(doc),
                        for (var i = 0; i < doc.sections.length; i++) ...[
                          const SizedBox(height: 12),
                          _buildSection(i + 1, doc.sections[i]),
                        ],
                      ],
                    ),
                  ),
                ),
                _buildBottomBar(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, String title) {
    return SizedBox(
      height: 64,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            Material(
              color: LoginColors.card,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => Navigator.maybePop(context),
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 13,
                    color: LoginColors.textDark,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  height: 26 / 18,
                  fontWeight: FontWeight.w600,
                  color: LoginColors.textDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(LegalDocument doc) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: LoginColors.card,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            doc.title,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 22,
              height: 30 / 22,
              fontWeight: FontWeight.w700,
              color: LoginColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Terakhir diperbarui: ${doc.updated}',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              height: 18 / 12,
              fontWeight: FontWeight.w600,
              color: LoginColors.link,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            doc.intro,
            style: _bodyStyle,
          ),
        ],
      ),
    );
  }

  Widget _buildSection(int number, LegalSection section) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: LoginColors.iconButtonBg,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$number',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: LoginColors.link,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(
                    section.title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      height: 22 / 16,
                      fontWeight: FontWeight.w700,
                      color: LoginColors.textDark,
                    ),
                  ),
                ),
              ),
            ],
          ),
          for (final p in section.paragraphs) ...[
            const SizedBox(height: 10),
            Text(p, style: _bodyStyle),
          ],
          for (final b in section.bullets) ...[
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 9, left: 4, right: 10),
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      color: LoginColors.link,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Expanded(child: Text(b, style: _bodyStyle)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  TextStyle get _bodyStyle => GoogleFonts.plusJakartaSans(
        fontSize: 14,
        height: 22 / 14,
        color: LoginColors.textDark,
      );

  Widget _buildBottomBar(BuildContext context) {
    return Container(
      color: LoginColors.background,
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: () => Navigator.maybePop(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: LoginColors.buttonDark,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: const StadiumBorder(),
          ),
          child: Text(
            'Saya Mengerti',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}