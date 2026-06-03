// =============================================================================
// FILE : lib/views/admin/billing/bill_management_page.dart
//
// DESKRIPSI:
//   Halaman Kelola Tagihan (Bill Management) untuk Admin PDAM.
//   Menampilkan daftar tagihan pelanggan dengan filter status, search bar,
//   dan kartu data tagihan lengkap sesuai mockup soal Halaman 6.
//
// ARSITEKTUR:
//   - StatefulWidget untuk mengelola state filter tab & search lokal.
//   - MENYERTAKAN BottomNavigationBar sendiri karena halaman ini diakses
//     via Navigator.push (bukan bagian dari IndexedStack AdminShell).
//   - Navigasi kembali ke Dashboard via Navigator.pop(context).
//
// REFERENSI:
//   Dipanggil dari: lib/views/admin/dashboard/admin_dashboard_page.dart
//                   (tombol "Kelola Tagihan Sekarang" di Alert Box)
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:ukl_pdam/features/auth/presentation/controllers/admin_shell_controller.dart';
import 'package:ukl_pdam/features/billing/data/models/bill_model.dart';
import 'package:ukl_pdam/features/billing/presentation/controllers/admin_billing_controller.dart';

// =============================================================================
// HALAMAN UTAMA: BillManagementPage
// =============================================================================

class BillManagementPage extends StatefulWidget {
  const BillManagementPage({super.key});

  @override
  State<BillManagementPage> createState() => _BillManagementPageState();
}

class _BillManagementPageState extends State<BillManagementPage> {
  // ---------------------------------------------------------------------------
  // PALET WARNA (sesuai desain UI mockup PDAM)
  // ---------------------------------------------------------------------------

  /// Biru utama PDAM — AppBar, tombol, aksen
  static const Color _primaryBlue = Color(0xFF0D47A1);

  /// Biru lebih terang untuk gradasi atas AppBar
  static const Color _lightBlue = Color(0xFF1976D2);

  /// Background halaman abu muda premium
  static const Color _scaffoldBg = Color(0xFFF0F4F8);

  /// Warna kartu putih bersih
  static const Color _cardWhite = Color(0xFFFFFFFF);

  /// Teks utama gelap
  static const Color _textPrimary = Color(0xFF1A2332);

  /// Teks sekunder abu
  static const Color _textSecondary = Color(0xFF78909C);

  /// Teks hint abu terang
  static const Color _textHint = Color(0xFF9E9E9E);

  /// Biru aksen tombol
  static const Color _accentBlue = Color(0xFF1565C0);

  /// Merah badge notifikasi
  static const Color _badgeRed = Color(0xFFE53935);

  /// Oranye untuk status "Belum Bayar"
  static const Color _orangeText = Color(0xFFE65100);
  static const Color _orangeBg = Color(0xFFFFF3E0);

  /// Biru untuk status "Menunggu Verifikasi"
  static const Color _blueStatusText = Color(0xFF0D47A1);
  static const Color _blueStatusBg = Color(0xFFE3F2FD);

  /// Hijau untuk status "Lunas"
  static const Color _greenText = Color(0xFF2E7D32);
  static const Color _greenBg = Color(0xFFE8F5E9);

  // ---------------------------------------------------------------------------
  // STATE
  // ---------------------------------------------------------------------------

  /// Index filter tab aktif: 0=Belum Bayar, 1=Menunggu Verifikasi, 2=Lunas
  int _activeTabIndex = 0;

  /// Controller search bar
  final TextEditingController _searchController = TextEditingController();

  /// Teks pencarian saat ini
  String _searchQuery = '';

  late final AdminBillingController _billing;

  @override
  void initState() {
    super.initState();
    _billing = Get.isRegistered<AdminBillingController>()
        ? Get.find<AdminBillingController>()
        : Get.put(AdminBillingController());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: _scaffoldBg,
        appBar: _buildAppBar(),
        body: Column(
          children: [
            // ── Search Bar & Filter ──────────────────────────────────────
            _buildSearchSection(),

            // ── Tab Filter Status ────────────────────────────────────────
            _buildStatusTabs(),

            const SizedBox(height: 4),

            // ── Daftar Tagihan ───────────────────────────────────────────
            Expanded(
              child: Obx(() => _buildBillList()),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _billing.openAddBillSheet(context),
          backgroundColor: _primaryBlue,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add_rounded),
          label: const Text(
            'Tambah Tagihan',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        bottomNavigationBar: _buildBottomNav(),
      ),
    );
  }

  // ==========================================================================
  // 1. APP BAR (HEADER Navy Gelap)
  // ==========================================================================

  PreferredSizeWidget _buildAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(72),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_lightBlue, _primaryBlue],
          ),
          boxShadow: [
            BoxShadow(
              color: _primaryBlue.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // ── Dekorasi Lingkaran Transparan (Efek Air/PDAM) ──────────
              Positioned(
                right: -20,
                top: -30,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.06),
                  ),
                ),
              ),
              Positioned(
                right: 40,
                bottom: -15,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.05),
                  ),
                ),
              ),
              Positioned(
                left: 100,
                top: -10,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.04),
                  ),
                ),
              ),

              // ── Konten AppBar ─────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Tombol Back
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                      splashRadius: 22,
                      tooltip: 'Kembali',
                    ),

                    // Judul & Subjudul
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Kelola Tagihan',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.2,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            'Kelola data tagihan pelanggan',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.78),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),

                    TextButton.icon(
                      onPressed: () => _billing.openAddBillSheet(context),
                      icon: const Icon(
                        Icons.add_circle_outline_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      label: const Text(
                        'Tambah',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),

                    // Ikon Notifikasi dengan Badge
                    _buildNotificationBell(),

                    const SizedBox(width: 4),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SUB-WIDGET: Ikon Lonceng Notifikasi dengan Badge "2"
  // ---------------------------------------------------------------------------

  Widget _buildNotificationBell() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Fitur notifikasi segera hadir.'),
                behavior: SnackBarBehavior.floating,
                duration: Duration(seconds: 2),
              ),
            );
          },
          icon: const Icon(
            Icons.notifications_none_rounded,
            color: Colors.white,
            size: 24,
          ),
          splashRadius: 22,
          tooltip: 'Notifikasi',
        ),
        // Badge angka "2"
        Positioned(
          top: 6,
          right: 6,
          child: Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: _badgeRed,
              shape: BoxShape.circle,
              border: Border.all(
                color: _primaryBlue,
                width: 1.5,
              ),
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

  // ==========================================================================
  // 2. SEARCH BAR & FILTER
  // ==========================================================================

  Widget _buildSearchSection() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Row(
        children: [
          // Search TextField
          Expanded(
            child: SizedBox(
              height: 46,
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
                style: const TextStyle(
                  fontSize: 14,
                  color: _textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'Cari pelanggan / nomor pelanggan...',
                  hintStyle: const TextStyle(
                    color: _textHint,
                    fontSize: 13,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: _textHint,
                    size: 20,
                  ),
                  filled: true,
                  fillColor: _scaffoldBg,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 0,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Color(0xFFDDE3EA),
                      width: 1,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: _accentBlue,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(width: 10),

          // Tombol Filter
          GestureDetector(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Fitur filter lanjutan segera hadir.'),
                  behavior: SnackBarBehavior.floating,
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: _scaffoldBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFFDDE3EA),
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.tune_rounded,
                color: _textSecondary,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // 3. TAB FILTER STATUS (Horizontal Card)
  // ==========================================================================

  Widget _buildStatusTabs() {
    return Obx(
      () => Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        child: Row(
          children: [
            Expanded(
              child: _buildStatusTab(
                index: 0,
                label: 'Belum Bayar',
                count: _billing.countByStatus(AdminBillUiStatus.belumBayar),
                activeColor: _primaryBlue,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildStatusTab(
                index: 1,
                label: 'Menunggu Verifikasi',
                count:
                    _billing.countByStatus(AdminBillUiStatus.menungguVerifikasi),
                activeColor: _primaryBlue,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildStatusTab(
                index: 2,
                label: 'Lunas',
                count: _billing.countByStatus(AdminBillUiStatus.lunas),
                activeColor: _primaryBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusTab({
    required int index,
    required String label,
    required int count,
    required Color activeColor,
  }) {
    final bool isActive = _activeTabIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _activeTabIndex = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? activeColor : _scaffoldBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isActive ? activeColor : const Color(0xFFDDE3EA),
            width: 1,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: activeColor.withOpacity(0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : [],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Label status
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isActive ? Colors.white : _textSecondary,
                height: 1.2,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 4),

            // Badge angka
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              decoration: BoxDecoration(
                color: isActive
                    ? Colors.white.withOpacity(0.25)
                    : activeColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: isActive ? Colors.white : activeColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // 4. LIST CARD DATA TAGIHAN
  // ==========================================================================

  Widget _buildBillList() {
    if (_billing.isLoading.value && _billing.bills.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: _primaryBlue));
    }

    if (_billing.errorMessage.value.isNotEmpty && _billing.bills.isEmpty) {
      return _buildErrorState(_billing.errorMessage.value);
    }

    final bills = _billing.filteredBills(
      activeTabIndex: _activeTabIndex,
      searchQuery: _searchQuery,
    );

    if (bills.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      color: _primaryBlue,
      onRefresh: _billing.loadData,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 88),
        itemCount: bills.length,
        itemBuilder: (context, index) => _buildBillCard(bills[index]),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off_rounded, size: 48, color: _textSecondary.withOpacity(0.5)),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: _textSecondary),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _billing.loadData,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryBlue,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SUB-WIDGET: Kartu Tagihan Pelanggan
  // ---------------------------------------------------------------------------

  Widget _buildBillCard(BillModel bill) {
    final customerName = _billing.displayCustomerName(bill);
    final customerNumber = _billing.displayCustomerNumber(bill);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: _cardWhite,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.055),
            blurRadius: 10,
            offset: const Offset(0, 3),
            spreadRadius: 0,
          ),
          BoxShadow(
            color: _primaryBlue.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Baris Header: Avatar + Nama + Status Badge ──────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar inisial
                _buildInitialAvatar(customerName),

                const SizedBox(width: 12),

                // Info Nama & No. Pelanggan
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customerName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: _textPrimary,
                          letterSpacing: 0.1,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Text(
                            'No. Pelanggan',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w400,
                              color: _textSecondary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            customerNumber,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _textPrimary,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Status Badge
                _buildBillStatusBadge(bill.status),
              ],
            ),

            const SizedBox(height: 12),

            // ── Divider ─────────────────────────────────────────────────
            Container(
              height: 1,
              color: const Color(0xFFF0F3F6),
            ),

            const SizedBox(height: 12),

            // ── Grid Info Detail Tagihan ─────────────────────────────────
            Row(
              children: [
                // Kolom Kiri
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoRow('Periode', bill.periodLabel),
                      const SizedBox(height: 8),
                      _buildInfoRow('Pemakaian', _billing.displayUsage(bill)),
                    ],
                  ),
                ),

                // Kolom Kanan
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoRow(
                        'Total Tagihan',
                        _billing.displayTotal(bill),
                        valueColor: _primaryBlue,
                        isBold: true,
                      ),
                      const SizedBox(height: 8),
                      _buildInfoRow(
                        _billing.displayDueDateLabel(bill),
                        bill.dueDateValue ?? '-',
                      ),
                    ],
                  ),
                ),
              ],
            ),

            if (_billing.canReviewPayment(bill)) ...[
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerRight,
                child: SizedBox(
                  height: 36,
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        _billing.openReviewPaymentSheet(context, bill),
                    icon: const Icon(
                      Icons.visibility_outlined,
                      size: 16,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'Tinjau Pembayaran',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.2,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryBlue,
                      elevation: 2,
                      shadowColor: _primaryBlue.withOpacity(0.4),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SUB-WIDGET: Baris Info Label + Value
  // ---------------------------------------------------------------------------

  Widget _buildInfoRow(
    String label,
    String value, {
    Color? valueColor,
    bool isBold = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w400,
            color: _textSecondary,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
            color: valueColor ?? _textPrimary,
            height: 1.3,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // SUB-WIDGET: Avatar Inisial
  // ---------------------------------------------------------------------------

  Widget _buildInitialAvatar(String name) {
    final initials = _getInitials(name);
    final avatarColor = _getAvatarColor(name);

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: avatarColor.withOpacity(0.15),
        border: Border.all(
          color: avatarColor.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Center(
        child: Text(
          initials,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: avatarColor,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SUB-WIDGET: Badge Status Tagihan
  // ---------------------------------------------------------------------------

  Widget _buildBillStatusBadge(CustomerBillStatus status) {
    Color bgColor;
    Color textColor;
    String text;
    IconData icon;

    switch (AdminBillingController.mapBillStatus(status)) {
      case AdminBillUiStatus.belumBayar:
        bgColor = _orangeBg;
        textColor = _orangeText;
        text = 'Belum Bayar';
        icon = Icons.schedule_rounded;
        break;
      case AdminBillUiStatus.menungguVerifikasi:
        bgColor = _blueStatusBg;
        textColor = _blueStatusText;
        text = 'Menunggu Verifikasi';
        icon = Icons.hourglass_top_rounded;
        break;
      case AdminBillUiStatus.lunas:
        bgColor = _greenBg;
        textColor = _greenText;
        text = 'Lunas';
        icon = Icons.check_circle_outline_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: textColor),
          const SizedBox(width: 3),
          Text(
            text,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SUB-WIDGET: Empty State
  // ---------------------------------------------------------------------------

  Widget _buildEmptyState() {
    final String statusLabel;
    switch (_activeTabIndex) {
      case 0:
        statusLabel = 'Belum Bayar';
        break;
      case 1:
        statusLabel = 'Menunggu Verifikasi';
        break;
      case 2:
        statusLabel = 'Lunas';
        break;
      default:
        statusLabel = '';
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: _primaryBlue.withOpacity(0.06),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.receipt_long_outlined,
                size: 36,
                color: _primaryBlue.withOpacity(0.4),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Tidak ada tagihan "$statusLabel"',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              _searchQuery.isNotEmpty
                  ? 'Coba ubah kata kunci pencarian'
                  : 'Semua tagihan telah diproses',
              style: TextStyle(
                fontSize: 12,
                color: _textSecondary.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // 5. BOTTOM NAVIGATION BAR
  // ==========================================================================

  void _onAdminBottomNavTap(int index) {
    if (Get.isRegistered<AdminShellController>()) {
      Get.find<AdminShellController>().jumpToTab(index);
    }
    Navigator.pop(context);
  }

  Widget _buildBottomNav() {
    final int currentIndex = Get.isRegistered<AdminShellController>()
        ? Get.find<AdminShellController>().currentIndex.value
        : 0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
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
        border: const Border(
          top: BorderSide(
            color: Color(0xFFEDF2F7),
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 4),
          child: BottomNavigationBar(
            currentIndex: currentIndex,
            onTap: _onAdminBottomNavTap,
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.transparent,
            elevation: 0,
            selectedItemColor: const Color(0xFF0D47A1),
            unselectedItemColor: const Color(0xFF8A99AD),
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
              // Tab 0: Beranda (Aktif)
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
              // Tab 1: Pelanggan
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
              // Tab 2: Laporan
              BottomNavigationBarItem(
                icon: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.description_outlined, size: 24),
                ),
                activeIcon: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.description_rounded, size: 24),
                ),
                label: 'Laporan',
              ),
              // Tab 3: Profil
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

  // ==========================================================================
  // UTILITAS HELPER
  // ==========================================================================

  /// Menghasilkan inisial 1–2 huruf dari nama
  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
  }

  /// Menghasilkan warna unik berdasarkan hash nama
  Color _getAvatarColor(String name) {
    final List<Color> palette = [
      const Color(0xFF1976D2), // Biru
      const Color(0xFF388E3C), // Hijau
      const Color(0xFFD32F2F), // Merah
      const Color(0xFF7B1FA2), // Ungu
      const Color(0xFFF57C00), // Oranye
      const Color(0xFF00796B), // Teal
      const Color(0xFF5D4037), // Coklat
      const Color(0xFFC2185B), // Pink
    ];
    final index = name.codeUnits.fold<int>(0, (sum, c) => sum + c) %
        palette.length;
    return palette[index];
  }
}
