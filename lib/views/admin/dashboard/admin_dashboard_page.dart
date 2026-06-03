// =============================================================================
// FILE : lib/views/admin/dashboard/admin_dashboard_page.dart
//
// DESKRIPSI:
//   Halaman Dashboard Admin bertema LIGHT PREMIUM yang bersih, modern, dan
//   elegan. Menampilkan sapaan header, 3 kartu statistik analytics, alert
//   verifikasi pembayaran, dan grafik batang penggunaan air bulanan.
//
// ARSITEKTUR:
//   - Murni StatelessWidget — reaktivitas pakai Obx() dari GetX.
//   - TIDAK menyertakan BottomNavigationBar (sudah dihandle admin_shell.dart).
//   - Background ornamen menggunakan "assets/images/percikan.png" dengan
//     fallback gradient transparan jika aset belum tersedia.
//
// REFERENSI:
//   Controller : lib/features/auth/presentation/controllers/auth_controller.dart
//   Shell      : lib/features/auth/presentation/controllers/admin_shell_controller.dart
// =============================================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ukl_pdam/features/notification/data/repositories/notification_repository.dart';
import 'package:ukl_pdam/features/notification/presentation/controllers/admin_notification_controller.dart';
import 'package:ukl_pdam/features/notification/presentation/views/admin_notification_screen.dart';

import 'package:ukl_pdam/features/auth/presentation/controllers/auth_controller.dart';
import 'package:ukl_pdam/features/auth/presentation/controllers/admin_shell_controller.dart';
import 'package:ukl_pdam/views/admin/billing/bill_management_page.dart';

// =============================================================================
// HALAMAN UTAMA: AdminDashboardPage
// =============================================================================

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  // ---------------------------------------------------------------------------
  // PALET WARNA (sesuai desain UI mockup light-theme PDAM)
  // ---------------------------------------------------------------------------

  /// Background halaman abu muda premium
  static const Color _scaffoldBg = Color(0xFFF4F7FA);

  /// Navy gelap utama untuk teks judul
  static const Color _darkNavy = Color(0xFF0D1B2A);

  /// Biru utama PDAM — ikon, tombol, aksen
  static const Color _primaryBlue = Color(0xFF1976D2);

  /// Biru lebih terang untuk gradasi ikon
  static const Color _lightBlue = Color(0xFF42A5F5);

  /// Biru soft untuk background lingkaran ikon
  static const Color _iconCircleBg = Color(0xFFE3F2FD);

  /// Warna kartu putih bersih
  static const Color _cardWhite = Color(0xFFFFFFFF);

  /// Teks utama gelap
  static const Color _textPrimary = Color(0xFF1A2332);

  /// Teks sekunder abu
  static const Color _textSecondary = Color(0xFF78909C);

  /// Merah badge notifikasi
  static const Color _badgeRed = Color(0xFFE53935);

  /// Oranye untuk alert verifikasi
  static const Color _alertOrange = Color(0xFFF57C00);

  /// Background alert oranye super lembut
  static const Color _alertBg = Color(0xFFFFF8F0);

  /// Border alert amber tipis
  static const Color _alertBorder = Color(0xFFFFE0B2);

  // ---------------------------------------------------------------------------
  // DATA GRAFIK STATIS (dummy — nanti dari API)
  // ---------------------------------------------------------------------------

  static const List<Map<String, dynamic>> _chartData = [
    {'label': '1-5\nFeb', 'value': 18250.0},
    {'label': '6-10\nFeb', 'value': 22480.0},
    {'label': '11-15\nFeb', 'value': 25760.0},
    {'label': '16-20\nFeb', 'value': 21430.0},
    {'label': '21-25\nFeb', 'value': 19860.0},
    {'label': '26-28\nFeb', 'value': 17900.0},
  ];

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final AuthController auth = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: _scaffoldBg,
      body: Stack(
        children: [
          // ── LAYER 1: Background Ornamen Percikan Air ──────────────────
          _buildBackgroundOrnaments(),

          // ── LAYER 2: Konten Utama (Scrollable) ────────────────────────
          SafeArea(
            child: RefreshIndicator(
              onRefresh: () async {
                await Future.delayed(const Duration(milliseconds: 800));
                // TODO: await controller.fetchDashboardData();
              },
              color: _primaryBlue,
              backgroundColor: _cardWhite,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── 1. HEADER SECTION ────────────────────────────────
                    _buildHeaderSection(auth),

                    const SizedBox(height: 28),

                    // ── 2. INFO CARD ANALYTICS (3 Kartu) ─────────────────
                    _buildAnalyticsCards(),

                    const SizedBox(height: 20),

                    // ── 3. ALERT BOX "BUTUH VERIFIKASI" ──────────────────
                    _buildVerificationAlert(),

                    const SizedBox(height: 24),

                    // ── 4. STATISTIK GRAFIK BATANG ────────────────────────
                    _buildChartSection(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // BACKGROUND ORNAMEN PERCIKAN AIR
  // ==========================================================================

  Widget _buildBackgroundOrnaments() {
    return Stack(
      children: [
        // Ornamen Kanan Atas (di belakang header)
        Positioned(
          top: -20,
          right: -40,
          child: Opacity(
            opacity: 0.12,
            child: Image.asset(
              'assets/images/percikan.png',
              width: 280,
              height: 280,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      _lightBlue.withOpacity(0.12),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),

        // Ornamen Kanan Bawah (di atas area bottom nav)
        Positioned(
          bottom: -30,
          right: -50,
          child: Opacity(
            opacity: 0.10,
            child: Image.asset(
              'assets/images/percikan.png',
              width: 320,
              height: 320,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Container(
                width: 320,
                height: 320,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      _lightBlue.withOpacity(0.10),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================================================
  // 1. HEADER SECTION
  // ==========================================================================

  Widget _buildHeaderSection(AuthController auth) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Sisi Kiri: Sapaan
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Obx(() {
                final String name =
                    auth.currentUser.value?.name ?? 'Admin';
                return Text(
                  'Halo, $name!',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: _darkNavy,
                    height: 1.2,
                    letterSpacing: -0.3,
                  ),
                );
              }),
              const SizedBox(height: 6),
              const Text(
                'Selamat datang di Dashboard PDAM',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                  color: _textSecondary,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 12),

        // Sisi Kanan: Ikon Lonceng Notifikasi + Badge
        _buildNotificationBell(),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // SUB-WIDGET: Ikon Lonceng Notifikasi dengan Badge
  // ---------------------------------------------------------------------------

 Widget _buildNotificationBell() {
  // Pastikan controller tersedia, jika belum di-put maka put sekarang
  final controller = Get.put(
    AdminNotificationController(Get.put(NotificationRepository())),
  );

  return Obx(() {
    final count = controller.unreadCount;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          onPressed: () => Get.to(() => const AdminNotificationScreen()),
        ),
        if (count > 0)
          Positioned(
            top: 6,
            right: 6,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  count > 99 ? '99+' : '$count',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  });
}

  // ==========================================================================
  // 2. INFO CARD ANALYTICS (3 Kartu Horizontal)
  // ==========================================================================

  Widget _buildAnalyticsCards() {
    return Row(
      children: [
        // Kartu 1: Total Pelanggan
        Expanded(
          child: _buildInfoCard(
            icon: Icons.people_rounded,
            title: 'Total Pelanggan',
            value: '1.248',
          ),
        ),

        const SizedBox(width: 10),

        // Kartu 2: Layanan Aktif
        Expanded(
          child: _buildInfoCard(
            icon: Icons.plumbing_rounded,
            title: 'Layanan Aktif',
            value: '1.102',
          ),
        ),

        const SizedBox(width: 10),

        // Kartu 3: Total Tagihan
        Expanded(
          child: _buildInfoCard(
            iconText: 'Rp',
            title: 'Total Tagihan',
            value: 'Rp 256.400.000',
            isCompact: true,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // SUB-WIDGET: Satu Kartu Info Statistik
  // ---------------------------------------------------------------------------

  Widget _buildInfoCard({
    IconData? icon,
    String? iconText,
    required String title,
    required String value,
    bool isCompact = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      decoration: BoxDecoration(
        color: _cardWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
            spreadRadius: 0,
          ),
          BoxShadow(
            color: _primaryBlue.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Lingkaran ikon biru soft
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: _iconCircleBg,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: icon != null
                  ? Icon(icon, color: _primaryBlue, size: 26)
                  : Text(
                      iconText ?? '',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: _primaryBlue,
                      ),
                    ),
            ),
          ),

          const SizedBox(height: 10),

          // Judul label
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: _textSecondary,
              height: 1.3,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),

          const SizedBox(height: 6),

          // Nilai angka besar
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: isCompact ? 14 : 20,
                fontWeight: FontWeight.w800,
                color: _textPrimary,
                letterSpacing: isCompact ? -0.2 : 0.2,
                height: 1.1,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // 3. ALERT BOX "BUTUH VERIFIKASI"
  // ==========================================================================

  Widget _buildVerificationAlert() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _alertBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _alertBorder,
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Sisi Kiri: Ikon tanda seru dalam lingkaran
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _alertOrange.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.error_outline_rounded,
              color: _alertOrange,
              size: 26,
            ),
          ),

          const SizedBox(width: 12),

          // Tengah: Teks info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Butuh Verifikasi',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _textPrimary,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Ada 18 pembayaran warga\nyang belum dicek',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w400,
                    color: _textSecondary.withOpacity(0.85),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Sisi Kanan: Tombol navigasi
          SizedBox(
            height: 40,
            child: ElevatedButton(
              onPressed: () {
                // Navigasi ke halaman Kelola Tagihan baru
                Get.to(() => const BillManagementPage());
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryBlue,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Kelola Tagihan\nSekarang',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // 4. STATISTIK GRAFIK BATANG (BAR CHART)
  // ==========================================================================

  Widget _buildChartSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _cardWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: _primaryBlue.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Judul + Badge satuan
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Judul seksi
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Statistik Penggunaan Air Bulanan',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: _textPrimary,
                        letterSpacing: -0.1,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Februari 2026',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: _textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Badge satuan "dalam ribuan m³"
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _scaffoldBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFFE0E7EF),
                    width: 1,
                  ),
                ),
                child: const Text(
                  'dalam ribuan m³',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: _textSecondary,
                    letterSpacing: 0.1,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Grafik batang kustom
          SizedBox(
            height: 240,
            child: _buildBarChart(),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SUB-WIDGET: Custom Bar Chart (Pure Flutter)
  // ---------------------------------------------------------------------------

  Widget _buildBarChart() {
    // Cari nilai tertinggi untuk normalisasi
    final double maxVal = _chartData
        .map((d) => d['value'] as double)
        .reduce((a, b) => a > b ? a : b);

    // Tentukan skala Y-axis (dalam ribuan)
    const double yMax = 30000.0;
    const List<double> yTicks = [0, 5000, 10000, 15000, 20000, 25000, 30000];
    const double chartHeight = 180.0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Y-Axis Labels
        SizedBox(
          width: 34,
          height: chartHeight + 30, // +30 untuk ruang label X
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              ...yTicks.reversed.map((tick) {
                return Expanded(
                  child: Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Text(
                        tick == 0 ? '0' : '${(tick / 1000).toStringAsFixed(0)}K',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w500,
                          color: _textSecondary.withOpacity(0.7),
                        ),
                      ),
                    ),
                  ),
                );
              }),
              // Placeholder untuk ruang label X bawah
              const SizedBox(height: 30),
            ],
          ),
        ),

        // Bar Chart Area
        Expanded(
          child: Column(
            children: [
              // Area batang
              SizedBox(
                height: chartHeight,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: _chartData.map((d) {
                    final double val = d['value'] as double;
                    final double ratio = val / yMax;
                    final double barHeight = chartHeight * ratio;

                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            // Label angka di atas batang
                            Text(
                              _formatChartValue(val),
                              style: const TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: _primaryBlue,
                                height: 1.2,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 4),

                            // Batang
                            Container(
                              height: barHeight,
                              decoration: BoxDecoration(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(6),
                                ),
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    _primaryBlue,
                                    _primaryBlue.withOpacity(0.7),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              // Garis batas bawah sumbu X
              Container(
                height: 1,
                color: const Color(0xFFE0E7EF),
              ),

              const SizedBox(height: 8),

              // Label X-Axis (Tanggal)
              Row(
                children: _chartData.map((d) {
                  final String label = d['label'] as String;
                  return Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w500,
                        color: _textSecondary.withOpacity(0.8),
                        height: 1.3,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================================================
  // UTILITAS HELPER
  // ==========================================================================

  /// Format angka grafik: 18250 → "18.250"
  String _formatChartValue(double v) {
    final int intVal = v.toInt();
    // Format dengan pemisah titik ribuan
    final String str = intVal.toString();
    final StringBuffer buf = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buf.write('.');
      }
      buf.write(str[i]);
    }
    return buf.toString();
  }
}