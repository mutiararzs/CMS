import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../utils/login_colors.dart';
import '../viewmodels/ubah_sandi_viewmodel.dart';

class UbahSandiView extends StatelessWidget {
  const UbahSandiView({super.key});

  Future<void> _save(BuildContext context) async {
    final vm = context.read<UbahSandiViewModel>();
    final success = await vm.save();

    if (!context.mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kata sandi berhasil diubah.'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UbahSandiViewModel>(
      builder: (context, vm, child) {
        return Container(
          color: const Color(0xFFE5E7EB), // warna abu-abu di kiri-kanan
          alignment: Alignment.center,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Scaffold(
              backgroundColor: LoginColors.background,
              appBar: AppBar(
                backgroundColor: LoginColors.background,
                elevation: 0,
                foregroundColor: LoginColors.textDark,
                title: Text(
                  'Ubah Kata Sandi',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: LoginColors.textDark,
                  ),
                ),
              ),
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: vm.formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 12),
                      const Icon(
                        Icons.lock_outline_rounded,
                        size: 56,
                        color: LoginColors.link,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Perbarui Kata Sandi',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: LoginColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Masukkan kata sandi lama dan buat kata sandi baru untuk akunmu.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: LoginColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 28),

                      _buildPasswordField(
                        label: 'Kata Sandi Saat Ini',
                        controller: vm.currentPasswordController,
                        obscure: vm.obscureCurrent,
                        onToggle: () => vm.toggleObscure('current'),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Kata sandi saat ini wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 18),

                      _buildPasswordField(
                        label: 'Kata Sandi Baru',
                        controller: vm.newPasswordController,
                        obscure: vm.obscureNew,
                        onToggle: () => vm.toggleObscure('new'),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Kata sandi baru wajib diisi';
                          }
                          if (value.length < 6) {
                            return 'Kata sandi minimal 6 karakter';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 18),

                      _buildPasswordField(
                        label: 'Konfirmasi Kata Sandi Baru',
                        controller: vm.confirmPasswordController,
                        obscure: vm.obscureConfirm,
                        onToggle: () => vm.toggleObscure('confirm'),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Konfirmasi kata sandi wajib diisi';
                          }
                          if (value != vm.newPasswordController.text) {
                            return 'Konfirmasi kata sandi tidak sama';
                          }
                          return null;
                        },
                      ),

                      if (vm.errorMessage != null) ...[
                        const SizedBox(height: 16),
                        Text(
                          vm.errorMessage!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 13,
                          ),
                        ),
                      ],

                      const SizedBox(height: 28),
                      SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          onPressed: vm.isLoading
                              ? null
                              : () => _save(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: LoginColors.link,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: LoginColors.link.withValues(
                              alpha: 0.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                          ),
                          child: vm.isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  'Simpan Kata Sandi',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPasswordField({
    required String label,
    required TextEditingController controller,
    required bool obscure,
    required VoidCallback onToggle,
    required String? Function(String?) validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: LoginColors.textDark,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: obscure,
          validator: validator,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            color: LoginColors.textDark,
          ),
          decoration: InputDecoration(
            hintText: 'Masukkan $label',
            hintStyle: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: LoginColors.textMuted,
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            suffixIcon: IconButton(
              onPressed: onToggle,
              icon: Icon(
                obscure ? Icons.visibility_off : Icons.visibility,
                size: 20,
                color: LoginColors.textMuted,
              ),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: LoginColors.divider),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: LoginColors.divider),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: LoginColors.link,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.red),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.red),
            ),
          ),
        ),
      ],
    );
  }
}