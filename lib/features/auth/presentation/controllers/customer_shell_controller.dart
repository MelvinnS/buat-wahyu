// =============================================================================
// FILE : lib/features/auth/presentation/controllers/customer_shell_controller.dart
//
// FUNGSI:
//   Menyimpan state index tab aktif untuk CustomerShell.
//   Diletakkan di folder controllers/ yang sama dengan AdminShellController
//   agar struktur project tetap seragam dan mudah ditemukan.
//
// CARA PAKAI DI HALAMAN LAIN:
//   // Loncat ke tab Tagihan dari CustomerDashboardPage:
//   Get.find<CustomerShellController>().jumpToTab(1);
// =============================================================================

import 'package:get/get.dart';
import 'package:ukl_pdam/features/billing/presentation/controllers/customer_billing_controller.dart';

class CustomerShellController extends GetxController {

  // Index tab aktif — 0=Beranda, 1=Tagihan, 2=Profil
  final RxInt currentIndex = 0.obs;

  // Label tab — urutan harus identik dengan BottomNavBar items
  static const List<String> tabLabels = [
    'Beranda',
    'Tagihan',
    'Profil',
  ];

  /// Pindah ke tab berdasarkan index.
  /// Dipanggil oleh BottomNavBar dan shortcut button di dalam halaman.
  /// Contoh: tombol "Bayar Sekarang" di dashboard → jumpToTab(1)
  void jumpToTab(int index) {
    assert(
      index >= 0 && index < tabLabels.length,
      'Index $index tidak valid. Rentang yang diizinkan: 0–${tabLabels.length - 1}',
    );
    currentIndex.value = index;

    if (index == 1) {
      if (Get.isRegistered<CustomerBillingController>()) {
        Get.find<CustomerBillingController>().fetchMyBills(
          silent: true,
          force: true,
        );
      }
    }
  }

  /// Shortcut kembali ke Beranda
  void goHome() => jumpToTab(0);
}