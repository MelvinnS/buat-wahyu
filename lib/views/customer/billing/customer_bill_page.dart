// =============================================================================
// FILE : lib/views/customer/billing/customer_bill_page.dart
//
// DESKRIPSI:
//   Halaman "Tagihan Saya" khusus role Customer.
//   Daftar tagihan (GET /bills/me) + bottom sheet bayar (POST /payments).
//
// STATE: activeBillTabIndex + upload bukti via GetX (bottom sheet pembayaran)
// Data tagihan dari CustomerBillingController (API).
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:ukl_pdam/features/billing/data/models/bill_model.dart';
import 'package:ukl_pdam/features/billing/presentation/controllers/customer_billing_controller.dart';

class CustomerBillPage extends StatefulWidget {
  const CustomerBillPage({super.key});

  @override
  State<CustomerBillPage> createState() => _CustomerBillPageState();
}

class _CustomerBillPageState extends State<CustomerBillPage> {
  // ---------------------------------------------------------------------------
  // STATE — tidak berubah dari versi sebelumnya
  // ---------------------------------------------------------------------------

  late final CustomerBillingController _billing;

  // ---------------------------------------------------------------------------
  // PALET WARNA — konsisten dengan complaint_page.dart
  // ---------------------------------------------------------------------------

  static const Color _navyDark    = Color(0xFF0D2137); // gradient bawah
  static const Color _navyMid     = Color(0xFF0E3A6E); // gradient atas
  static const Color _accentBlue  = Color(0xFF1565C0); // tombol utama
  static const Color _brightBlue  = Color(0xFF1976D2); // tab aktif & aksen
  static const Color _bgScaffold  = Color(0xFFF0F4FA);
  static const Color _textDark    = Color(0xFF1A2332);
  static const Color _textGrey    = Color(0xFF8A97A8);

  // Status colors
  static const Color _orangeText  = Color(0xFFE65100);
  static const Color _orangeBg    = Color(0xFFFFF3E0);
  static const Color _blueStatTxt = Color(0xFF1565C0);
  static const Color _blueStatBg  = Color(0xFFE3F2FD);
  static const Color _greenText   = Color(0xFF2E7D32);
  static const Color _greenBg     = Color(0xFFE8F5E9);

  @override
  void initState() {
    super.initState();
    _billing = Get.isRegistered<CustomerBillingController>()
        ? Get.find<CustomerBillingController>()
        : Get.put(CustomerBillingController());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _billing.fetchMyBills(force: true);
    });
  }

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _bgScaffold,
      child: _buildMainState(),
    );
  }

  // ==========================================================================
  // STATE 1 — HALAMAN UTAMA TAGIHAN
  // ==========================================================================

  Widget _buildMainState() {
    return Column(
      children: [
        _buildHeaderShell(
          showBackButton: false,
          title: 'Tagihan Saya',
          subtitle: 'Kelola dan bayar tagihan air Anda',
          bottom: _buildFilterTabs(),
        ),
        Expanded(
          child: Obx(() {
            if (_billing.isLoading.value && _billing.bills.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            return LayoutBuilder(
              builder: (context, constraints) {
                return RefreshIndicator(
                  onRefresh: () => _billing.fetchMyBills(force: true),
                  color: _accentBlue,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(0, 4, 0, 32),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: _billing.errorMessage.value.isNotEmpty &&
                              _billing.bills.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                _billing.errorMessage.value,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _textGrey,
                                  fontSize: 14,
                                ),
                              ),
                            )
                          : _buildActiveTabContent(constraints.maxHeight),
                    ),
                  ),
                );
              },
            );
          }),
        ),
      ],
    );
  }

  // ==========================================================================
  // HEADER
  // ==========================================================================

  BoxDecoration get _headerDecoration => BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomCenter,
          colors: [_navyMid, _navyDark],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: _navyDark.withOpacity(0.35),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      );

  /// Shell biru tua — judul di atas, TabBar di bawah dengan jarak aman.
  Widget _buildHeaderShell({
    required String title,
    required String subtitle,
    required bool showBackButton,
    Widget? bottom,
  }) {
    final topInset = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: DecoratedBox(
        decoration: _headerDecoration,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.only(
                top: topInset + (showBackButton ? 4 : 8),
                left: showBackButton ? 6 : 20,
                right: 20,
                bottom: bottom == null ? (showBackButton ? 22 : 20) : 0,
              ),
              child: _buildHeaderContent(
                title: title,
                subtitle: subtitle,
                showBackButton: showBackButton,
              ),
            ),
            if (bottom != null) ...[
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: bottom,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderContent({
    required String title,
    required String subtitle,
    required bool showBackButton,
  }) {
    return SizedBox(
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
        // ── Ornamen lingkaran transparan ─────────────────────────────────
        Positioned(
          right: -18,
          top: -24,
          child: _glowCircle(100, 0.07),
        ),
        Positioned(
          right: 48,
          top: 8,
          child: _glowCircle(44, 0.05),
        ),
        Positioned(
          bottom: -8,
          left: -18,
          child: _glowCircle(72, 0.06),
        ),
        Positioned(
          top: 28,
          left: 150,
          child: _glowCircle(26, 0.08),
        ),

        // ── Konten ───────────────────────────────────────────────────────
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.75),
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            if (!showBackButton) _buildNotifBell(),
          ],
        ),
      ],
      ),
    );
  }

  Widget _glowCircle(double size, double opacity) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(opacity),
        ),
      );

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
          top: 0, right: 0,
          child: Container(
            width: 17,
            height: 17,
            decoration: const BoxDecoration(
              color: Color(0xFFFF1744),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text(
                '1',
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
  // FILTER TABS — di dalam shell header biru, di bawah judul
  // ==========================================================================

  Widget _buildFilterTabs() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Obx(() {
        final int activeTab = _billing.activeBillTabIndex.value;
        return Row(
          children: [
            _tabItem(
              0,
              'Belum Bayar',
              _billing.unpaidBills.length,
              activeTab == 0,
            ),
            _tabItem(
              1,
              'Diproses',
              _billing.processingBills.length,
              activeTab == 1,
            ),
            _tabItem(
              2,
              'Lunas',
              _billing.paidBills.length,
              activeTab == 2,
            ),
          ],
        );
      }),
    );
  }

  Widget _buildActiveTabContent(double minHeight) {
    return Obx(() {
      final tab = _billing.activeBillTabIndex.value;
      if (tab == 0) {
        return _buildBillsListSection(
          _billing.unpaidBills,
          'Tidak ada tagihan yang belum dibayar.',
          minHeight: minHeight,
        );
      }
      if (tab == 1) {
        return _buildBillsListSection(
          _billing.processingBills,
          'Tidak ada tagihan yang sedang diproses.',
          minHeight: minHeight,
        );
      }
      return _buildBillsListSection(
        _billing.paidBills,
        'Belum ada riwayat tagihan lunas.',
        minHeight: minHeight,
      );
    });
  }

  Widget _buildBillsListSection(
    List<BillModel> items,
    String emptyMessage, {
    required double minHeight,
  }) {
    if (items.isEmpty) {
      return _buildEmptyState(emptyMessage, minHeight: minHeight);
    }
    return Column(
      children: [
        for (int i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          _buildMainBillCard(items[i]),
        ],
      ],
    );
  }

  Widget _tabItem(int index, String label, int count, bool active) {
    return Expanded(
      child: GestureDetector(
        onTap: () => _billing.setActiveBillTab(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            color: active ? _brightBlue : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: active ? Colors.white : _textGrey,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                decoration: BoxDecoration(
                  color: active
                      ? Colors.white.withOpacity(0.22)
                      : const Color(0xFFECEFF1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: active ? Colors.white : _textGrey,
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
  // CARD UTAMA TAGIHAN
  // ==========================================================================

  Widget _buildMainBillCard(BillModel bill) {
    final bool isProcessing = bill.status == CustomerBillStatus.processing;
    final bool isPaid = bill.status == CustomerBillStatus.paid;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.055),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header kartu: ikon + judul + badge status ─────────────────
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _accentBlue.withOpacity(0.1),
                  ),
                  child: const Icon(
                    Icons.person_outline_rounded,
                    color: _accentBlue,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tagihan Air',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: _textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Pelanggan Aktif',
                        style: TextStyle(
                          fontSize: 12,
                          color: _textGrey,
                        ),
                      ),
                    ],
                  ),
                ),
                // Badge status
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 11, vertical: 5),
                  decoration: BoxDecoration(
                    color: isPaid
                        ? _greenBg
                        : isProcessing
                            ? _blueStatBg
                            : _orangeBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    bill.statusLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isPaid
                          ? _greenText
                          : isProcessing
                              ? _blueStatTxt
                              : _orangeText,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),
            _divider(),
            const SizedBox(height: 16),

            // ── Grid info 3 kolom ─────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _infoCol('Bulan', bill.monthLabel),
                _infoCol('Tahun', bill.yearLabel),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _infoCol(
                  'Pemakaian',
                  CustomerBillingController.formatUsage(bill.usageM3),
                ),
                _infoCol(
                  'Total Harga',
                  CustomerBillingController.formatBillTotal(bill),
                  highlight: true,
                ),
              ],
            ),

            const SizedBox(height: 16),

            // ── Jatuh Tempo ───────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFE),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.calendar_today_outlined,
                      size: 15, color: _textGrey),
                  const SizedBox(width: 8),
                  Text(
                    'Jatuh Tempo: ',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: _textGrey,
                    ),
                  ),
                  Text(
                    bill.dueDateValue ?? '-',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: _textDark,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // ── Tombol aksi / info verifikasi ─────────────────────────────
            if (bill.isUnpaidForPayment)
              _buildBayarButton(bill)
            else if (bill.status == CustomerBillStatus.processing)
              _buildVerifikasiInfo()
            else
              const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }

  Widget _buildBayarButton(BillModel bill) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1E88E5), _accentBlue],
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: _accentBlue.withOpacity(0.38),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: () => _billing.openPaymentSheet(bill),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: const Text(
            'Bayar & Upload Bukti',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVerifikasiInfo() {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: _blueStatBg,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded,
              color: _blueStatTxt, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Dikirim Pada',
                  style: TextStyle(
                    fontSize: 11,
                    color: _blueStatTxt,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Text(
                  '18 Feb 2026 14:35',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: _blueStatTxt,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pembayaran Anda sedang diverifikasi oleh admin.',
                  style: TextStyle(
                    fontSize: 12,
                    color: _blueStatTxt.withOpacity(0.85),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // EMPTY STATE
  // ==========================================================================

  Widget _buildEmptyState(String message, {required double minHeight}) {
    final double contentHeight = (minHeight - 48).clamp(200.0, minHeight);

    return SizedBox(
      height: contentHeight,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _accentBlue.withOpacity(0.07),
                ),
                child: Icon(
                  Icons.receipt_long_outlined,
                  size: 36,
                  color: _accentBlue.withOpacity(0.4),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: _textGrey,
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // HELPER WIDGETS
  // ==========================================================================

  /// Info kolom vertikal (label + value) untuk kartu tagihan
  Widget _infoCol(String label, String value, {bool highlight = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11.5, color: _textGrey),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: highlight ? 15 : 13.5,
            fontWeight: FontWeight.w700,
            color: highlight ? _accentBlue : _textDark,
          ),
        ),
      ],
    );
  }

  Widget _divider() => const Divider(
        color: Color(0xFFF0F3F6),
        thickness: 1.5,
        height: 1,
      );

}
