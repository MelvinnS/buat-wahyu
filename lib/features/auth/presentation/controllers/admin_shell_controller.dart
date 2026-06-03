// =============================================================================
// FILE : lib/controllers/admin_shell_controller.dart
//
// TANGGUNG JAWAB:
//   Menyimpan dan mengelola satu state: index tab BottomNav yang sedang aktif.
//   Dipisah ke file sendiri agar AdminShell tetap bersih sebagai pure UI file.
//
// CARA PAKAI:
//   Sudah di-register otomatis oleh AdminShell menggunakan Get.put().
//   Di halaman lain yang ingin pindah tab secara programatik:
//     Get.find<AdminShellController>().jumpToTab(2); // loncat ke Laporan
// =============================================================================

import 'package:get/get.dart';

class AdminShellController extends GetxController {

  // Index tab yang aktif — 0=Beranda, 1=Pelanggan, 2=Laporan, 3=Profil
  final RxInt currentIndex = 0.obs;

  // Daftar label tab — urutan wajib sesuai BottomNavBar
  static const List<String> tabLabels = [
    'Beranda',
    'Pelanggan',
    'Laporan',
    'Profil',
  ];

  /// Pindah ke tab tertentu.
  /// Dipanggil oleh BottomNavigationBar dan tombol shortcut di dalam halaman.
  /// Contoh: tombol "Kelola Tagihan" di AdminDashboard memanggil jumpToTab(2).
  void jumpToTab(int index) {
    assert(index >= 0 && index < tabLabels.length,
        'Index tab $index tidak valid. Harus 0–${tabLabels.length - 1}');
    currentIndex.value = index;
  }

  /// Kembali ke tab Beranda (Home).
  void goHome() => jumpToTab(0);
}