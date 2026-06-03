// =============================================================================
// FILE : lib/views/customer/complaint/complaint_page.dart
//
// DESKRIPSI:
//   Halaman "Pengaduan Saya" untuk role Customer.
//   Two-state design: Daftar Riwayat ↔ Form Input Baru.
//   Logika `isAddingComplaint` dipertahankan persis seperti semula.
//
// PERUBAHAN: Seluruh visual dirombak mengikuti referensi desain terbaru
//   – Gradient biru premium pada header
//   – Ornamen lingkaran transparan + percikan air
//   – Card modern dengan ikon kategori berwarna
//   – Search bar putih rounded dengan shadow
//   – Form clean dengan dashed border upload
// =============================================================================

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ComplaintPage extends StatefulWidget {
  const ComplaintPage({super.key});

  @override
  State<ComplaintPage> createState() => _ComplaintPageState();
}

class _ComplaintPageState extends State<ComplaintPage> {
  // ---------------------------------------------------------------------------
  // STATE CONTROL
  // ---------------------------------------------------------------------------

  /// Kontrol tampilan: false = Daftar Riwayat, true = Form Input Baru
  bool isAddingComplaint = false;

  /// Filter status aktif: null = semua, atau salah satu nilai status
  String? activeFilter;

  // ---------------------------------------------------------------------------
  // PALET WARNA
  // ---------------------------------------------------------------------------

  /// Biru gelap – warna dominan gradient header
  static const Color _navyDark   = Color(0xFF0D2137);

  /// Biru medium – warna atas gradient
  static const Color _navyMid    = Color(0xFF0E3A6E);

  /// Biru cerah – aksen, FAB, tombol kirim
  static const Color _accentBlue = Color(0xFF1565C0);

  /// Biru terang – highlight ikon aktif
  static const Color _brightBlue = Color(0xFF1976D2);

  /// Background scaffold putih keabuan
  static const Color _bgScaffold = Color(0xFFF0F4FA);

  /// Teks utama gelap
  static const Color _textDark   = Color(0xFF1A2332);

  /// Teks sekunder abu
  static const Color _textGrey   = Color(0xFF8A97A8);

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _bgScaffold,
      child: Stack(
        children: [
          isAddingComplaint ? _buildFormView() : _buildListView(),
          if (!isAddingComplaint)
            Positioned(
              right: 20,
              bottom: 16 + MediaQuery.paddingOf(context).bottom,
              child: _buildFAB(),
            ),
        ],
      ),
    );
  }

  // ==========================================================================
  // FAB
  // ==========================================================================

  Widget _buildFAB() {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E88E5), Color(0xFF1565C0)],
        ),
        boxShadow: [
          BoxShadow(
            color: _accentBlue.withOpacity(0.45),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => setState(() => isAddingComplaint = true),
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 30),
        ),
      ),
    );
  }

  // ==========================================================================
  // STATE 1 — DAFTAR RIWAYAT PENGADUAN
  // ==========================================================================

  Widget _buildListView() {
    return Column(
      children: [
        _buildListHeader(),
        // Search bar + filter — menggantung di luar header (overlap effect)
        _buildSearchAndFilter(),
        // Daftar kartu
        Expanded(child: _buildComplaintList()),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Header – State 1
  // ---------------------------------------------------------------------------

  Widget _buildListHeader() {
    final topInset = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomCenter,
            colors: [_navyMid, _navyDark],
          ),
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(28),
            bottomRight: Radius.circular(28),
          ),
          boxShadow: [
            BoxShadow(
              color: Color(0x590D2137),
              blurRadius: 18,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.only(
            top: topInset + 16,
            left: 22,
            right: 22,
            bottom: 72,
          ),
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
          // ── Ornamen lingkaran transparan ─────────────────────────────────
          Positioned(
            top: -30, right: -15,
            child: _glowCircle(110, 0.07),
          ),
          Positioned(
            top: 10, right: 50,
            child: _glowCircle(50, 0.05),
          ),
          Positioned(
            bottom: -10, left: -20,
            child: _glowCircle(80, 0.06),
          ),
          Positioned(
            top: 30, left: 140,
            child: _glowCircle(28, 0.08),
          ),

          // ── Konten header ─────────────────────────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Judul & subjudul
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pengaduan Saya',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Laporkan gangguan atau masalah air Anda',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.75),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w400,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              // Ikon notifikasi + badge
              _buildNotifBell(),
            ],
          ),
        ],
          ),
        ),
      ),
    );
  }

  /// Lingkaran ornamen transparan (efek glowing bubble)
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

  /// Icon lonceng notifikasi dengan badge merah
  Widget _buildNotifBell() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(0.12),
          ),
          child: const Icon(
            Icons.notifications_none_rounded,
            color: Colors.white,
            size: 24,
          ),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: Container(
            width: 17,
            height: 17,
            decoration: const BoxDecoration(
              color: Color(0xFFFF1744),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text(
                '2',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Search bar + Filter chip — overlap ke bawah header
  // ---------------------------------------------------------------------------

  Widget _buildSearchAndFilter() {
    return Transform.translate(
      // Naikkan ke atas untuk overlap dengan header
      offset: const Offset(0, -48),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            // Search bar
            Expanded(
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 14),
                    Icon(Icons.search_rounded,
                        color: Colors.grey.shade400, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        style: const TextStyle(
                          fontSize: 14,
                          color: _textDark,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Cari riwayat pengaduan...',
                          hintStyle: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: 13.5,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(width: 10),

            // Tombol filter
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: _brightBlue,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: _brightBlue.withOpacity(0.4),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.tune_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Daftar Kartu Pengaduan
  // ---------------------------------------------------------------------------

  Widget _buildComplaintList() {
    return ListView(
      // Kompensasi negative margin dari Transform.translate search bar
      padding: const EdgeInsets.only(
        left: 16, right: 16, top: 0, bottom: 100,
      ),
      physics: const BouncingScrollPhysics(),
      children: [
        // Label jumlah
        Padding(
          padding: const EdgeInsets.only(bottom: 12, left: 2),
          child: Text(
            '3 Pengaduan',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _textGrey,
              letterSpacing: 0.2,
            ),
          ),
        ),

        _buildComplaintCard(
          title: 'Air Keruh dan Berbau di Sektor C',
          date: '18 Feb 2026',
          status: 'Menunggu',
          statusColor: const Color(0xFF6B7B8D),
          statusBgColor: const Color(0xFFECEFF1),
          iconWidget: _categoryIcon(
            Icons.water_drop_outlined,
            const Color(0xFF1976D2),
            const Color(0xFFE3F2FD),
          ),
        ),
        const SizedBox(height: 12),

        _buildComplaintCard(
          title: 'Pipa Bocor di Depan Pagar Rumah',
          date: '12 Feb 2026',
          status: 'Diproses',
          statusColor: const Color(0xFFE65100),
          statusBgColor: const Color(0xFFFFF3E0),
          iconWidget: _categoryIcon(
            Icons.plumbing_outlined,
            const Color(0xFFE65100),
            const Color(0xFFFFF3E0),
          ),
        ),
        const SizedBox(height: 12),

        _buildComplaintCard(
          title: 'Meteran Air Berputar\nSangat Cepat',
          date: '05 Feb 2026',
          status: 'Selesai',
          statusColor: const Color(0xFF2E7D32),
          statusBgColor: const Color(0xFFE8F5E9),
          iconWidget: _categoryIcon(
            Icons.speed_rounded,
            const Color(0xFF2E7D32),
            const Color(0xFFE8F5E9),
          ),
        ),
      ],
    );
  }

  /// Lingkaran ikon kategori berwarna
  Widget _categoryIcon(IconData icon, Color iconColor, Color bgColor) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: bgColor,
      ),
      child: Icon(icon, color: iconColor, size: 24),
    );
  }

  /// Kartu satu pengaduan
  Widget _buildComplaintCard({
    required String title,
    required String date,
    required String status,
    required Color statusColor,
    required Color statusBgColor,
    required Widget iconWidget,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.055),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Ikon kategori
          iconWidget,
          const SizedBox(width: 14),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _textDark,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 13,
                      color: _textGrey,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      date,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: _textGrey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          // Badge status
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
            decoration: BoxDecoration(
              color: statusBgColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              status,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // STATE 2 — FORM INPUT PENGADUAN BARU
  // ==========================================================================

  Widget _buildFormView() {
    return Column(
      children: [
        _buildFormHeader(),
        Expanded(
          child: Container(
            // Container putih yang mengisi sisa layar
            decoration: const BoxDecoration(
              color: Colors.white,
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── 1. Dropdown Kategori ───────────────────────────────────
                  _formLabel('Pilih Kategori Gangguan'),
                  const SizedBox(height: 10),
                  _buildDropdown(),
                  const SizedBox(height: 22),

                  // ── 2. Judul Laporan ───────────────────────────────────────
                  _formLabel('Judul Laporan'),
                  const SizedBox(height: 10),
                  _buildTextField(
                    hint: 'Contoh: Pipa pecah di jalan utama',
                    maxLines: 1,
                  ),
                  const SizedBox(height: 22),

                  // ── 3. Deskripsi Keluhan ───────────────────────────────────
                  _formLabel('Deskripsi Keluhan'),
                  const SizedBox(height: 10),
                  _buildTextField(
                    hint: 'Ceritakan kronologi detail gangguan air Anda...',
                    maxLines: 5,
                  ),
                  const SizedBox(height: 22),

                  // ── 4. Upload Foto Bukti ───────────────────────────────────
                  _formLabel('Unggah Foto Bukti Kejadian (Opsional)'),
                  const SizedBox(height: 10),
                  _buildUploadBox(),
                  const SizedBox(height: 36),

                  // ── 5. Tombol Kirim ────────────────────────────────────────
                  _buildSubmitButton(),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Header – State 2
  // ---------------------------------------------------------------------------

  Widget _buildFormHeader() {
    final topInset = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomCenter,
            colors: [_navyMid, _navyDark],
          ),
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(28),
            bottomRight: Radius.circular(28),
          ),
          boxShadow: [
            BoxShadow(
              color: Color(0x4D0D2137),
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.only(
            top: topInset + 8,
            left: 8,
            right: 20,
            bottom: 22,
          ),
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
          // Ornamen lingkaran
          Positioned(top: -20, right: -10, child: _glowCircle(90, 0.07)),
          Positioned(top: 15, right: 55,   child: _glowCircle(40, 0.05)),
          Positioned(bottom: 0, left: 80,  child: _glowCircle(30, 0.06)),

          // Konten
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Tombol back
              IconButton(
                onPressed: () => setState(() => isAddingComplaint = false),
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: Colors.white,
                  size: 22,
                ),
                padding: const EdgeInsets.all(8),
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 10),
              const Text(
                'Buat Pengaduan Baru',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.1,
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

  // ---------------------------------------------------------------------------
  // Form Components
  // ---------------------------------------------------------------------------

  Widget _formLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: _textDark,
        letterSpacing: 0.1,
      ),
    );
  }

  Widget _buildDropdown() {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFFF8FAFE),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _brightBlue, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16, vertical: 14,
        ),
      ),
      hint: Text(
        'Pilih kategori...',
        style: TextStyle(
          color: Colors.grey.shade400,
          fontSize: 14,
        ),
      ),
      icon: Icon(
        Icons.keyboard_arrow_down_rounded,
        color: Colors.grey.shade500,
      ),
      dropdownColor: Colors.white,
      borderRadius: BorderRadius.circular(14),
      style: const TextStyle(fontSize: 14, color: _textDark),
      items: const [
        DropdownMenuItem(
          value: 'Air Mati Total',
          child: Text('Air Mati Total'),
        ),
        DropdownMenuItem(
          value: 'Air Keruh/Kotor',
          child: Text('Air Keruh/Kotor'),
        ),
        DropdownMenuItem(
          value: 'Pipa Bocor',
          child: Text('Pipa Bocor'),
        ),
        DropdownMenuItem(
          value: 'Masalah Meteran',
          child: Text('Masalah Meteran'),
        ),
        DropdownMenuItem(
          value: 'Keluhan Tarif',
          child: Text('Keluhan Tarif'),
        ),
      ],
      onChanged: (value) {},
    );
  }

  Widget _buildTextField({
    required String hint,
    required int maxLines,
  }) {
    return TextField(
      maxLines: maxLines,
      style: const TextStyle(fontSize: 14, color: _textDark),
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFFF8FAFE),
        hintText: hint,
        hintStyle: TextStyle(
          color: Colors.grey.shade400,
          fontSize: 13.5,
          height: 1.4,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _brightBlue, width: 1.5),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: maxLines > 1 ? 16 : 14,
        ),
      ),
    );
  }

  /// Box upload foto dengan dashed border biru
  Widget _buildUploadBox() {
    return GestureDetector(
      onTap: () {
        // TODO: Implementasi image picker
      },
      child: CustomPaint(
        painter: _DashedBorderPainter(
          color: _brightBlue.withOpacity(0.5),
          radius: 14,
        ),
        child: Container(
          height: 140,
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFFF0F6FF),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _brightBlue.withOpacity(0.1),
                ),
                child: const Icon(
                  Icons.camera_alt_outlined,
                  size: 26,
                  color: _brightBlue,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Unggah Foto Bukti Kejadian',
                style: TextStyle(
                  color: _brightBlue,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '(Opsional)',
                style: TextStyle(
                  color: _brightBlue.withOpacity(0.6),
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Tombol Kirim Laporan — biru penuh, rounded, lebar penuh
  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFF1E88E5), Color(0xFF1565C0)],
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: _accentBlue.withOpacity(0.4),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: () {
            FocusScope.of(context).unfocus();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Row(
                  children: [
                    Icon(Icons.check_circle_rounded,
                        color: Colors.white, size: 20),
                    SizedBox(width: 10),
                    Text(
                      'Laporan pengaduan berhasil dikirim!',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                backgroundColor: const Color(0xFF2E7D32),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                margin: const EdgeInsets.all(14),
              ),
            );
            setState(() => isAddingComplaint = false);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: const Text(
            'Kirim Laporan Pengaduan',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// CUSTOM PAINTER: Dashed Border
// Membuat border putus-putus berwarna biru di sekitar box upload foto.
// Mendukung rounded corner (radius) agar konsisten dengan desain modern.
// =============================================================================

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;
  final double dashWidth;
  final double dashSpace;
  final double strokeWidth;

  const _DashedBorderPainter({
    required this.color,
    this.radius      = 14,
    this.dashWidth   = 7,
    this.dashSpace   = 5,
    this.strokeWidth = 1.8,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color      = color
      ..strokeWidth= strokeWidth
      ..style      = PaintingStyle.stroke
      ..strokeCap  = StrokeCap.round;

    final RRect rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(radius),
    );

    // Ukur panjang path, lalu gambar dash secara manual
    final Path path = Path()..addRRect(rrect);
    final PathMetrics metrics = path.computeMetrics();

    for (final PathMetric metric in metrics) {
      double distance = 0;
      bool draw = true;

      while (distance < metric.length) {
        final double next = distance + (draw ? dashWidth : dashSpace);
        if (draw) {
          canvas.drawPath(
            metric.extractPath(distance, next.clamp(0, metric.length)),
            paint,
          );
        }
        distance = next;
        draw = !draw;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color       != color       ||
      oldDelegate.radius      != radius      ||
      oldDelegate.dashWidth   != dashWidth   ||
      oldDelegate.dashSpace   != dashSpace   ||
      oldDelegate.strokeWidth != strokeWidth;
}