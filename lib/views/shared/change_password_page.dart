// =============================================================================
// FILE : lib/views/shared/change_password_page.dart
//
// BUG 2 FIX – Change Password tidak mengubah password di server:
//
//   SEBELUMNYA:
//     _onUpdatePressed() hanya berisi Future.delayed() palsu. UI menampilkan
//     snackbar sukses tetapi tidak ada HTTP request yang dikirim ke server,
//     tidak ada Bearer token di header, dan tidak ada payload apapun.
//     Password tidak pernah berubah di database.
//
//   SESUDAH (PERBAIKAN):
//     1. _onUpdatePressed() mengirim HTTP POST ke endpoint /api/change-password
//        dengan body JSON { old_password, new_password, new_password_confirmation }.
//     2. Header Authorization: Bearer <token> diambil dari
//        Get.find<AuthController>().token dan disertakan di setiap request.
//     3. Response server divalidasi:
//        - 200/201 → snackbar sukses → pop halaman
//        - 422 (Unprocessable) → parse error dari body (contoh: password lama salah)
//        - Error lainnya → pesan generik
//        - Exception/network error → snackbar koneksi gagal
//
//   CATATAN:
//     - Sesuaikan AppConfig.baseUrl dengan URL backend Anda.
//     - Sesuaikan key JSON ('old_password', 'new_password',
//       'new_password_confirmation') dengan kontrak API backend Anda.
//     - Tidak ada perubahan apapun pada UI, tema, warna, layout, maupun asset.
// =============================================================================

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:ukl_pdam/features/auth/presentation/controllers/auth_controller.dart';
import 'package:ukl_pdam/utils/theme/app_theme.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  static const Color _navyDark   = Color(0xFF0D2137);
  static const Color _navyMid    = Color(0xFF0E3A6E);
  static const Color _navyDeep   = Color(0xFF001F54);
  static const Color _navyBright = Color(0xFF0D47A1);
  static const Color _bgScaffold = Color(0xFFF0F4FA);

  final _formKey               = GlobalKey<FormState>();
  final _oldPasswordCtrl       = TextEditingController();
  final _newPasswordCtrl       = TextEditingController();
  final _confirmPasswordCtrl   = TextEditingController();

  bool _obscureOld     = true;
  bool _obscureNew     = true;
  bool _obscureConfirm = true;
  bool _isLoading      = false;

  @override
  void dispose() {
    _oldPasswordCtrl.dispose();
    _newPasswordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  void _showSnack(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_rounded,
              color: Colors.white,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: isError ? AppColors.errorRed : AppColors.successGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: Duration(seconds: isError ? 3 : 2),
      ),
    );
  }

  // ==========================================================================
  // [BUG 2 FIX] _onUpdatePressed
  //
  // Mengganti simulasi Future.delayed dengan HTTP POST request nyata.
  // Bearer token diambil dari AuthController dan dikirim di header.
  // Payload berisi old_password, new_password, new_password_confirmation.
  // Response server divalidasi secara eksplisit.
  // ==========================================================================
  Future<void> _onUpdatePressed() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    // Validasi konfirmasi password di sisi client sebelum request
    final String newPass     = _newPasswordCtrl.text;
    final String confirmPass = _confirmPasswordCtrl.text;

    if (newPass != confirmPass) {
      _showSnack('Password baru dan konfirmasi tidak cocok.', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      // ----------------------------------------------------------------------
      // Ambil Bearer token dari AuthController.
      // Token ini wajib disertakan di header agar server dapat mengidentifikasi
      // user yang sedang login dan memvalidasi kepemilikan akun.
      // ----------------------------------------------------------------------
      final auth  = Get.find<AuthController>();
      final token = auth.token;

      // ----------------------------------------------------------------------
      // HTTP POST – kirim payload ganti password ke server.
      // Key JSON disesuaikan dengan standar Laravel Sanctum / API REST umum.
      // Sesuaikan dengan kontrak API backend Anda jika berbeda.
      // ----------------------------------------------------------------------
      final response = await http.post(
  Uri.parse('http://localhost:8000/api/change-password'), 
  headers: {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'Authorization': 'Bearer $token',
  }, //gatau bener apa ga pake local host
        body: jsonEncode({
          'old_password'              : _oldPasswordCtrl.text,
          'new_password'              : _newPasswordCtrl.text,
          'new_password_confirmation' : _confirmPasswordCtrl.text,
        }),
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (response.statusCode == 200 || response.statusCode == 201) {
        // --------------------------------------------------------------------
        // Sukses – server mengkonfirmasi password berhasil diubah.
        // --------------------------------------------------------------------
        _showSnack('Password berhasil diubah!', isError: false);

        await Future<void>.delayed(const Duration(milliseconds: 300));
        if (!mounted) return;
        Navigator.pop(context);

      } else if (response.statusCode == 422) {
        // --------------------------------------------------------------------
        // 422 Unprocessable Entity – biasanya password lama salah atau
        // validasi backend gagal. Parse pesan error dari body response.
        // --------------------------------------------------------------------
        String errorMessage = 'Password lama tidak sesuai.';
        try {
          final Map<String, dynamic> body =
              jsonDecode(response.body) as Map<String, dynamic>;

          // Format Laravel: { "message": "...", "errors": { "old_password": [...] } }
          if (body.containsKey('message')) {
            errorMessage = body['message'].toString();
          } else if (body.containsKey('errors')) {
            final errors = body['errors'] as Map<String, dynamic>;
            // Ambil pesan error pertama dari field manapun
            final firstErrorList = errors.values.first;
            if (firstErrorList is List && firstErrorList.isNotEmpty) {
              errorMessage = firstErrorList.first.toString();
            }
          }
        } catch (_) {
          // Gunakan pesan default jika body tidak bisa di-decode
        }

        _showSnack(errorMessage, isError: true);

      } else if (response.statusCode == 401) {
        // --------------------------------------------------------------------
        // 401 Unauthorized – token tidak valid atau sudah expired.
        // --------------------------------------------------------------------
        _showSnack(
          'Sesi Anda telah berakhir. Silakan login ulang.',
          isError: true,
        );

      } else {
        // --------------------------------------------------------------------
        // HTTP error lainnya (500, 403, dll.)
        // --------------------------------------------------------------------
        String errorMessage =
            'Gagal mengubah password (${response.statusCode}). Coba lagi.';
        try {
          final Map<String, dynamic> body =
              jsonDecode(response.body) as Map<String, dynamic>;
          if (body.containsKey('message')) {
            errorMessage = body['message'].toString();
          }
        } catch (_) {
          // Gunakan pesan default
        }

        _showSnack(errorMessage, isError: true);
      }

    } catch (e) {
      // ------------------------------------------------------------------------
      // Tangani network error (timeout, no internet, socket exception, dll.)
      // ------------------------------------------------------------------------
      if (!mounted) return;
      setState(() => _isLoading = false);

      _showSnack(
        'Koneksi gagal. Periksa jaringan Anda.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: _bgScaffold,
        body: Column(
          children: [
            _buildNavyHeader(),
            Expanded(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                child: _buildFormCard(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavyHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 48, left: 8, right: 20, bottom: 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_navyDeep, _navyBright, _navyMid, _navyDark],
          stops: [0.0, 0.4, 0.75, 1.0],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x400D47A1),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(top: -20, right: -10, child: _glowCircle(100, 0.08)),
          Positioned(bottom: 0, left: -15, child: _glowCircle(70, 0.06)),
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                tooltip: 'Kembali',
              ),
              const Expanded(
                child: Text(
                  'Ubah Password',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _glowCircle(double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(opacity),
      ),
    );
  }

  Widget _buildFormCard() {
    return Container(
      width: double.infinity,
      decoration: AppDecorations.premiumCard.copyWith(
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 26),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Keamanan Akun',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Gunakan password yang kuat dan unik',
              style: TextStyle(fontSize: 12.5, color: AppColors.textLight),
            ),
            const SizedBox(height: 22),
            const AppFieldLabel('Password Lama'),
            _buildPasswordField(
              controller: _oldPasswordCtrl,
              hint: 'Masukkan password lama',
              obscure: _obscureOld,
              onToggle: () => setState(() => _obscureOld = !_obscureOld),
              validator: (v) {
                if (v == null || v.isEmpty) {
                  return 'Password lama wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            const AppFieldLabel('Password Baru'),
            _buildPasswordField(
              controller: _newPasswordCtrl,
              hint: 'Minimal 6 karakter',
              obscure: _obscureNew,
              onToggle: () => setState(() => _obscureNew = !_obscureNew),
              validator: (v) {
                if (v == null || v.isEmpty) {
                  return 'Password baru wajib diisi';
                }
                if (v.length < 6) {
                  return 'Password minimal 6 karakter';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            const AppFieldLabel('Konfirmasi Password Baru'),
            _buildPasswordField(
              controller: _confirmPasswordCtrl,
              hint: 'Ulangi password baru',
              obscure: _obscureConfirm,
              onToggle: () =>
                  setState(() => _obscureConfirm = !_obscureConfirm),
              validator: (v) {
                if (v == null || v.isEmpty) {
                  return 'Konfirmasi password wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 28),
            AppPrimaryButton(
              label: 'Perbarui Password',
              icon: Icons.lock_reset_rounded,
              onPressed: _isLoading ? null : _onUpdatePressed,
              isLoading: _isLoading,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String hint,
    required bool obscure,
    required VoidCallback onToggle,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(fontSize: 15, color: AppColors.textDark),
      decoration: AppInputDecoration.standard(
        hint: hint,
        prefixIcon: const Icon(
          Icons.lock_outline_rounded,
          color: AppColors.primaryBlue,
          size: 22,
        ),
        suffixIcon: IconButton(
          icon: Icon(
            obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            color: AppColors.textLight,
            size: 20,
          ),
          onPressed: onToggle,
        ),
      ),
      validator: validator,
    );
  }
}