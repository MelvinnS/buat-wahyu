// =============================================================================
// FILE : lib/views/auth/dashboard_gateway_page.dart
// FUNGSI: Halaman "Pilih Dashboard" yang muncul setelah login berhasil.
//         Sesuai desain PDF halaman 1 — screen paling kanan (state berhasil).
//
// MENERIMA PARAMETER:
//   role (String) — 'admin' atau 'customer'
//   Nilai ini dikirim dari LoginPage setelah API merespons berhasil.
//
// NAVIGASI:
//   → Admin Dashboard    : Tap kartu biru  → AdminHomePage (TODO)
//   → Customer Dashboard : Tap kartu teal  → CustomerHomePage (TODO)
// =============================================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ukl_pdam/views/admin/admin_shell.dart';
import 'package:ukl_pdam/views/customer/customer_shell.dart';
import '../../utils/theme/app_theme.dart';

class DashboardGatewayPage extends StatefulWidget {
  /// Role yang sudah diverifikasi oleh server.
  /// Gunakan nilai ini untuk menentukan routing default.
  /// Nilai valid: 'admin' | 'customer'
  final String role;

  const DashboardGatewayPage({
    super.key,
    required this.role,
  });

  @override
  State<DashboardGatewayPage> createState() => _DashboardGatewayPageState();
}

class _DashboardGatewayPageState extends State<DashboardGatewayPage>
    with TickerProviderStateMixin {

  // ── Animasi ───────────────────────────────────────────────────────────────
  // Setiap elemen muncul berurutan (staggered) untuk kesan premium.
  late final AnimationController _masterCtrl;

  late final Animation<double>  _checkScale;  // Lingkaran centang membesar
  late final Animation<double>  _checkFade;   // Teks "Login Berhasil" muncul
  late final Animation<Offset>  _cardSlide;   // Kartu putih naik dari bawah
  late final Animation<double>  _cardFade;    // Kartu putih fade in

  @override
  void initState() {
    super.initState();

    // Satu AnimationController untuk semua animasi (total 900ms)
    _masterCtrl = AnimationController(
      vsync   : this,
      duration: const Duration(milliseconds: 900),
    );

    // 0–40%: Lingkaran centang muncul dengan efek "pop"
    _checkScale = CurvedAnimation(
      parent: _masterCtrl,
      curve : const Interval(0.0, 0.45, curve: Curves.elasticOut),
    );

    // 20–55%: Teks sukses fade in
    _checkFade = CurvedAnimation(
      parent: _masterCtrl,
      curve : const Interval(0.20, 0.55, curve: Curves.easeIn),
    );

    // 45–100%: Kartu pilihan naik dari bawah
    _cardSlide = Tween<Offset>(
      begin: const Offset(0, 0.18),
      end   : Offset.zero,
    ).animate(CurvedAnimation(
      parent: _masterCtrl,
      curve : const Interval(0.45, 1.0, curve: Curves.easeOutCubic),
    ));

    _cardFade = CurvedAnimation(
      parent: _masterCtrl,
      curve : const Interval(0.45, 1.0, curve: Curves.easeIn),
    );

    // Mulai animasi setelah frame pertama selesai dirender
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _masterCtrl.forward();
    });
  }

  @override
  void dispose() {
    _masterCtrl.dispose();
    super.dispose();
  }

  // ==========================================================================
  // NAVIGASI
  // ==========================================================================

  void _goToAdmin() {
  Get.offAll(
    () => const AdminShell(),
    transition: Transition.fadeIn,
    duration  : const Duration(milliseconds: 400),
  );
}

  void _goToCustomer() {
    Get.offAll(
      () => const CustomerShell(),
      transition: Transition.fadeIn,
      duration  : const Duration(milliseconds: 400),
    );
  }

  // ==========================================================================
  // BUILD
  // ==========================================================================
  @override
  Widget build(BuildContext context) {
    return AppBackground(
      // Tidak perlu resize karena tidak ada keyboard di screen ini
      resizeToAvoidBottomInset: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child  : Column(
          children: [
            const SizedBox(height: 64),

            // ── SECTION 1: Ikon Centang + Teks "Login Berhasil" ──────────
            _buildSuccessSection(),

            const SizedBox(height: 36),

            // ── SECTION 2: Kartu Putih "Pilih Dashboard" ─────────────────
            _buildSelectionCard(),

            const Spacer(),

            // ── Footer: Catatan berpindah dashboard ───────────────────────
            _buildFooterNote(),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // SUB-WIDGET BUILDERS
  // ==========================================================================

  // ── Section sukses: animasi centang + teks ────────────────────────────────
  Widget _buildSuccessSection() {
    return Column(
      children: [
        // Lingkaran biru dengan ikon centang — muncul dengan animasi scale
        ScaleTransition(
          scale: _checkScale,
          child: Container(
            width      : 100,
            height     : 100,
            decoration : BoxDecoration(
              shape: BoxShape.circle,
              // Glow effect di belakang lingkaran
              boxShadow: [
                BoxShadow(
                  color     : AppColors.cyanAccent.withOpacity(0.45),
                  blurRadius: 30,
                  spreadRadius: 4,
                ),
              ],
              gradient: const RadialGradient(
                colors: [AppColors.lightBlue, AppColors.primaryBlue],
                center: Alignment(-0.3, -0.3),
              ),
            ),
            child: const Icon(
              Icons.check_rounded,
              color: AppColors.white,
              size : 54,
            ),
          ),
        ),

        const SizedBox(height: 22),

        // Teks "Login Berhasil!" — fade in
        FadeTransition(
          opacity: _checkFade,
          child  : Column(
            children: [
              const Text(
                'Login Berhasil!',
                style: TextStyle(
                  fontSize  : 26,
                  fontWeight: FontWeight.bold,
                  color     : AppColors.white,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Pilih dashboard yang ingin Anda akses',
                textAlign: TextAlign.center,
                style    : TextStyle(
                  fontSize: 14,
                  color   : AppColors.white.withOpacity(0.72),
                  height  : 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Kartu putih dengan dua pilihan dashboard ──────────────────────────────
  Widget _buildSelectionCard() {
    return SlideTransition(
      position: _cardSlide,
      child   : FadeTransition(
        opacity: _cardFade,
        child  : Container(
          decoration: AppDecorations.premiumCard,
          padding   : const EdgeInsets.all(22),
          child     : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Judul kartu
              const Text(
                'Pilih Dashboard',
                style: TextStyle(
                  fontSize  : 17,
                  fontWeight: FontWeight.w700,
                  color     : AppColors.textDark,
                ),
              ),

              const SizedBox(height: 16),

              // ── Kartu Admin (Biru) ─────────────────────────────────────
              _buildRoleCard(
                label      : 'Admin Dashboard',
                description: 'Manage system, users,\nand billing reports',
                icon       : Icons.admin_panel_settings_outlined,
                color      : AppColors.adminBlue,
                isHighlighted: widget.role == 'admin',
                onTap      : _goToAdmin,
              ),

              const SizedBox(height: 14),

              // ── Kartu Customer (Teal) ──────────────────────────────────
              _buildRoleCard(
                label      : 'Customer Dashboard',
                description: 'View usage statistics,\nbills, and payments',
                icon       : Icons.person_outline_rounded,
                color      : AppColors.customerTeal,
                isHighlighted: widget.role == 'customer',
                onTap      : _goToCustomer,
              ),

              const SizedBox(height: 16),

              // ── Catatan pindah dashboard ───────────────────────────────
              Container(
                padding   : const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical  : 10,
                ),
                decoration: BoxDecoration(
                  color        : AppColors.inputFill,
                  borderRadius : BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      size : 16,
                      color: AppColors.textLight,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Anda dapat berpindah dashboard kapan saja di menu profil',
                        style: TextStyle(
                          fontSize: 11.5,
                          color   : AppColors.textLight,
                          height  : 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Single dashboard role card (Admin atau Customer) ─────────────────────
  Widget _buildRoleCard({
    required String      label,
    required String      description,
    required IconData    icon,
    required Color       color,
    required VoidCallback onTap,
    bool isHighlighted = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration  : const Duration(milliseconds: 200),
        decoration: AppDecorations.dashboardCard(color).copyWith(
          // Jika ini adalah role login user saat ini, beri border highlight
          border: isHighlighted
              ? Border.all(color: Colors.white.withOpacity(0.5), width: 2)
              : null,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child  : Row(
          children: [
            // ── Ikon di dalam lingkaran putih semi-transparan ────────────
            Container(
              width     : 48,
              height    : 48,
              decoration: BoxDecoration(
                color : Colors.white.withOpacity(0.20),
                shape : BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 26),
            ),

            const SizedBox(width: 16),

            // ── Teks Label + Deskripsi ───────────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize  : 15,
                      fontWeight: FontWeight.w700,
                      color     : AppColors.white,
                      letterSpacing: 0.1,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 12,
                      color   : Colors.white.withOpacity(0.78),
                      height  : 1.4,
                    ),
                  ),
                ],
              ),
            ),

            // ── Tombol panah ─────────────────────────────────────────────
            Container(
              width     : 32,
              height    : 32,
              decoration: BoxDecoration(
                color : Colors.white.withOpacity(0.20),
                shape : BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.white,
                size : 15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Footer note di bawah layar ────────────────────────────────────────────
  Widget _buildFooterNote() {
    return FadeTransition(
      opacity: _cardFade,
      child  : Text(
        'PDAM Water Utility System  •  v1.0.0',
        style: TextStyle(
          fontSize: 11,
          color   : AppColors.white.withOpacity(0.40),
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}