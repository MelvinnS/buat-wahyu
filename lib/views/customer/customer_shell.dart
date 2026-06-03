// =============================================================================
// FILE : lib/views/customer/customer_shell.dart
//
// FUNGSI:
//   Wrapper utama untuk seluruh area Customer (Warga/Pelanggan).
//   Menyediakan navigasi bawah (BottomNavigationBar) dengan tema terang
//   sesuai desain UI aplikasi utility PDAM.
//
// ARSITEKTUR IndexedStack:
//   IndexedStack mempertahankan state semua tab di memori sekaligus.
//   Hanya satu tab yang TERLIHAT pada satu waktu.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ukl_pdam/views/shared/profile_page.dart'; // ← TAMBAHKAN INI DI ATAS
import 'package:ukl_pdam/features/auth/presentation/controllers/customer_shell_controller.dart';
import 'package:ukl_pdam/views/customer/dashboard/customer_dashboard_page.dart';
import 'package:ukl_pdam/views/customer/billing/customer_bill_page.dart';

// =============================================================================
// CUSTOMER SHELL — root widget untuk seluruh area Customer
// =============================================================================
class CustomerShell extends StatelessWidget {
  const CustomerShell({super.key});

  @override
  Widget build(BuildContext context) {

    // Get.put → daftarkan controller. Hanya satu instance yang dibuat.
    final CustomerShellController shell = Get.put(CustomerShellController());

    // Daftar halaman per-tab.
    final List<Widget> tabPages = [
      const CustomerDashboardPage(), // Index 0 — Beranda
      const CustomerBillPage(), // Index 1 — Tagihan (GET /bills/me)
      const ProfilePage(role: 'customer'), // Index 2 — Profil
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FA),
      body: Obx(
        () => IndexedStack(
          index: shell.currentIndex.value,
          children: tabPages,
        ),
      ),

      // ── Bottom Navigation Bar ───────────────────────────────────────
      bottomNavigationBar: Obx(
        () => _CustomerBottomNav(
          currentIndex: shell.currentIndex.value,
          onTap: shell.jumpToTab,
        ),
      ),
    );
  }
}

// =============================================================================
// CUSTOMER BOTTOM NAVIGATION BAR
// =============================================================================
class _CustomerBottomNav extends StatelessWidget {
  const _CustomerBottomNav({
    required this.currentIndex,
    required this.onTap,
  });

  final int               currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 4),
          child: BottomNavigationBar(
            currentIndex: currentIndex,
            onTap: onTap,
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.transparent,
            elevation: 0,

            selectedItemColor: const Color(0xFF0D47A1),
            unselectedItemColor: Colors.grey.shade400,

            selectedFontSize: 11,
            unselectedFontSize: 11,
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
            unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),

            items: const [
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
              BottomNavigationBarItem(
                icon: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.receipt_long_outlined, size: 24),
                ),
                activeIcon: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.receipt_rounded, size: 24),
                ),
                label: 'Tagihan',
              ),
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
