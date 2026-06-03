import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:ukl_pdam/features/auth/presentation/controllers/auth_controller.dart';
import 'package:ukl_pdam/features/auth/presentation/controllers/customer_shell_controller.dart';
import 'package:ukl_pdam/features/billing/data/models/bill_model.dart';
import 'package:ukl_pdam/features/billing/presentation/controllers/customer_billing_controller.dart';
import 'package:ukl_pdam/features/notification/data/repositories/notification_repository.dart';
import 'package:ukl_pdam/features/notification/presentation/controllers/customer_notification_controller.dart';
import 'package:ukl_pdam/features/notification/presentation/views/customer_notification_screen.dart';

class CustomerDashboardPage extends StatefulWidget {
  const CustomerDashboardPage({super.key});

  @override
  State<CustomerDashboardPage> createState() => _CustomerDashboardPageState();
}

class _CustomerDashboardPageState extends State<CustomerDashboardPage> {
  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<AuthController>()) {
      Get.find<AuthController>().refreshCurrentProfile();
    }
    if (Get.isRegistered<CustomerBillingController>()) {
      Get.find<CustomerBillingController>().fetchMyBills(force: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final shellController = Get.find<CustomerShellController>();
    final AuthController auth = Get.find<AuthController>();
    final CustomerBillingController billing = Get.find<CustomerBillingController>();
    final topInset = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: ColoredBox(
        color: const Color(0xFFF4F7FA),
        child: Stack(
          children: [
            // 1. Background Gradient Navy Premium di Bagian Atas (termasuk status bar)
            Container(
              height: 280 + topInset,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF001F54), Color(0xFF0D47A1)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0D47A1).withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
            ),

            // 2. Konten Utama yang Bisa Di-scroll
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                  // --- HEADER: Halo, User & Notifikasi ---
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(2), // border width
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const CircleAvatar(
                          radius: 24,
                          backgroundColor: Color(0xFFE3F2FD),
                          child: Icon(Icons.person_rounded, color: Color(0xFF0D47A1), size: 30),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Obx(() {
                          final user = auth.currentUser.value;
                          final String name = auth.displayName;
                          final String customerId = auth.displayCustomerNumber;
                          final String phone = auth.displayPhone;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Halo, $name!',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  customerId != '-'
                                      ? 'ID: $customerId'
                                      : 'ID: ${user?.id ?? '-'}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              if (phone != '-') ...[
                                const SizedBox(height: 4),
                                Text(
                                  phone,
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.85),
                                    fontSize: 11.5,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          );
                        }),
                      ),
                      // Ikon Lonceng dengan Badge Notifikasi
                      Obx(() {
  final controller = Get.put(
    CustomerNotificationController(Get.put(NotificationRepository())), //INI BOY ==========================================
  );
  final count = controller.unreadCount;
  return Stack(
    children: [
      Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          shape: BoxShape.circle,
        ),
        child: IconButton(
          icon: const Icon(Icons.notifications_none_rounded, color: Colors.white, size: 26),
          onPressed: () => Get.to(() => const CustomerNotificationScreen()),
        ),
      ),
      if (count > 0)
        Positioned(
          right: 8,
          top: 8,
          child: Container(
            padding: const EdgeInsets.all(5),
            decoration: const BoxDecoration(
              color: Colors.redAccent,
              shape: BoxShape.circle,
            ),
            child: Text(
              count > 99 ? '99+' : '$count',
              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ),
        ),
    ],
  );
}),
                    ],
                  ),
                  const SizedBox(height: 40),

                  // --- CARD TOP: Jumlah tagihan belum dibayar (UKL No. 9) ---
                  Obx(() {
                    final count = billing.unpaidBillsCount.value;
                    return Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 15,
                            spreadRadius: 2,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(24),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade50,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              count > 0 ? Icons.warning_amber_rounded : Icons.check_circle_rounded,
                              color: Colors.orange.shade800,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Tagihan Anda',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Kamu memiliki $count tagihan yang belum dibayar',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF0D47A1),
                                    height: 1.3,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  count > 0 ? 'Segera lakukan pembayaran untuk menghindari keterlambatan.' : 'Mantap! Semua tagihanmu sudah lunas.',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: Colors.grey.shade600,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 18),

                  // --- CARD 1: Tagihan Bulan Ini (data API) ---
                  Obx(() => _buildCurrentBillCard(billing, shellController)),
                  const SizedBox(height: 30),

                  // --- CARD 2: Grafik Pemakaian Air (Bar Chart custom) ---
                  Container(

                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 15,
                          spreadRadius: 2,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(Icons.water_drop_rounded, color: Colors.blue.shade700),
                            ),
                            const SizedBox(width: 16),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Tren Pemakaian',
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  '3 Bulan Terakhir',
                                  style: TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 30),
                        
                        Obx(() {
                          final values = billing.trendUsageValues;
                          final labels = billing.trendMonthLabels;

                          if (values.isEmpty) {
                            return const SizedBox(
                              height: 160,
                              child: Center(
                                child: Text(
                                  'Belum ada data pemakaian',
                                  style: TextStyle(color: Colors.grey, fontSize: 13),
                                ),
                              ),
                            );
                          }

                          return Column(
                            children: [
                              _BarUsageChart(
                                values: values,
                                labels: labels,
                              ),
                            ],
                          );
                        }),

                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  // --- SECTION: Informasi & Pengumuman ---
                  const Text(
                    'Informasi & Pengumuman',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(height: 16),
                  _buildAnnouncementCard(
                    title: 'Pemeliharaan Jaringan',
                    date: '10 Jan 2026',
                    description: 'Terdapat pemeliharaan pipa induk di area Sektor B. Aliran air mungkin mengalami gangguan.',
                    icon: Icons.build_circle_rounded,
                    color: Colors.orange,
                  ),
                  const SizedBox(height: 12),
                  _buildAnnouncementCard(
                    title: 'Promo Pembayaran Awal',
                    date: '05 Jan 2026',
                    description: 'Bayar tagihan sebelum tanggal 10 setiap bulannya dan dapatkan cashback hingga 5%.',
                    icon: Icons.discount_rounded,
                    color: Colors.green,
                  ),

                  const SizedBox(height: 40), // Ruang ekstra di bawah untuk safe area scroll
                ],
              ),
            ),
          ),
        ],
        ),
      ),
    );
  }

  Widget _buildCurrentBillCard(
    CustomerBillingController billing,
    CustomerShellController shellController,
  ) {
    if (billing.isLoading.value && billing.bills.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    final BillModel? bill = billing.dashboardBill;
    if (bill == null) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          billing.errorMessage.value.isNotEmpty
              ? billing.errorMessage.value
              : 'Belum ada data tagihan.',
          style: const TextStyle(color: Colors.grey, fontSize: 14),
        ),
      );
    }

    final Color statusBg;
    final Color statusFg;
    final Color statusBorder;
    switch (bill.status) {
      case CustomerBillStatus.paid:
        statusBg = Colors.green.shade50;
        statusFg = Colors.green.shade800;
        statusBorder = Colors.green.shade200;
        break;
      case CustomerBillStatus.processing:
        statusBg = Colors.blue.shade50;
        statusFg = Colors.blue.shade800;
        statusBorder = Colors.blue.shade200;
        break;
      default:
        statusBg = Colors.orange.shade50;
        statusFg = Colors.orange.shade800;
        statusBorder = Colors.orange.shade200;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            spreadRadius: 2,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.receipt_long_rounded, color: Colors.blue.shade700),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Text(
                  'Tagihan Bulan Ini',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: statusBorder),
                ),
                child: Text(
                  bill.statusLabel,
                  style: TextStyle(
                    color: statusFg,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoColumn('Periode', bill.periodLabel),
              _buildInfoColumn(
                'Pemakaian Air',
                CustomerBillingController.formatUsage(bill.usageM3),
                alignment: CrossAxisAlignment.end,
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          const SizedBox(height: 20),
          const Text(
            'Total Tagihan',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            CustomerBillingController.formatBillTotal(bill),
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0D47A1),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade600,
                foregroundColor: Colors.white,
                elevation: 2,
                shape: const StadiumBorder(),
              ),
              onPressed: () {
                billing.selectBill(bill);
                shellController.jumpToTab(1);
              },
              child: const Text(
                'Bayar Sekarang',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoColumn(String label, String value, {CrossAxisAlignment alignment = CrossAxisAlignment.start}) {
    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.black87)),
      ],
    );
  }

  Widget _buildAnnouncementCard({
    required String title,
    required String date,
    required String description,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      date,
                      style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// KELAS WIDGET CUSTOM BAR CHART (UKL No. 9)
// ==========================================
// =============================================================================
// POTONGAN PENGGANTI — Ganti SELURUH kelas _BarUsageChart dan komentar lama
// di bagian bawah file customer_dashboard_page.dart mulai dari:
//
//   // ==========================================
//   // KELAS WIDGET CUSTOM BAR CHART (UKL No. 9)
//   // ==========================================
//
// sampai akhir file, dengan kode di bawah ini.
//
// TIDAK ADA PERUBAHAN pada logika Obx, billing controller, atau fetch data.
// =============================================================================

// ==========================================
// KELAS WIDGET CUSTOM BAR CHART — VERSI BARU
// ==========================================

class _BarUsageChart extends StatelessWidget {
  const _BarUsageChart({
    required this.values,
    required this.labels,
  });

  final List<double> values;
  final List<String> labels;

  // ── Dimensi tetap grafik ──────────────────────────────────────────────────
  // Ubah nilai ini untuk memperbesar/perkecil grafik tanpa menyentuh widget lain.
  static const double _chartAreaH  = 150.0; // tinggi area batang murni
  static const double _valueLabelH =  26.0; // ruang label angka DI ATAS batang
  static const double _monthLabelH =  32.0; // ruang label bulan DI BAWAH batang
  static const double _totalH = _chartAreaH + _valueLabelH + _monthLabelH; // 208px

  // ── Warna ─────────────────────────────────────────────────────────────────
  static const Color _gradTop    = Color(0xFF3A86FF); // biru cerah atas
  static const Color _gradBot    = Color(0xFF00B4D8); // cyan bawah
  static const Color _gridLine   = Color(0xFFDDE8F7); // garis grid samar
  static const Color _labelMonth = Color(0xFF6B7A8D); // warna teks bulan

  @override
  Widget build(BuildContext context) {
    // ── State kosong ─────────────────────────────────────────────────────────
    if (values.isEmpty) {
      return Container(
        height: 180,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFF),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE3EAF5)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bar_chart_rounded, size: 44, color: Colors.grey.shade300),
            const SizedBox(height: 10),
            Text(
              'Belum ada data pemakaian',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
            ),
          ],
        ),
      );
    }

    // ── Kalkulasi nilai maksimum untuk normalisasi tinggi batang ─────────────
    final double maxRaw = values.reduce((a, b) => a > b ? a : b);
    // Beri ruang 25% di atas nilai tertinggi agar batang tidak mentok ke langit-langit
    final double maxValue = (maxRaw <= 0 ? 1.0 : maxRaw) * 1.25;

    return Container(
      width: double.infinity,
      // ── Wrapper card abu-abu lembut ────────────────────────────────────────
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE3EAF5), width: 1.2),
      ),
      child: Stack(
        children: [
          // ── Layer 1: Grid garis horizontal (hanya di area batang) ──────────
          // Positioned memastikan garis sejajar persis dengan area batang,
          // tidak menimpa label angka di atas maupun label bulan di bawah.
          Positioned(
            top  : _valueLabelH,
            left : 12,
            right: 12,
            height: _chartAreaH,
            child: CustomPaint(
              painter: _HorizontalGridPainter(
                lineCount: 4,
                lineColor: _gridLine,
              ),
            ),
          ),

          // ── Layer 2: Kolom batang + label ──────────────────────────────────
          SizedBox(
            height: _totalH,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: List.generate(values.length, (i) {
                final double v      = values[i];
                // Normalisasi: nilai 0 tetap dapat tinggi minimum 4% agar
                // batang tidak benar-benar hilang dari layar.
                final double norm   = ((v <= 0) ? 0.04 : (v / maxValue))
                    .clamp(0.04, 1.0);
                final double barH   = norm * _chartAreaH;
                final String month  = i < labels.length ? labels[i] : '-';

                return Expanded(
                  child: _SingleBarColumn(
                    value      : v,
                    barHeight  : barH,
                    monthLabel : month,
                    chartAreaH : _chartAreaH,
                    valueLabelH: _valueLabelH,
                    monthLabelH: _monthLabelH,
                    gradTop    : _gradTop,
                    gradBot    : _gradBot,
                    labelColor : _labelMonth,
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// WIDGET PEMBANTU: Satu kolom batang (label angka + batang + label bulan)
// =============================================================================
class _SingleBarColumn extends StatelessWidget {
  const _SingleBarColumn({
    required this.value,
    required this.barHeight,
    required this.monthLabel,
    required this.chartAreaH,
    required this.valueLabelH,
    required this.monthLabelH,
    required this.gradTop,
    required this.gradBot,
    required this.labelColor,
  });

  final double value;
  final double barHeight;
  final String monthLabel;
  final double chartAreaH;
  final double valueLabelH;
  final double monthLabelH;
  final Color  gradTop;
  final Color  gradBot;
  final Color  labelColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Jarak horizontal antar batang — perkecil untuk data lebih banyak
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Column(
        children: [

          // ── 1. Label angka pemakaian DI ATAS batang ───────────────────
          SizedBox(
            height: valueLabelH,
            child: Center(
              child: Text(
                // Tampilkan "0" jika value sangat kecil, bukan string kosong
                '${value.toInt()} m³',
                style: TextStyle(
                  fontSize  : 10.5,
                  fontWeight: FontWeight.w700,
                  color     : gradTop,
                  letterSpacing: 0.1,
                ),
                textAlign: TextAlign.center,
                maxLines : 1,
                overflow : TextOverflow.ellipsis,
              ),
            ),
          ),

          // ── 2. Area batang — batang TUMBUH DARI BAWAH ─────────────────
          // SizedBox memberikan area tetap; Align.bottomCenter
          // memastikan batang selalu menempel di garis dasar grafik.
          SizedBox(
            height: chartAreaH,
            child : Align(
              alignment: Alignment.bottomCenter,
              child    : AnimatedContainer(
                duration: const Duration(milliseconds: 700),
                curve   : Curves.easeOutCubic,
                height  : barHeight,
                // Lebar batang tetap 26px — cukup tebal untuk terbaca
                // di layar 360dp sekalipun
                width   : 26,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: LinearGradient(
                    // Gradien: cyan di bawah → biru cerah di atas
                    colors: [gradBot, gradTop],
                    begin : Alignment.bottomCenter,
                    end   : Alignment.topCenter,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color     : gradTop.withOpacity(0.28),
                      blurRadius: 10,
                      spreadRadius: 0,
                      offset    : const Offset(0, 5),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── 3. Label nama bulan DI BAWAH batang ──────────────────────
          SizedBox(
            height: monthLabelH,
            child : Center(
              child: Text(
                monthLabel,
                style: TextStyle(
                  color     : labelColor,
                  fontSize  : 12,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
                maxLines : 1,
                overflow : TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// CUSTOM PAINTER: Garis grid horizontal samar di background grafik
// Dipanggil oleh Positioned di dalam _BarUsageChart.
// =============================================================================
class _HorizontalGridPainter extends CustomPainter {
  const _HorizontalGridPainter({
    required this.lineCount,
    required this.lineColor,
  });

  /// Jumlah garis horizontal yang digambar (tidak termasuk garis dasar).
  final int   lineCount;
  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint linePaint = Paint()
      ..color      = lineColor
      ..strokeWidth= 1.0
      ..style      = PaintingStyle.stroke;

    final Paint dashedPaint = Paint()
      ..color      = lineColor.withOpacity(0.5)
      ..strokeWidth= 0.8
      ..style      = PaintingStyle.stroke;

    for (int i = 0; i <= lineCount; i++) {
      final double y = size.height - (size.height / lineCount) * i;

      // Garis dasar (i == 0) dibuat lebih tegas dari garis tengah
      if (i == 0) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
      } else {
        // Garis tengah dibuat putus-putus (dashed) agar tidak terlalu ramai
        _drawDashedLine(canvas, Offset(0, y), Offset(size.width, y), dashedPaint);
      }
    }
  }

  /// Gambar garis putus-putus antara dua titik.
  void _drawDashedLine(Canvas canvas, Offset start, Offset end, Paint paint) {
    const double dashLen = 6.0;
    const double gapLen  = 4.0;
    final double totalLen = (end - start).distance;
    double drawn = 0;
    final Offset dir = (end - start) / totalLen;

    while (drawn < totalLen) {
      final double segEnd = (drawn + dashLen).clamp(0, totalLen);
      canvas.drawLine(start + dir * drawn, start + dir * segEnd, paint);
      drawn += dashLen + gapLen;
    }
  }

  @override
  bool shouldRepaint(_HorizontalGridPainter old) =>
      old.lineCount != lineCount || old.lineColor != lineColor;
}

// (LineChartPainter sudah dihapus karena diganti Bar Chart custom)

