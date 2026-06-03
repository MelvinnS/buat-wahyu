// =============================================================================
// FILE: lib/views/shared/profile_page.dart
//
// DESKRIPSI:
//   Halaman Profil yang dapat digunakan oleh dua role: Admin & Customer.
//   Mengikuti arsitektur GetX, tema terang premium (Clean & Professional),
//   dan mendukung aksi navigasi dinamis berbasis role.
//
// PENGGUNAAN:
//   ProfilePage(role: 'admin')
//   ProfilePage(role: 'customer')
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:ukl_pdam/features/auth/presentation/controllers/auth_controller.dart';
import 'package:ukl_pdam/utils/theme/app_theme.dart';
import 'package:ukl_pdam/views/shared/change_password_page.dart';
import 'package:ukl_pdam/views/shared/edit_profile_page.dart';

// =============================================================================
// WIDGET UTAMA: ProfilePage
// =============================================================================

/// Halaman profil yang dibagikan untuk role Admin maupun Customer.
/// Menerima parameter [role] bertipe String ('admin' atau 'customer')
/// untuk menampilkan konten dan badge role yang sesuai.
class ProfilePage extends StatelessWidget {
  /// Nilai role user. Bisa berupa 'admin' atau 'customer'.
  final String role;

  const ProfilePage({super.key, required this.role});

  // ---------------------------------------------------------------------------
  // KONSTANTA WARNA & TEMA
  // ---------------------------------------------------------------------------

  /// Warna aksen utama PDAM – Biru dalam
  static const Color _primaryBlue = Color(0xFF0D47A1);

  /// Biru lebih terang untuk aksen sekunder
  static const Color _accentBlue = Color(0xFF1565C0);

  /// Warna teks utama (abu tua profesional)
  static const Color _textPrimary = Color(0xFF1A2332);

  /// Warna teks sekunder (abu medium)
  static const Color _textSecondary = Color(0xFF6B7A8D);

  /// Warna background halaman
  static const Color _scaffoldBg = Color(0xFFF4F7FA);

  /// Warna container putih menu
  static const Color _cardWhite = Color(0xFFFFFFFF);

  /// Warna merah untuk aksi logout
  static const Color _dangerRed = Color(0xFFD32F2F);

  /// Warna badge untuk role Admin
  static const Color _adminBadgeBg = Color(0x33FF8F00); // Amber transparan
  static const Color _adminBadgeText = Color(0xFFE65100);

  /// Warna badge untuk role Customer
  static const Color _customerBadgeBg = Color(0x330D47A1); // Biru transparan
  static const Color _customerBadgeText = Color(0xFF0D47A1);

  // ---------------------------------------------------------------------------
  // HELPER: Badge role
  // ---------------------------------------------------------------------------

  /// Mengembalikan label teks badge role.
  String get _roleBadgeLabel => role == 'admin' ? 'ROLE: ADMIN' : 'ROLE: CUSTOMER';

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _scaffoldBg,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildProfileHeader(context),
            const SizedBox(height: 20),
            _buildSettingsCard(context),
            SizedBox(height: 32 + MediaQuery.paddingOf(context).bottom),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // WIDGET BUILDER: Header Profil
  // ==========================================================================

  /// Membangun bagian atas halaman dengan background gambar asset PDAM,
  /// icon notifikasi, avatar foto profil beserta kamera-badge, nama, ID,
  /// nomor telepon, dan badge role dinamis.
  Widget _buildProfileHeader(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    const contentHeight = 340.0;
    final headerHeight = contentHeight + topInset;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          SizedBox(
            width: double.infinity,
            height: headerHeight,
            child: Image.asset(
              'assets/images/background_air.jpg',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: double.infinity,
                height: headerHeight,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF0D47A1),
                      Color(0xFF1565C0),
                      Color(0xFF1976D2),
                    ],
                  ),
                ),
                child: const Center(
                  child: Text(
                    'Asset: assets/images/background_air.jpg\nnot found',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
            ),
          ),

          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Color(0x66000000),
                  ],
                  stops: [0.45, 1.0],
                ),
              ),
            ),
          ),

          Padding(
            padding: EdgeInsets.only(top: topInset),
            child: SizedBox(
              height: contentHeight,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(
                      top: 8,
                      right: 16,
                      left: 16,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        _buildNotificationButton(),
                      ],
                    ),
                  ),
                  const Spacer(),
                  _buildProfileAvatar(),
                  const SizedBox(height: 12),

                  // --------------------------------------------------------
                  // [BUG 1 FIX] Nama User – reaktif via Obx() ke AuthController.
                  // Ketika edit_profile_page berhasil update dan memanggil
                  // auth.updateUserData(), teks ini otomatis re-render karena
                  // Obx() mendengar perubahan Rx variable di controller.
                  // --------------------------------------------------------
                  Obx(() {
                    final auth = Get.find<AuthController>();
                    return Text(
                      auth.displayName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                        shadows: [
                          Shadow(
                            offset: Offset(0, 1),
                            blurRadius: 4,
                            color: Color(0x66000000),
                          ),
                        ],
                      ),
                    );
                  }),

                  const SizedBox(height: 4),

                  // --------------------------------------------------------
                  // [BUG 1 FIX] Nomor ID Pelanggan / Pegawai – reaktif via Obx().
                  // --------------------------------------------------------
                  Obx(() {
                    final auth = Get.find<AuthController>();
                    return Text(
                      auth.displayIdLabel(role),
                      style: const TextStyle(
                        color: Color(0xCCFFFFFF),
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 0.2,
                      ),
                    );
                  }),

                  const SizedBox(height: 2),

                  // --------------------------------------------------------
                  // [BUG 1 FIX] Nomor Telepon – reaktif via Obx().
                  // --------------------------------------------------------
                  Obx(() {
                    final auth = Get.find<AuthController>();
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.phone_outlined,
                          color: Color(0xB3FFFFFF),
                          size: 13,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          auth.displayPhone,
                          style: const TextStyle(
                            color: Color(0xB3FFFFFF),
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    );
                  }),

                  const SizedBox(height: 12),

                  // --------------------------------------------------------
                  // Badge Pill – ROLE Dinamis
                  // --------------------------------------------------------
                  _buildRoleBadge(),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // SUB-WIDGET: Tombol Notifikasi (Pojok Kanan Atas)
  // ==========================================================================

  /// Icon notifikasi berwarna putih dengan badge angka notif.
  Widget _buildNotificationButton() {
    return GestureDetector(
      onTap: () {
        // TODO: Navigasi ke halaman notifikasi
        Get.snackbar(
          'Notifikasi',
          'Fitur notifikasi akan segera hadir.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: _primaryBlue,
          colorText: Colors.white,
          borderRadius: 12,
          margin: const EdgeInsets.all(12),
        );
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Background frosted circle untuk kontras
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.18),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),

          // Badge angka notifikasi
          Positioned(
            top: -2,
            right: -2,
            child: Container(
              width: 16,
              height: 16,
              decoration: const BoxDecoration(
                color: Color(0xFFFF3D00), // merah notif
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text(
                  '3',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // SUB-WIDGET: Avatar Foto Profil
  // ==========================================================================

  /// Lingkaran avatar besar dengan border putih dan badge kamera
  /// di pojok kanan bawah.
  Widget _buildProfileAvatar() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // ----------------------------------------------------------------
        // Border putih luar – memberikan efek frame premium
        // ----------------------------------------------------------------
        Container(
          width: 110,
          height: 110,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.25),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(3.5), // Ketebalan border putih
            child: CircleAvatar(
              radius: 51,
              backgroundColor: const Color(0xFFE3EAF4),
              // Foto profil: ganti dengan NetworkImage/FileImage sesuai data user
              backgroundImage: const AssetImage(
                'assets/images/profile_placeholder.png',
              ),
              onBackgroundImageError: (_, __) {},
              child: const Icon(
                Icons.person_rounded,
                size: 48,
                color: Color(0xFF90A4AE),
              ),
            ),
          ),
        ),

        // ----------------------------------------------------------------
        // Badge Kamera – Pojok Kanan Bawah Avatar
        // ----------------------------------------------------------------
        Positioned(
          bottom: 0,
          right: 0,
          child: GestureDetector(
            onTap: () {
              // TODO: Implementasi pilih / ubah foto profil
              Get.snackbar(
                'Ubah Foto',
                'Pilih foto profil baru.',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: _primaryBlue,
                colorText: Colors.white,
                borderRadius: 12,
                margin: const EdgeInsets.all(12),
              );
            },
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _primaryBlue,
                border: Border.all(
                  color: Colors.white,
                  width: 2.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: _primaryBlue.withOpacity(0.4),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.camera_alt_rounded,
                color: Colors.white,
                size: 15,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================================================
  // SUB-WIDGET: Badge Role
  // ==========================================================================

  /// Pill/badge yang menampilkan role user ('ROLE: ADMIN' atau 'ROLE: CUSTOMER').
  Widget _buildRoleBadge() {
    // Tentukan warna badge berdasarkan role
    final bool isAdmin = role == 'admin';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      decoration: BoxDecoration(
        // Background semi-transparan sesuai role
        color: isAdmin
            ? Colors.white.withOpacity(0.20)
            : Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: Colors.white.withOpacity(0.55),
          width: 1.2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isAdmin ? Icons.admin_panel_settings_rounded : Icons.person_rounded,
            color: Colors.white,
            size: 14,
          ),
          const SizedBox(width: 6),
          Text(
            _roleBadgeLabel,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // WIDGET BUILDER: Card Menu Pengaturan
  // ==========================================================================

  /// Membangun container putih elegan berisi daftar menu pengaturan profil.
  Widget _buildSettingsCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: _cardWhite,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0D47A1).withOpacity(0.07),
              blurRadius: 20,
              offset: const Offset(0, 6),
              spreadRadius: 0,
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --------------------------------------------------------
              // Label seksi "Pengaturan Akun"
              // --------------------------------------------------------
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
                child: Text(
                  'Pengaturan Akun',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _textSecondary,
                    letterSpacing: 1.2,
                  ),
                ),
              ),

              // ========================================================
              // MENU 1: Ubah Profil
              // [BUG 1 FIX] Navigasi menggunakan Navigator.push biasa.
              // Karena EditProfilePage akan memanggil auth.updateUserData()
              // setelah sukses, Obx() di header akan otomatis re-render
              // tanpa perlu setState atau reload manual.
              // ========================================================
              _buildMenuItem(
                icon: Icons.person_outline_rounded,
                title: 'Ubah Profil',
                subtitle: 'Perbarui data diri Anda',
                iconColor: _primaryBlue,
                onTap: () {
                  final auth = Get.find<AuthController>();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditProfilePage(
                        initialName: auth.displayName,
                        initialPhone: auth.displayPhone,
                        initialAddress: auth.displayAddress,
                      ),
                    ),
                  );
                },
              ),

              _buildDivider(),

              // ========================================================
              // MENU 2: Ubah Password
              // ========================================================
              _buildMenuItem(
                icon: Icons.lock_outline_rounded,
                title: 'Ubah Password',
                subtitle: 'Ganti kata sandi akun Anda',
                iconColor: const Color(0xFF1565C0),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ChangePasswordPage(),
                    ),
                  );
                },
              ),

              // --------------------------------------------------------
              // Label seksi "Informasi & Lainnya"
              // --------------------------------------------------------
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
                child: Text(
                  'Informasi & Lainnya',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _textSecondary,
                    letterSpacing: 1.2,
                  ),
                ),
              ),

              // ========================================================
              // MENU 4: Tentang Aplikasi
              // ========================================================
              _buildMenuItem(
                icon: Icons.info_outline_rounded,
                title: 'Tentang Aplikasi',
                subtitle: 'Versi & informasi PDAM',
                iconColor: const Color(0xFF0288D1),
                onTap: () {
                  // Tampilkan dialog tentang aplikasi
                  _showAboutDialog(context);
                },
              ),

              _buildDivider(),

              // ========================================================
              // MENU 5: Keluar
              // Hapus session dan kembali ke halaman login.
              // ========================================================
              _buildMenuItem(
                icon: Icons.logout_rounded,
                title: 'Keluar',
                subtitle: 'Keluar dari akun Anda',
                iconColor: _dangerRed,
                titleColor: _dangerRed,
                isDestructive: true,
                onTap: () => _handleLogout(),
              ),

              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // SUB-WIDGET: Item Menu (ListTile)
  // ==========================================================================

  /// Membangun satu baris menu dengan ikon kiri, judul, subjudul,
  /// dan ikon chevron di kanan.
  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color iconColor,
    required VoidCallback onTap,
    Color? titleColor,
    bool isDestructive = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: iconColor.withOpacity(0.08),
        highlightColor: iconColor.withOpacity(0.04),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 4,
              vertical: 2,
            ),
            // ----------------------------------------------------------
            // Ikon Kiri: Kotak rounded berwarna sesuai menu
            // ----------------------------------------------------------
            leading: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(isDestructive ? 0.08 : 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: 22,
              ),
            ),

            // ----------------------------------------------------------
            // Teks Judul & Subjudul
            // ----------------------------------------------------------
            title: Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: titleColor ?? _textPrimary,
                letterSpacing: 0.1,
              ),
            ),
            subtitle: Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: isDestructive
                    ? _dangerRed.withOpacity(0.6)
                    : _textSecondary,
                fontWeight: FontWeight.w400,
              ),
            ),

            // ----------------------------------------------------------
            // Ikon Kanan: Chevron
            // ----------------------------------------------------------
            trailing: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isDestructive
                    ? _dangerRed.withOpacity(0.06)
                    : _scaffoldBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.chevron_right_rounded,
                color: isDestructive
                    ? _dangerRed.withOpacity(0.5)
                    : _textSecondary,
                size: 20,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // SUB-WIDGET: Divider antar menu
  // ==========================================================================

  /// Pembatas tipis antar item menu dengan indentasi.
  Widget _buildDivider() {
    return const Padding(
      padding: EdgeInsets.only(left: 72, right: 16),
      child: Divider(
        height: 1,
        thickness: 0.8,
        color: Color(0xFFECF0F4),
      ),
    );
  }

  // ==========================================================================
  // AKSI: Dialog Tentang Aplikasi
  // ==========================================================================

  /// Menampilkan dialog informasi versi aplikasi PDAM.
  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.4),
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: _cardWhite,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Logo / ikon aplikasi
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF1565C0),
                      Color(0xFF0D47A1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: _primaryBlue.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.water_drop_rounded,
                  color: Colors.white,
                  size: 34,
                ),
              ),

              const SizedBox(height: 16),

              const Text(
                'PDAM Digital',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A2332),
                  letterSpacing: 0.2,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                'Versi 1.0.0 (Build 2024.10)',
                style: TextStyle(
                  fontSize: 13,
                  color: _textSecondary,
                  fontWeight: FontWeight.w400,
                ),
              ),

              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: _scaffoldBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Aplikasi manajemen layanan air bersih berbasis digital untuk kemudahan pelanggan dan petugas PDAM.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF6B7A8D),
                    height: 1.5,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Tutup',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // AKSI: Logout
  // ==========================================================================

  /// Menampilkan dialog konfirmasi sebelum user keluar,
  /// lalu hapus session dan navigasi ke LoginPage.
  void _handleLogout() {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: _cardWhite,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Ikon peringatan logout
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: _dangerRed.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.logout_rounded,
                  color: _dangerRed,
                  size: 32,
                ),
              ),

              const SizedBox(height: 16),

              const Text(
                'Keluar dari Akun?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A2332),
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Anda akan keluar dari sesi ini.\nPastikan data Anda sudah tersimpan.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: _textSecondary,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 24),

              Row(
                children: [
                  // Tombol batal
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _textSecondary,
                        side: BorderSide(
                          color: _textSecondary.withOpacity(0.3),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Batal',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Tombol konfirmasi keluar
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // ------------------------------------------------
                        // AKSI LOGOUT:
                        // 1. Hapus semua data GetX controller jika ada
                        //    (contoh: Get.delete<AuthController>())
                        // 2. Bersihkan storage/SharedPreferences jika diperlukan
                        // 3. Arahkan ke LoginPage dan hapus semua route
                        // ------------------------------------------------
                        Get.back();
                        if (Get.isRegistered<AuthController>()) {
                          Get.find<AuthController>().logout();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _dangerRed,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Ya, Keluar',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}