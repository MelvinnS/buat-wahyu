// =============================================================================
// FILE : lib/views/shared/edit_profile_page.dart
//
// BUG 1 FIX – Edit Profile tidak reaktif di ProfilePage:
//
//   SEBELUMNYA:
//     _onSavePressed() hanya berisi Future.delayed() palsu, tidak pernah
//     memanggil API maupun mengupdate AuthController. Akibatnya Obx() di
//     profile_page.dart tidak pernah mendapat sinyal perubahan, sehingga
//     nama & nomor telepon di header profil tidak berubah setelah edit.
//
//   SESUDAH (PERBAIKAN):
//     1. _onSavePressed() mengirim HTTP PUT ke endpoint /api/profile dengan
//        body JSON {name, phone, address} dan header Authorization Bearer.
//     2. Jika response 200/201, langsung memanggil auth.updateUserData() yang
//        mengupdate RxString di AuthController.
//     3. Karena displayName, displayPhone, displayAddress di AuthController
//        adalah Rx variable, Obx() di profile_page.dart otomatis re-render
//        tanpa perlu setState, reload, atau navigasi ulang.
//
//   CATATAN:
//     - Sesuaikan AppConfig.baseUrl dengan URL backend Anda.
//     - Sesuaikan key JSON ('name', 'phone', 'address') dengan kontrak API
//       backend Anda jika berbeda.
//     - Tidak ada perubahan apapun pada UI, tema, warna, layout, maupun asset.
// =============================================================================

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:ukl_pdam/features/auth/presentation/controllers/auth_controller.dart';
import 'package:ukl_pdam/utils/theme/app_theme.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({
    super.key,
    required this.initialName,
    required this.initialPhone,
    required this.initialAddress,
  });

  final String initialName;
  final String initialPhone;
  final String initialAddress;

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  static const Color _navyDark   = Color(0xFF0D2137);
  static const Color _navyMid    = Color(0xFF0E3A6E);
  static const Color _navyDeep   = Color(0xFF001F54);
  static const Color _navyBright = Color(0xFF0D47A1);
  static const Color _bgScaffold = Color(0xFFF0F4FA);

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _addressCtrl;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl    = TextEditingController(text: widget.initialName);
    _phoneCtrl   = TextEditingController(text: widget.initialPhone);
    _addressCtrl = TextEditingController(text: widget.initialAddress);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  // ==========================================================================
  // [BUG 1 FIX] _onSavePressed
  //
  // Mengganti simulasi Future.delayed dengan HTTP PUT request nyata ke backend.
  // Setelah server merespons sukses (status 200/201), memanggil
  // auth.updateUserData() untuk memperbarui RxString di AuthController,
  // sehingga Obx() di profile_page.dart langsung re-render secara reaktif.
  // ==========================================================================
  Future<void> _onSavePressed() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final auth  = Get.find<AuthController>();
      final token = auth.token; // Bearer token dari AuthController

      // ----------------------------------------------------------------------
      // HTTP PUT – kirim data profil ke server.
      // Sesuaikan AppConfig.baseUrl dan key JSON dengan backend Anda.
      // ----------------------------------------------------------------------
      final response = await http.post(
  Uri.parse('http://localhost:8000/api/change-password'), 
  headers: {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'Authorization': 'Bearer $token',
  }, // GATAU JUGA BNR APA GA ============================================================================
        body: jsonEncode({
          'name'    : _nameCtrl.text.trim(),
          'phone'   : _phoneCtrl.text.trim(),
          'address' : _addressCtrl.text.trim(),
        }),
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (response.statusCode == 200 || response.statusCode == 201) {
        // --------------------------------------------------------------------
        // UPDATE REACTIVE STATE:
        // Panggil updateUserData() di AuthController untuk mengupdate RxString.
        // Obx() di profile_page.dart mendengar perubahan ini dan otomatis
        // re-render nama, nomor telepon, dan alamat tanpa perlu reload halaman.
        // --------------------------------------------------------------------
        if (response.statusCode == 200 || response.statusCode == 201) {
  // ---------------------------------------------------------------
  // SINKRONISASI DATA KE AuthController
  //
  // Panggil refreshCurrentProfile() yang sudah ada di controller.
  // Method ini fetch ulang data user terbaru dari server lalu
  // assign ke currentUser.value (Rxn<AuthUser>).
  // Karena displayName / displayPhone / displayAddress adalah getter
  // yang membaca dari currentUser.value, semua Obx() di ProfilePage
  // otomatis re-render begitu currentUser.value berubah.
  // ---------------------------------------------------------------
  await auth.refreshCurrentProfile();

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: const Row(
        children: [
          Icon(Icons.check_circle_rounded, color: Colors.white, size: 22),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Profil berhasil diperbarui!',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
        ],
      ),
      backgroundColor: AppColors.successGreen,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 2),
    ),
  );

  await Future<void>.delayed(const Duration(milliseconds: 300));
  if (!mounted) return;
  Navigator.pop(context);
} else {
        // --------------------------------------------------------------------
        // Tangani HTTP error dari server (4xx / 5xx).
        // Decode body untuk mengambil pesan error jika tersedia.
        // --------------------------------------------------------------------
        String errorMessage = 'Gagal memperbarui profil. Coba lagi.';
        try {
          final Map<String, dynamic> body =
              jsonDecode(response.body) as Map<String, dynamic>;
          if (body.containsKey('message')) {
            errorMessage = body['message'].toString();
          }
        } catch (_) {
          // Biarkan pesan default jika body tidak bisa di-decode
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    errorMessage,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.errorRed,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
            duration: const Duration(seconds: 3),
          ),
        );
}}
    } catch (e) {
      // ------------------------------------------------------------------------
      // Tangani network error (timeout, no internet, dll.)
      // ------------------------------------------------------------------------
      if (!mounted) return;
      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.wifi_off_rounded, color: Colors.white, size: 22),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Koneksi gagal. Periksa jaringan Anda.',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.errorRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 3),
        ),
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
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Transform.translate(
                        offset: const Offset(0, -44),
                        child: _buildAvatarSection(),
                      ),
                      Transform.translate(
                        offset: const Offset(0, -28),
                        child: _buildFormCard(),
                      ),
                    ],
                  ),
                ),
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
      padding: const EdgeInsets.only(top: 48, left: 8, right: 20, bottom: 56),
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
                  'Ubah Profil',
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

  Widget _buildAvatarSection() {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: _navyDark.withOpacity(0.2),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const CircleAvatar(
            radius: 52,
            backgroundColor: Color(0xFFE3F2FD),
            child: Icon(
              Icons.person_rounded,
              size: 56,
              color: Color(0xFF0D47A1),
            ),
          ),
        ),
        GestureDetector(
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Fitur ubah foto profil segera hadir.'),
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFF1565C0),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: _navyDark.withOpacity(0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.camera_alt_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFormCard() {
    return Container(
      width: double.infinity,
      decoration: AppDecorations.premiumCard.copyWith(
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Data Profil',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Perbarui informasi akun Anda',
            style: TextStyle(fontSize: 12.5, color: AppColors.textLight),
          ),
          const SizedBox(height: 22),
          const AppFieldLabel('Nama Lengkap'),
          _buildField(
            controller: _nameCtrl,
            hint: 'Masukkan nama lengkap',
            icon: Icons.badge_outlined,
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'Nama lengkap wajib diisi';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          const AppFieldLabel('Nomor Telepon'),
          _buildField(
            controller: _phoneCtrl,
            hint: 'Contoh: 081234567890',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-\s]')),
            ],
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'Nomor telepon wajib diisi';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          const AppFieldLabel('Alamat'),
          _buildField(
            controller: _addressCtrl,
            hint: 'Masukkan alamat lengkap',
            icon: Icons.location_on_outlined,
            maxLines: 3,
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'Alamat wajib diisi';
              }
              return null;
            },
          ),
          const SizedBox(height: 28),
          AppPrimaryButton(
            label: 'Simpan Perubahan',
            icon: Icons.save_outlined,
            onPressed: _isLoading ? null : _onSavePressed,
            isLoading: _isLoading,
          ),
        ],
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLines: maxLines,
      style: const TextStyle(fontSize: 15, color: AppColors.textDark),
      decoration: AppInputDecoration.standard(
        hint: hint,
        prefixIcon: Icon(icon, color: AppColors.primaryBlue, size: 22),
      ),
      validator: validator,
    );
  }
}