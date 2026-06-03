// =============================================================================
// FILE : lib/features/billing/presentation/controllers/admin_billing_controller.dart
// =============================================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ukl_pdam/features/auth/data/models/customer_model.dart';
import 'package:ukl_pdam/features/auth/data/repositories/auth_repository.dart';
import 'package:ukl_pdam/features/auth/presentation/controllers/auth_controller.dart';
import 'package:ukl_pdam/features/billing/data/models/bill_model.dart';
import 'package:ukl_pdam/features/billing/data/repositories/bill_repository.dart';
import 'package:ukl_pdam/features/billing/presentation/controllers/customer_billing_controller.dart';
import 'package:ukl_pdam/views/admin/billing/admin_add_bill_sheet.dart';
import 'package:ukl_pdam/views/admin/billing/admin_review_payment_sheet.dart';

/// Status tampilan UI halaman kelola tagihan admin.
enum AdminBillUiStatus { belumBayar, menungguVerifikasi, lunas }

class AdminBillingController extends GetxController {
  AdminBillingController({BillRepository? repository})
      : _repo = repository ?? BillRepository();

  final BillRepository _repo;

  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool isReviewingPayment = false.obs;
  final RxString errorMessage = ''.obs;
  final RxList<BillModel> bills = <BillModel>[].obs;
  final RxList<CustomerModel> customers = <CustomerModel>[].obs;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController periodController = TextEditingController();
  final TextEditingController usageController = TextEditingController();
  final Rxn<CustomerModel> selectedCustomer = Rxn<CustomerModel>();

  /// Untuk preview perkiraan total di form (reaktif saat ketik pemakaian).
  final RxDouble previewUsageM3 = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  @override
  void onClose() {
    periodController.dispose();
    usageController.dispose();
    super.onClose();
  }

  String? _adminToken() {
    if (!Get.isRegistered<AuthController>()) return null;
    final token = Get.find<AuthController>().token;
    return token.isEmpty ? null : token;
  }

  Future<void> loadData() async {
    final token = _adminToken();
    if (token == null) {
      errorMessage.value = 'Sesi admin tidak ditemukan. Silakan login ulang.';
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final results = await Future.wait([
        _repo.fetchAllBills(token: token),
        _repo.fetchCustomers(token: token),
      ]);
      bills.assignAll(results[0] as List<BillModel>);
      customers.assignAll(results[1] as List<CustomerModel>);
    } on AuthException catch (e) {
      errorMessage.value = e.message;
    } catch (e) {
      errorMessage.value = 'Gagal memuat data: $e';
    } finally {
      isLoading.value = false;
    }
  }

  List<BillModel> filteredBills({
    required int activeTabIndex,
    required String searchQuery,
  }) {
    final AdminBillUiStatus target = _tabToUiStatus(activeTabIndex);
    final byStatus = bills.where((b) => mapBillStatus(b.status) == target);

    if (searchQuery.trim().isEmpty) return byStatus.toList();

    final query = searchQuery.toLowerCase();
    return byStatus.where((b) {
      final name = (b.customerName ?? '').toLowerCase();
      final number = (b.customerNumber ?? '').toLowerCase();
      return name.contains(query) || number.contains(query);
    }).toList();
  }

  int countByStatus(AdminBillUiStatus status) {
    return bills.where((b) => mapBillStatus(b.status) == status).length;
  }

  static AdminBillUiStatus mapBillStatus(CustomerBillStatus status) {
    switch (status) {
      case CustomerBillStatus.paid:
        return AdminBillUiStatus.lunas;
      case CustomerBillStatus.processing:
        return AdminBillUiStatus.menungguVerifikasi;
      case CustomerBillStatus.unpaid:
      case CustomerBillStatus.unknown:
        return AdminBillUiStatus.belumBayar;
    }
  }

  static AdminBillUiStatus _tabToUiStatus(int tabIndex) {
    switch (tabIndex) {
      case 1:
        return AdminBillUiStatus.menungguVerifikasi;
      case 2:
        return AdminBillUiStatus.lunas;
      default:
        return AdminBillUiStatus.belumBayar;
    }
  }

  String displayCustomerName(BillModel bill) {
    if (bill.customerName != null && bill.customerName!.isNotEmpty) {
      return bill.customerName!;
    }
    final id = bill.customerId;
    if (id != null) {
      final match = customers.where((c) => c.id == id);
      if (match.isNotEmpty) return match.first.name;
    }
    return 'Pelanggan';
  }

  String displayCustomerNumber(BillModel bill) {
    if (bill.customerNumber != null && bill.customerNumber!.isNotEmpty) {
      return bill.customerNumber!;
    }
    final id = bill.customerId;
    if (id != null) {
      final match = customers.where((c) => c.id == id);
      if (match.isNotEmpty) return match.first.customerNumber;
    }
    return '-';
  }

  String displayUsage(BillModel bill) =>
      CustomerBillingController.formatUsage(bill.usageM3);

  String displayTotal(BillModel bill) =>
      CustomerBillingController.formatBillTotal(bill);

  String displayDueDateLabel(BillModel bill) =>
      bill.status == CustomerBillStatus.paid ? 'Dibayarkan' : 'Jatuh Tempo';

  /// Nomor ukur untuk API: prioritas nomor meter, lalu nomor pelanggan, lalu ID.
  static String measurementNumberFor(CustomerModel customer) {
    return BillCustomerIdentity.measurementNumber(
      id: customer.id,
      meterNumber: customer.meterNumber,
      customerNumber: customer.customerNumber,
    );
  }

  String? measurementNumberPreview(CustomerModel? customer) {
    if (customer == null) return null;
    return measurementNumberFor(customer);
  }

  void onUsageInputChanged(String value) {
    final parsed = double.tryParse(value.trim().replaceAll(',', '.'));
    previewUsageM3.value =
        parsed != null && parsed >= 0 ? parsed : 0;
  }

  double get estimatedTariffPerM3 => BillTariffConfig.referenceTariffPerM3;

  double get estimatedTotalPreview =>
      previewUsageM3.value * estimatedTariffPerM3;

  String get estimatedTotalLabel =>
      CustomerBillingController.formatCurrency(estimatedTotalPreview);

  bool canReviewPayment(BillModel bill) =>
      bill.status == CustomerBillStatus.processing || bill.hasPaymentProof;

  void openReviewPaymentSheet(BuildContext context, BillModel bill) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.45),
      builder: (_) => AdminReviewPaymentSheet(
        controller: this,
        bill: bill,
      ),
    );
  }

  String paymentProofImageUrl(BillModel bill) {
    final raw = bill.paymentProofUrl;
    if (raw == null || raw.isEmpty) return '';
    return BillModel.resolveProofUrl(raw);
  }

  Future<void> approvePayment(BillModel bill) async {
    await _reviewPayment(bill, approve: true);
  }

  Future<void> rejectPayment(BillModel bill) async {
    await _reviewPayment(bill, approve: false);
  }

  Future<void> _reviewPayment(
    BillModel bill, {
    required bool approve,
  }) async {
    final token = _adminToken();
    if (token == null) {
      _showSnack('Sesi habis', 'Silakan login ulang sebagai admin.');
      return;
    }

    isReviewingPayment.value = true;
    try {
      final updated = approve
          ? await _repo.approvePayment(token: token, billId: bill.id)
          : await _repo.rejectPayment(token: token, billId: bill.id);

      final merged = _mergeAfterReview(bill, updated, approve: approve);
      _replaceBillInList(merged);
      Get.back();
      _showSnack(
        approve ? 'Pembayaran disetujui' : 'Pembayaran ditolak',
        approve
            ? 'Tagihan ${displayCustomerName(bill)} ditandai lunas.'
            : 'Tagihan dikembalikan ke status belum bayar.',
        isSuccess: approve,
      );
    } on AuthException catch (e) {
      _showSnack('Gagal memproses', e.message);
    } catch (e) {
      _showSnack('Gagal memproses', e.toString());
    } finally {
      isReviewingPayment.value = false;
    }
  }

  BillModel _mergeAfterReview(
    BillModel previous,
    BillModel fromApi, {
    required bool approve,
  }) {
    if (fromApi.status != CustomerBillStatus.unknown) {
      return fromApi;
    }
    return fromApi.copyWith(
      status: approve
          ? CustomerBillStatus.paid
          : CustomerBillStatus.unpaid,
      paymentProofUrl: approve ? previous.paymentProofUrl : null,
    );
  }

  void _replaceBillInList(BillModel bill) {
    final index = bills.indexWhere((b) => b.id == bill.id);
    if (index >= 0) {
      bills[index] = bill;
      bills.refresh();
    }
  }

  void openAddBillSheet(BuildContext context) {
    periodController.clear();
    usageController.clear();
    previewUsageM3.value = 0;
    selectedCustomer.value =
        customers.isNotEmpty ? customers.first : null;
    formKey.currentState?.reset();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.4),
      builder: (_) => AdminAddBillSheet(controller: this),
    );
  }

  Future<void> submitCreateBill() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    final customer = selectedCustomer.value;
    if (customer == null) {
      _showSnack('Pelanggan belum dipilih', 'Pilih pelanggan dari daftar.');
      return;
    }

    final parsed = BillPeriodParser.parse(periodController.text);
    if (parsed == null) {
      _showSnack(
        'Periode tidak valid',
        'Gunakan format seperti "Juni 2026" atau "6/2026".',
      );
      return;
    }

    final usage = double.tryParse(usageController.text.replaceAll(',', '.'));

    if (usage == null || usage < 0.01) {
      _showSnack(
        'Pemakaian tidak valid',
        'Masukkan pemakaian minimal 0,01 m³.',
      );
      return;
    }

    final measurementNumber = measurementNumberFor(customer);
    if (measurementNumber.isEmpty) {
      _showSnack(
        'Nomor ukur kosong',
        'Pelanggan tidak memiliki nomor meter atau nomor pelanggan yang valid.',
      );
      return;
    }

    final token = _adminToken();
    if (token == null) {
      _showSnack('Sesi habis', 'Silakan login ulang sebagai admin.');
      return;
    }

    isSubmitting.value = true;
    try {
      final request = CreateBillRequest(
        measurementNumber: measurementNumber,
        usageValue: usage,
        customerId: customer.id,
        month: parsed.month,
        year: parsed.year,
        periodLabel: periodController.text.trim(),
      );

      await _repo.createBill(token: token, request: request);
      Get.back();
      await loadData();
      _showSnack(
        'Tagihan ditambahkan',
        'Tagihan ${customer.name} periode ${request.periodLabel ?? BillPeriodParser.format(parsed.month, parsed.year)} berhasil dibuat.',
        isSuccess: true,
      );
    } on AuthException catch (e) {
      _showSnack('Gagal menyimpan', e.message);
    } catch (e) {
      _showSnack('Gagal menyimpan', e.toString());
    } finally {
      isSubmitting.value = false;
    }
  }

  void _showSnack(String title, String message, {bool isSuccess = false}) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor:
          isSuccess ? const Color(0xFF0D47A1) : const Color(0xFFC62828),
      colorText: Colors.white,
      borderRadius: 14,
      margin: const EdgeInsets.all(14),
      duration: Duration(seconds: isSuccess ? 3 : 4),
      icon: Icon(
        isSuccess ? Icons.check_circle_rounded : Icons.error_outline_rounded,
        color: Colors.white,
        size: 20,
      ),
    );
  }

  String? validatePeriod(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Periode tagihan wajib diisi';
    }
    if (BillPeriodParser.parse(value) == null) {
      return 'Format: "Juni 2026" atau "6/2026"';
    }
    return null;
  }

  String? validateUsage(String? value) {
    if (value == null || value.trim().isEmpty) return 'Pemakaian wajib diisi';
    final n = double.tryParse(value.replaceAll(',', '.'));
    if (n == null || n < 0.01) {
      return 'Minimal pemakaian 0,01 m³ (usage_value)';
    }
    return null;
  }
}
