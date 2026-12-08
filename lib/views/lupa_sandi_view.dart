import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../utils/login_colors.dart';
import '../utils/validators.dart';
import '../viewmodels/lupa_sandi_viewmodel.dart';
import '../widgets/auth_text_field.dart';

class LupaSandiView extends StatelessWidget {
  const LupaSandiView({super.key});

  Future<void> _submit(BuildContext context) async {
    FocusScope.of(context).unfocus();
    await context.read<LupaSandiViewModel>().sendResetLink();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<LupaSandiViewModel>();

    return Scaffold(
      backgroundColor: LoginColors.background,
      appBar: AppBar(
        backgroundColor: LoginColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: LoginColors.textDark,
        title: Text(
          'Lupa Kata Sandi',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: LoginColors.textDark,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                children: [
                  const Icon(
                    Icons.lock_reset_rounded,
                    size: 64,
                    color: LoginColors.link,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Atur Ulang Kata Sandi',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.55,
                      color: LoginColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Masukkan email terdaftar. Kami akan mengirimkan\n'
                    'petunjuk untuk mengatur ulang kata sandi Anda.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      height: 22 / 14,
                      color: LoginColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 32),
                  _buildFormCard(context, vm),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Ingat kata sandi Anda?',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          color: LoginColors.textMuted,
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.only(left: 4),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Kembali Masuk',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: LoginColors.link,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormCard(BuildContext context, LupaSandiViewModel vm) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: LoginColors.card,
        borderRadius: BorderRadius.circular(32),
        boxShadow: const [
          BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1)),
        ],
      ),
      child: Form(
        key: vm.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AuthTextField(
              label: 'Email Siswa',
              hint: 'Masukkan email terdaftar',
              icon: Icons.mail_outline,
              controller: vm.emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              validator: Validators.email,
              onFieldSubmitted: (_) => _submit(context),
            ),
            if (vm.errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                vm.errorMessage!,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: LoginColors.error,
                ),
              ),
            ],
            if (vm.isSent) ...[
              const SizedBox(height: 12),
              Text(
                'Permintaan terkirim. Silakan periksa email Anda.',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: LoginColors.link,
                ),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: vm.isLoading ? null : () => _submit(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  disabledBackgroundColor: Colors.black54,
                  foregroundColor: Colors.white,
                  elevation: 3,
                  shape: const StadiumBorder(),
                ),
                child: vm.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        'Kirim Petunjuk Reset',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}