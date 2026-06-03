// =============================================================================
// FILE : lib/views/auth/register_page.dart
//
// Pendaftaran akun WARGA (Customer) saja — Admin tidak boleh didaftarkan
// dari aplikasi publik (arsitektur keamanan PDAM).
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:ukl_pdam/features/auth/presentation/controllers/auth_controller.dart';
import 'package:ukl_pdam/utils/theme/app_theme.dart';
import 'package:ukl_pdam/views/auth/login_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // ── Palet Premium Navy Blue ───────────────────────────────────────────────
  static const Color _navyDark   = Color(0xFF0D2137);
  static const Color _navyMid    = Color(0xFF0E3A6E);
  static const Color _navyDeep   = Color(0xFF001F54);
  static const Color _navyBright = Color(0xFF0D47A1);
  static const Color _accentBlue = Color(0xFF1565C0);

  final _formKey = GlobalKey<FormState>();

  final _nameCtrl     = TextEditingController();
  final _emailCtrl    = TextEditingController();
  final _accountCtrl  = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl  = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm  = true;

  late final AuthController _auth;

  @override
  void initState() {
    super.initState();
    _auth = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>()
        : Get.put(AuthController());
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _accountCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _onRegisterPressed() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final bool ok = await _auth.registerCustomer(
      name: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      customerNumber: _accountCtrl.text.trim(),
      password: _passwordCtrl.text,
    );

    if (!mounted || !ok) return;

    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;

    Get.off(
      () => const LoginPage(),
      transition: Transition.fadeIn,
      duration: const Duration(milliseconds: 350),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: _navyDark,
        body: Stack(
          children: [
            _buildBackground(),
            SafeArea(
              child: Column(
                children: [
                  _buildHeader(),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                      child: _buildFormCard(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Background gradient + ornamen ─────────────────────────────────────────

  Widget _buildBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_navyDeep, _navyBright, _navyMid, _navyDark],
          stops: [0.0, 0.35, 0.7, 1.0],
        ),
      ),
      child: Stack(
        children: [
          Positioned(top: -40, right: -30, child: _glowCircle(140, 0.08)),
          Positioned(top: 80, left: -20, child: _glowCircle(90, 0.06)),
          Positioned(bottom: 120, right: 40, child: _glowCircle(60, 0.07)),
          Positioned(
            bottom: 40,
            left: MediaQuery.sizeOf(context).width * 0.3,
            child: _glowCircle(36, 0.09),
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

  // ── Header ────────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            onPressed: () => Get.back(),
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: Colors.white, size: 20),
            tooltip: 'Kembali',
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.25),
                        ),
                      ),
                      child: const Icon(
                        Icons.person_add_alt_1_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Daftar Akun Warga',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.2,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Layanan PDAM untuk pelanggan',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.cyanAccent.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.cyanAccent.withOpacity(0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.verified_user_outlined,
                          color: AppColors.cyanAccent.withOpacity(0.95),
                          size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Pendaftaran hanya untuk Warga/Pelanggan. '
                          'Akun Admin tidak tersedia di aplikasi ini.',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.88),
                            fontSize: 11.5,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Form card ─────────────────────────────────────────────────────────────

  Widget _buildFormCard() {
    return Container(
      decoration: AppDecorations.premiumCard.copyWith(
        borderRadius: BorderRadius.circular(28),
      ),
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 28),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Form Pendaftaran',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Lengkapi data Anda untuk mengakses layanan PDAM',
              style: TextStyle(fontSize: 12.5, color: AppColors.textLight),
            ),
            const SizedBox(height: 22),
            const AppFieldLabel('Nama Lengkap'),
            _buildTextField(
              controller: _nameCtrl,
              hint: 'Masukkan nama lengkap',
              icon: Icons.badge_outlined,
              textInputAction: TextInputAction.next,
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Nama lengkap wajib diisi';
                }
                if (v.trim().length < 3) {
                  return 'Nama minimal 3 karakter';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            const AppFieldLabel('Email'),
            _buildTextField(
              controller: _emailCtrl,
              hint: 'contoh@email.com',
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Email wajib diisi';
                }
                final email = v.trim();
                if (!RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[\w\-]{2,}$')
                    .hasMatch(email)) {
                  return 'Format email tidak valid';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            const AppFieldLabel('Nomor Rekening Air / ID Pelanggan'),
            _buildTextField(
              controller: _accountCtrl,
              hint: 'Contoh: 00123456789',
              icon: Icons.water_drop_outlined,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Nomor rekening / ID pelanggan wajib diisi';
                }
                if (v.trim().length < 6) {
                  return 'Minimal 6 digit nomor pelanggan';
                }
                return null;
              },
            ),
            const SizedBox(height: 6),
            Text(
              'Nomor ini tertera pada tagihan air PDAM Anda',
              style: TextStyle(
                fontSize: 11,
                color: _accentBlue.withOpacity(0.85),
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 16),
            const AppFieldLabel('Password'),
            _buildTextField(
              controller: _passwordCtrl,
              hint: 'Minimal 6 karakter',
              icon: Icons.lock_outline_rounded,
              obscure: _obscurePassword,
              textInputAction: TextInputAction.next,
              onToggleObscure: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
              validator: (v) {
                if (v == null || v.isEmpty) {
                  return 'Password wajib diisi';
                }
                if (v.length < 6) {
                  return 'Password minimal 6 karakter';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            const AppFieldLabel('Konfirmasi Password'),
            _buildTextField(
              controller: _confirmCtrl,
              hint: 'Ulangi password',
              icon: Icons.lock_person_outlined,
              obscure: _obscureConfirm,
              textInputAction: TextInputAction.done,
              onSubmitted: () => _onRegisterPressed(),
              onToggleObscure: () =>
                  setState(() => _obscureConfirm = !_obscureConfirm),
              validator: (v) {
                if (v == null || v.isEmpty) {
                  return 'Konfirmasi password wajib diisi';
                }
                if (v != _passwordCtrl.text) {
                  return 'Password tidak cocok';
                }
                return null;
              },
            ),
            const SizedBox(height: 28),
            Obx(
              () => AppPrimaryButton(
                label: 'Daftar Sekarang',
                icon: Icons.how_to_reg_rounded,
                onPressed: _onRegisterPressed,
                isLoading: _auth.isLoading.value,
              ),
            ),
            const SizedBox(height: 18),
            Center(
              child: GestureDetector(
                onTap: () => Get.back(),
                child: RichText(
                  text: const TextSpan(
                    style: TextStyle(fontSize: 13.5, color: AppColors.textMedium),
                    children: [
                      TextSpan(text: 'Sudah punya akun?  '),
                      TextSpan(
                        text: 'Login di sini',
                        style: TextStyle(
                          color: AppColors.primaryBlue,
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.underline,
                        ),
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction textInputAction = TextInputAction.next,
    bool obscure = false,
    VoidCallback? onToggleObscure,
    VoidCallback? onSubmitted,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      obscureText: obscure,
      inputFormatters: inputFormatters,
      style: const TextStyle(fontSize: 15, color: AppColors.textDark),
      onFieldSubmitted: onSubmitted != null ? (_) => onSubmitted() : null,
      decoration: AppInputDecoration.standard(
        hint: hint,
        prefixIcon: Icon(icon, color: AppColors.primaryBlue, size: 22),
        suffixIcon: onToggleObscure != null
            ? IconButton(
                icon: Icon(
                  obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: AppColors.textLight,
                  size: 20,
                ),
                onPressed: onToggleObscure,
              )
            : null,
      ),
      validator: validator,
    );
  }
}
