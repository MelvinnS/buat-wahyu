// =============================================================================
// FILE : lib/features/billing/presentation/controllers/customer_billing_controller.dart
// =============================================================================
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:ukl_pdam/features/auth/data/models/auth_model.dart';
import 'package:ukl_pdam/features/auth/data/repositories/auth_repository.dart';
import 'package:ukl_pdam/features/auth/presentation/controllers/auth_controller.dart';
import 'package:ukl_pdam/features/billing/data/models/bill_model.dart';
import 'package:ukl_pdam/features/billing/data/repositories/bill_repository.dart';

class CustomerBillingController extends GetxController {
  CustomerBillingController({BillRepository? repository})
      : _repo = repository ?? BillRepository();

  final BillRepository _repo;

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxList<BillModel> bills = <BillModel>[].obs;
  final Rxn<BillModel> selectedBill = Rxn<BillModel>();

  /// Tab filter halaman tagihan: 0=Belum Bayar, 1=Diproses, 2=Lunas.
  final RxInt activeBillTabIndex = 0.obs;

  final RxBool isUploadingPayment = false.obs;
final RxString paymentProofLocalPath = ''.obs;
final RxString paymentProofFileName = ''.obs;
final Rxn<Uint8List> paymentProofBytes = Rxn<Uint8List>();

  final ImagePicker _imagePicker = ImagePicker();

  List<BillModel> get unpaidBills => bills
      .where(
        (b) =>
            b.status == CustomerBillStatus.unpaid ||
            b.status == CustomerBillStatus.unknown,
      )
      .toList();

  List<BillModel> get processingBills =>
      bills.where((b) => b.status == CustomerBillStatus.processing).toList();

  final RxInt unpaidBillsCount = 0.obs;

  List<BillModel> get paidBills =>
      bills.where((b) => b.status == CustomerBillStatus.paid).toList();


  /// Tagihan utama di dashboard: belum bayar terbaru, atau tagihan terbaru.
  BillModel? get dashboardBill {
    if (unpaidBills.isNotEmpty) return unpaidBills.first;
    if (bills.isNotEmpty) return bills.first;
    return null;
  }

  List<BillModel> get last3BillsForTrend {
    if (bills.isEmpty) return [];
    return bills.take(3).toList().reversed.toList();
  }

  List<double> get trendUsageValues =>
      last3BillsForTrend.map((b) => b.usageM3).toList();

  List<String> get trendMonthLabels => last3BillsForTrend
      .map((b) => _shortMonthLabel(b.periodDate, b.periodLabel))
      .toList();

  @override
  void onInit() {
    super.onInit();
    fetchMyBills(force: true);
  }

  /// Nomor ukur untuk query API — sama dengan logika admin create bill.
  static List<String> measurementNumbersFor(AuthUser? user) {
    if (user == null) return [];
    final set = <String>{};
    void add(String? value) {
      final v = value?.trim() ?? '';
      if (v.isNotEmpty && v != '-') set.add(v);
    }

    add(user.meterNumber);
    add(user.customerNumber);
    add(
      BillCustomerIdentity.measurementNumber(
        id: user.id,
        meterNumber: user.meterNumber,
        customerNumber: user.customerNumber,
      ),
    );
    return set.toList();
  }

  static CustomerBillQuery buildQueryFrom(AuthUser? user) {
    if (user == null) return const CustomerBillQuery();
    return CustomerBillQuery(
      customerId: user.id > 0 ? user.id : null,
      customerNumber:
          user.customerNumber.trim().isNotEmpty ? user.customerNumber : null,
      measurementNumbers: measurementNumbersFor(user),
    );
  }

  /// Muat ulang tagihan dari GET /bills/me (Soal UKL No. 9).
  Future<void> fetchMyBills({bool silent = false, bool force = false}) async {
    if (!Get.isRegistered<AuthController>()) {
      errorMessage.value = 'Sesi login tidak ditemukan.';
      return;
    }

    final auth = Get.find<AuthController>();
    final String token = auth.token;
    if (token.isEmpty) {
      errorMessage.value = 'Token tidak tersedia. Silakan login ulang.';
      return;
    }

    if (force) {
      bills.clear();
      selectedBill.value = null;
      unpaidBillsCount.value = 0;
    }


    if (!silent) isLoading.value = true;
    errorMessage.value = '';

    try {
      final list = await _repo.fetchMyBills(
        token: token,
        noCache: true,
      );
      bills.assignAll(list);

      // UKL No. 9: hitung jumlah tagihan belum dibayar (paid == false)
      // Di model aplikasi ini status unpaid/unknown merepresentasikan paid == false.
      final unpaidCount = list.where((b) =>
          b.status == CustomerBillStatus.unpaid ||
          b.status == CustomerBillStatus.unknown)
          .length;
      unpaidBillsCount.value = unpaidCount;


      final BillModel? current = selectedBill.value;
      if (current != null) {
        final matches = list.where((b) => b.id == current.id);
        selectedBill.value =
            matches.isNotEmpty ? matches.first : dashboardBill;
      }
    } on AuthException catch (e) {
      errorMessage.value = e.message;
    } catch (e) {
      errorMessage.value = 'Gagal memuat tagihan: $e';
    } finally {
      if (!silent) isLoading.value = false;
    }
  }

  void selectBill(BillModel bill) => selectedBill.value = bill;

  /// Bottom sheet bayar & upload bukti (Soal UKL No. 7).
  void openPaymentSheet(BillModel bill) {
    selectBill(bill);
    clearPaymentProofSelection();
    Get.bottomSheet(
      _CustomerPaymentSheet(bill: bill),
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
    );
  }

  void setActiveBillTab(int index) {
    if (index < 0 || index > 2) return;
    activeBillTabIndex.value = index;
  }

  bool get hasSelectedPaymentProof =>
    paymentProofBytes.value != null ||
    paymentProofLocalPath.value.trim().isNotEmpty;

  /// Web/debug: submit tanpa foto wajib (JSON status diproses).
  bool get canSubmitPaymentProof =>
      hasSelectedPaymentProof || kDebugMode || kIsWeb;

  void clearPaymentProofSelection() {
  paymentProofLocalPath.value = '';
  paymentProofFileName.value = '';
  paymentProofBytes.value = null;
}

  Future<void> pickPaymentProof(ImageSource source) async {
    try {
      final file = await _imagePicker.pickImage(
  source: source,
  maxWidth: 2048,
  imageQuality: 85,
);

if (file == null) return;

paymentProofLocalPath.value = file.path;
paymentProofFileName.value = file.name;
paymentProofBytes.value = await file.readAsBytes();
    } catch (e) {
      _showPaymentSnack(
        'Gagal memilih foto',
        'Tidak dapat mengambil gambar: $e',
        isError: true,
      );
    }
  }

  Future<void> showPaymentProofSourcePicker(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return SafeArea(
          child: Container(
            margin: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined),
                  title: const Text('Galeri'),
                  onTap: () {
                    Navigator.pop(ctx);
                    pickPaymentProof(ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.camera_alt_outlined),
                  title: const Text('Kamera'),
                  onTap: () {
                    Navigator.pop(ctx);
                    pickPaymentProof(ImageSource.camera);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Upload bukti transfer; setelah sukses status lokal → Diproses.
  Future<bool> submitPaymentProof() async {
    final bill = selectedBill.value;
    if (bill == null) {
      _showPaymentSnack('Tagihan tidak dipilih', 'Pilih tagihan terlebih dahulu.');
      return false;
    }
    if (!canSubmitPaymentProof) {
      _showPaymentSnack(
        'Bukti belum diunggah',
        'Harap unggah bukti transfer terlebih dahulu.',
        isError: true,
      );
      return false;
    }

    if (kIsWeb && !hasSelectedPaymentProof) {
      _showPaymentSnack(
        'Mode Web',
        'Konfirmasi dikirim tanpa lampiran foto (status diproses).',
      );
    } else if (kDebugMode && !hasSelectedPaymentProof) {
      _showPaymentSnack(
        'Mode dev',
        'Menggunakan gambar dummy untuk uji upload.',
      );
    }

    if (!Get.isRegistered<AuthController>()) {
      _showPaymentSnack('Sesi habis', 'Silakan login ulang.', isError: true);
      return false;
    }

    final token = Get.find<AuthController>().token;
    if (token.isEmpty) {
      _showPaymentSnack('Sesi habis', 'Silakan login ulang.', isError: true);
      return false;
    }

    isUploadingPayment.value = true;
    try {
      final updated = await _repo.submitPaymentProof(
  token: token,
  billId: bill.id,
  filePath: paymentProofLocalPath.value,
  fileBytes: paymentProofBytes.value,
  fileName: paymentProofFileName.value,
);
      final merged = _mergeAfterUpload(bill, updated);
      _replaceBillInList(merged);
      selectedBill.value = merged;
      clearPaymentProofSelection();
      setActiveBillTab(1);

      _showPaymentSnack(
        'Bukti terkirim',
        'Pembayaran sedang ditinjau admin.',
        isSuccess: true,
      );
      if (Get.isBottomSheetOpen == true) Get.back();
      return true;
    } on AuthException catch (e) {
      _showPaymentSnack('Gagal mengirim', e.message, isError: true);
      return false;
    } catch (e) {
      _showPaymentSnack('Gagal mengirim', e.toString(), isError: true);
      return false;
    } finally {
      isUploadingPayment.value = false;
    }
  }

  BillModel _mergeAfterUpload(BillModel previous, BillModel fromApi) {
    final status = fromApi.status == CustomerBillStatus.unknown
        ? CustomerBillStatus.processing
        : fromApi.status;
    final proof = fromApi.paymentProofUrl ?? previous.paymentProofUrl;
    return fromApi.copyWith(
      status: status,
      paymentProofUrl: proof,
    );
  }

  void _replaceBillInList(BillModel bill) {
    final index = bills.indexWhere((b) => b.id == bill.id);
    if (index >= 0) {
      bills[index] = bill;
    } else {
      bills.insert(0, bill);
    }
    bills.refresh();
  }

  void _showPaymentSnack(
    String title,
    String message, {
    bool isError = false,
    bool isSuccess = false,
  }) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: isSuccess
          ? const Color(0xFF0D47A1)
          : isError
              ? const Color(0xFFC62828)
              : const Color(0xFF37474F),
      colorText: Colors.white,
      borderRadius: 14,
      margin: const EdgeInsets.all(14),
      duration: Duration(seconds: isSuccess ? 3 : 4),
    );
  }

  /// Total rupiah yang ditampilkan di UI (sinkron admin / kalkulasi backend).
  static double billDisplayTotal(BillModel bill) => bill.displayTotal;

  static String formatBillTotal(BillModel bill) =>
      formatCurrency(billDisplayTotal(bill));

  static String formatCurrency(double amount) {
    if (amount <= 0) return 'Rp 0';
    final fmt = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return fmt.format(amount);
  }

  static String formatUsage(double m3) {
    if (m3 == m3.roundToDouble()) {
      return '${m3.toInt()} m³';
    }
    return '${m3.toStringAsFixed(1)} m³';
  }

  String _shortMonthLabel(DateTime? date, String fallback) {
    if (date != null) {
      return DateFormat('MMM yyyy', 'id_ID').format(date);
    }
    final parts = fallback.split(' ');
    if (parts.length >= 2) {
      final month = parts.first.substring(0, 3);
      return '$month ${parts.last}';
    }
    return fallback;
  }
}

// =============================================================================
// Bottom sheet: Bayar & upload bukti transfer
// =============================================================================

class _CustomerPaymentSheet extends StatelessWidget {
  const _CustomerPaymentSheet({required this.bill});

  final BillModel bill;

  static const Color _primary = Color(0xFF0D47A1);
  static const Color _textDark = Color(0xFF1A2332);
  static const Color _textGray = Color(0xFF6B7A8D);
  static const Color _border = Color(0xFFE2E8F4);
  static const Color _bgField = Color(0xFFF4F7FA);

  @override
  Widget build(BuildContext context) {
    final CustomerBillingController c =
        Get.find<CustomerBillingController>();

    return DraggableScrollableSheet(
      initialChildSize: 0.82,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (_, scrollCtrl) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 8),
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 12, 0),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Bayar & Upload Bukti',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: _textDark,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: const Icon(Icons.close_rounded, color: _textGray),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: _bgField,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: _border),
                        ),
                        child: Column(
                          children: [
                            _row('Periode', '${bill.monthLabel} ${bill.yearLabel}'),
                            const SizedBox(height: 8),
                            _row(
                              'Pemakaian',
                              CustomerBillingController.formatUsage(bill.usageM3),
                            ),
                            const SizedBox(height: 8),
                            _row(
                              'Total Harga',
                              CustomerBillingController.formatBillTotal(bill),
                              bold: true,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Unggah Bukti Transfer',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _textDark,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Obx(() {
                        final hasPhoto = c.hasSelectedPaymentProof;
                        return InkWell(
                          onTap: c.isUploadingPayment.value
                              ? null
                              : () => c.showPaymentProofSourcePicker(context),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            width: double.infinity,
                            height: 130,
                            decoration: BoxDecoration(
                              color: hasPhoto
                                  ? const Color(0xFFE8F5E9)
                                  : _bgField,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: hasPhoto
                                    ? const Color(0xFF2E7D32)
                                    : _primary.withOpacity(0.35),
                                width: 1.5,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  hasPhoto
                                      ? Icons.check_circle_outline
                                      : Icons.upload_file_rounded,
                                  color: hasPhoto
                                      ? const Color(0xFF2E7D32)
                                      : _primary,
                                  size: 32,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  hasPhoto
                                      ? c.paymentProofFileName.value
                                      : 'Pilih foto struk / resi transfer',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: hasPhoto
                                        ? const Color(0xFF2E7D32)
                                        : _primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 24),
                      Obx(
                        () => SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: c.isUploadingPayment.value
                                ? null
                                : () async {
                                    final ok = await c.submitPaymentProof();
                                    if (ok) {
                                      await c.fetchMyBills(
                                        silent: true,
                                        force: true,
                                      );
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primary,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor:
                                  _primary.withOpacity(0.45),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            child: c.isUploadingPayment.value
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Kirim Bukti Pembayaran',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static Widget _row(String label, String value, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12.5, color: _textGray),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 15 : 13.5,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
            color: bold ? _primary : _textDark,
          ),
        ),
      ],
    );
  }
}
