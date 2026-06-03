// =============================================================================
// FILE : lib/views/admin/admin_shell.dart
//
// FUNGSI:
//   Wrapper/scaffold utama untuk seluruh area Admin. Setiap tab dirender
//   menggunakan IndexedStack sehingga state masing-masing halaman tetap
//   hidup meskipun user berpindah tab (form yang sudah diisi tidak hilang,
//   scroll position tidak reset, dsb).
//
// STRUKTUR TAB:
//   Index 0 → AdminDashboardPage  (Beranda)
//   Index 1 → _CustomerPlaceholder (Pelanggan)
//   Index 2 → ServiceManagementPage (Kelola Layanan / Tarif Air)
//   Index 3 → ProfilePage(role: 'admin') (Profil)
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:ukl_pdam/views/admin/customer/customer_management_page.dart';
import 'package:ukl_pdam/views/admin/services/service_management_page.dart';
import 'package:ukl_pdam/views/shared/profile_page.dart';
import '../../utils/theme/app_theme.dart';
import 'package:ukl_pdam/features/auth/presentation/controllers/admin_shell_controller.dart';
import 'dashboard/admin_dashboard_page.dart';

// =============================================================================
// ADMIN SHELL — root widget untuk area Admin
// =============================================================================
class AdminShell extends StatelessWidget {
  const AdminShell({super.key});

  @override
  Widget build(BuildContext context) {
    // Daftarkan controller — Get.put memastikan hanya ada satu instance.
    final AdminShellController shell = Get.put(AdminShellController());

    // Daftar halaman — urutan sesuai dengan urutan BottomNavBar items.
    final List<Widget> tabPages = [
      const AdminDashboardPage(),       // Index 0 — Beranda
      const CustomerManagementPage(),   // Index 1 — Pelanggan
      const ServiceManagementPage(),  // Index 2 — Kelola Layanan (Soal No. 4)
      const ProfilePage(role: 'admin'), // Index 3 — Profil
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Diubah menjadi tema terang agar ikon di status bar atas hp (baterai, jam, wifi) berwarna gelap profesional
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        // Diubah ke warna background terang bersih premium (Light Grayish Blue)
        backgroundColor: const Color(0xFFF4F7FA),

        // ── Konten utama: IndexedStack ──────────────────────────────────
        body: Obx(() => IndexedStack(
              index: shell.currentIndex.value,
              children: tabPages,
            )),

        // ── Bottom Navigation Bar Terang Premium ─────────────────────────
        bottomNavigationBar: Obx(() => _AdminBottomNav(
              currentIndex: shell.currentIndex.value,
              onTap: shell.jumpToTab,
            )),
      ),
    );
  }
}

// =============================================================================
// BOTTOM NAVIGATION BAR — Versi Premium Bright Theme (Putih Bersih)
// =============================================================================
class _AdminBottomNav extends StatelessWidget {
  const _AdminBottomNav({
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        // Warna dasar putih bersih menggantikan navy gelap cyberpunk kuno
        color: Colors.white,
        // Ditambahkan soft shadow elegan di bagian atas navbar agar terlihat mengambang premium
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0D47A1).withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
            spreadRadius: 0,
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, -1),
          ),
        ],
        // Garis batas tipis super lembut di bagian atas
        border: const Border(
          top: BorderSide(
            color: Color(0xFFEDF2F7),
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        top: false, // Menghindari safe area memotong bagian atas navbar
        child: Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 4),
          child: BottomNavigationBar(
            currentIndex: currentIndex,
            onTap: onTap,
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.transparent,
            elevation: 0,

            // Penyelarasan warna dengan Biru Utama PDAM Premium
            selectedItemColor: const Color(0xFF0D47A1),
            unselectedItemColor: const Color(0xFF8A99AD), // Abu-abu slate lembut

            // Desain teks label navbar
            selectedFontSize: 11,
            unselectedFontSize: 11,
            selectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w500,
              letterSpacing: 0.2,
            ),

            items: const [
              // ── Tab 0: Beranda ───────────────────────────────────────────
              BottomNavigationBarItem(
                icon: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.home_outlined, size: 24),
                ),
                activeIcon: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.home_rounded, size: 24),
                ),
                label: 'Beranda',
              ),
              // ── Tab 1: Pelanggan ─────────────────────────────────────────
              BottomNavigationBarItem(
                icon: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.people_outline, size: 24),
                ),
                activeIcon: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.people_rounded, size: 24),
                ),
                label: 'Pelanggan',
              ),
              // ── Tab 2: Layanan ───────────────────────────────────────────
              BottomNavigationBarItem(
                icon: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.water_drop_outlined, size: 24),
                ),
                activeIcon: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.water_drop_rounded, size: 24),
                ),
                label: 'Layanan',
              ),
              // ── Tab 3: Profil ────────────────────────────────────────────
              BottomNavigationBarItem(
                icon: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.person_outline_rounded, size: 24),
                ),
                activeIcon: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.person_rounded, size: 24),
                ),
                label: 'Profil',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// PLACEHOLDER WIDGETS (Disulap Juga ke Versi Bright Theme Premium)
// =============================================================================

class _CustomerPlaceholder extends StatelessWidget {
  const _CustomerPlaceholder();

  @override
  Widget build(BuildContext context) => const _PlaceholderPage(
        icon: Icons.people_rounded,
        title: 'Kelola Pelanggan',
        label: 'CustomerManagementPage',
        sprint: '⑤',
      );
}

class _LaporanPlaceholder extends StatelessWidget {
  const _LaporanPlaceholder();

  @override
  Widget build(BuildContext context) => const _PlaceholderPage(
        icon: Icons.description_rounded,
        title: 'Kelola Tagihan',
        label: 'BillingManagementPage',
        sprint: '⑥',
      );
}

/// Tampilan placeholder generik versi Clean & Bright Theme
class _PlaceholderPage extends StatelessWidget {
  const _PlaceholderPage({
    required this.icon,
    required this.title,
    required this.label,
    required this.sprint,
  });

  final IconData icon;
  final String title;
  final String label;
  final String sprint;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Ikon halaman dengan latar lingkaran putih bersih bermargin shadow
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0D47A1).withOpacity(0.08),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                    border: Border.all(
                      color: const Color(0xFFE2E8F0),
                      width: 1,
                    ),
                  ),
                  child: const Icon(
                    Icons.construction_rounded, // Berubah jadi ikon perkakas kerja profesional
                    size: 38, 
                    color: Color(0xFF0D47A1),
                  ),
                ),
                const SizedBox(height: 24),

                // Judul Halaman Terang (Abu Gelap)
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A2332),
                    letterSpacing: 0.1,
                  ),
                ),
                const SizedBox(height: 6),

                // Nama file tujuan
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF6B7A8D),
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 20),

                // Badge prioritas sprint bertema pastel cerah
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D47A1).withOpacity(0.06),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: const Color(0xFF0D47A1).withOpacity(0.12),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Color(0xFF0D47A1),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          sprint,
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Dikerjakan pada sprint berikutnya',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF0D47A1),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}