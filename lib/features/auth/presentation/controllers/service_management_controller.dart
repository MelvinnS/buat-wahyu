// =============================================================================
// FILE : lib/features/services/presentation/controllers/service_management_controller.dart
//
// PERBAIKAN YANG DITERAPKAN:
//   [1] _ServiceFormSheet & _DeleteConfirmDialog dideklarasikan lengkap di
//       bagian bawah file ini — tidak ada lagi "Undefined class" error.
//   [2] Semua WidgetState / WidgetStateProperty diganti MaterialState /
//       MaterialStateProperty agar kompatibel dengan Flutter SDK lama.
//   [3] Import lokal menggunakan relative path (../../) — aman dari perbedaan
//       nama package di pubspec.yaml.
// =============================================================================
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:ukl_pdam/features/auth/data/repositories/auth_repository.dart';
import 'package:ukl_pdam/features/auth/data/repositories/service_repository.dart';
import 'package:ukl_pdam/features/auth/presentation/controllers/auth_controller.dart';

import '../../data/models/service_model.dart';

class ServiceManagementController extends GetxController {
  ServiceManagementController({ServiceRepository? repository})
      : _repo = repository ?? ServiceRepository();

  final ServiceRepository _repo;
  // FORM KEYS & TEXT EDITING CONTROLLERS
  // Semua TextEditingController untuk field di dalam BottomSheet form.
  // Diinisialisasi di sini dan di-dispose di onClose() agar tidak memory leak.
  // ===========================================================================
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController nameCtrl     = TextEditingController();
  final TextEditingController codeCtrl     = TextEditingController();
  final TextEditingController descCtrl     = TextEditingController();
  final TextEditingController priceCtrl    = TextEditingController();
  final TextEditingController minUsageCtrl = TextEditingController();
  final TextEditingController maxUsageCtrl = TextEditingController();
  final TextEditingController searchCtrl   = TextEditingController();

  // ===========================================================================
  // REACTIVE STATE VARIABLES (Rx)
  // Bungkus dengan Obx() di View agar UI rebuild otomatis saat nilai berubah.
  // ===========================================================================

  /// Semua data service yang diterima dari API / mock data.
  final RxList<ServiceModel> _allServices = <ServiceModel>[].obs;

  /// Service yang tampil setelah search + filter diterapkan.
  final RxList<ServiceModel> filteredServices = <ServiceModel>[].obs;

  /// true saat data pertama kali dimuat (tampilkan shimmer loading).
  final RxBool isLoading = true.obs;

  /// true saat operasi create/update sedang diproses (tombol simpan spinner).
  final RxBool isSaving = false.obs;

  /// true saat operasi delete sedang diproses (tombol hapus spinner).
  final RxBool isDeleting = false.obs;

  /// Mode form — true: sedang edit, false: sedang tambah baru.
  final RxBool isEditMode = false.obs;

  /// Nilai status aktif di dalam form (dikendalikan oleh Switch).
  final RxBool formIsActive = true.obs;

  /// Filter status yang sedang aktif. Nilai: 'all' | 'active' | 'inactive'.
  final RxString activeFilter = 'all'.obs;

  /// Service yang sedang diedit. null jika mode tambah baru.
  final Rxn<ServiceModel> editingService = Rxn<ServiceModel>();

  // ===========================================================================
  // COMPUTED GETTERS (non-reactive — dibaca di dalam Obx parent)
  // Getter ini aman dipanggil dari dalam blok Obx() di View karena View sudah
  // subscribe ke filteredServices / _allServices yang menampungnya.
  // ===========================================================================

  int get totalServices => _allServices.length;
  int get activeCount   => _allServices.where((s) => s.isActive).length;
  int get inactiveCount => _allServices.where((s) => !s.isActive).length;

  // Formatter Rupiah — dipakai di kartu service via formatRupiah()
  final NumberFormat _rupiahFmt = NumberFormat.currency( //DAN BAGIAN INI YANG EROR (NumberFormat)
    locale       : 'id_ID',
    symbol       : 'Rp ',
    decimalDigits: 0,
  );

  /// Format angka double menjadi string mata uang Rupiah.
  /// Contoh: 3500.0 → "Rp 3.500"
  String formatRupiah(double value) => _rupiahFmt.format(value);

  // ===========================================================================
  // LIFECYCLE
  // ===========================================================================

  @override
  void onInit() {
    super.onInit();
    fetchServices();
    searchCtrl.addListener(_applyFilterAndSearch);
  }

  @override
  void onClose() {
    // Wajib dispose semua TextEditingController untuk mencegah memory leak.
    nameCtrl.dispose();
    codeCtrl.dispose();
    descCtrl.dispose();
    priceCtrl.dispose();
    minUsageCtrl.dispose();
    maxUsageCtrl.dispose();
    searchCtrl.dispose();
    super.onClose();
  }

  // ===========================================================================
  // DATA LOADING — GET /services
  // ===========================================================================

  String get _authToken {
    if (Get.isRegistered<AuthController>()) {
      final token = Get.find<AuthController>().token;
      if (token.isNotEmpty) return token;
    }
    return '';
  }

  Future<void> fetchServices() async {
    isLoading.value = true;
    try {
      final list = await _repo.fetchServices(token: _authToken);
      _allServices.assignAll(list);
      _applyFilterAndSearch();
    } on AuthException catch (e) {
      _showErrorSnack(e.message);
    } on DioException catch (e) {
      _showErrorSnack(ServiceRepository.mapError(e).message);
    } catch (e) {
      _showErrorSnack('Gagal memuat data layanan: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> onRefresh() async => fetchServices();

  // ===========================================================================
  // SEARCH & FILTER
  // ===========================================================================

  /// Ganti filter status aktif dan terapkan ulang search + filter.
  void onFilterChanged(String filter) {
    activeFilter.value = filter;
    _applyFilterAndSearch();
  }

  /// Terapkan pencarian teks dan filter status secara bersamaan.
  /// Dipanggil otomatis oleh listener searchCtrl dan onFilterChanged().
  void _applyFilterAndSearch() {
    final String query = searchCtrl.text.trim().toLowerCase();
    List<ServiceModel> result = List<ServiceModel>.from(_allServices);

    // Langkah 1: filter berdasarkan status
    if (activeFilter.value == 'active') {
      result = result.where((s) => s.isActive).toList();
    } else if (activeFilter.value == 'inactive') {
      result = result.where((s) => !s.isActive).toList();
    }

    // Langkah 2: filter berdasarkan teks (nama ATAU kode ATAU deskripsi)
    if (query.isNotEmpty) {
      result = result.where((s) {
        return s.name.toLowerCase().contains(query) ||
               s.code.toLowerCase().contains(query) ||
               s.description.toLowerCase().contains(query);
      }).toList();
    }

    filteredServices.assignAll(result);
  }

  // ===========================================================================
  // FORM MANAGEMENT
  // ===========================================================================

  /// Siapkan form kosong untuk mode TAMBAH BARU, lalu buka BottomSheet.
  void openAddSheet() {
    isEditMode.value     = false;
    editingService.value = null;
    formIsActive.value   = true;
    _clearFormFields();
    _openBottomSheet();
  }

  /// Isi form dengan data [service] untuk mode EDIT, lalu buka BottomSheet.
  void openEditSheet(ServiceModel service) {
    isEditMode.value     = true;
    editingService.value = service;
    formIsActive.value   = service.isActive;

    nameCtrl.text     = service.name;
    codeCtrl.text     = service.code;
    descCtrl.text     = service.description;
    priceCtrl.text    = service.pricePerM3.toStringAsFixed(0);
    minUsageCtrl.text = service.minUsage.toStringAsFixed(0);
    maxUsageCtrl.text = service.maxUsage.toStringAsFixed(0);

    _openBottomSheet();
  }

  /// Reset semua field form ke kondisi kosong.
  void _clearFormFields() {
    formKey.currentState?.reset();
    nameCtrl.clear();
    codeCtrl.clear();
    descCtrl.clear();
    priceCtrl.clear();
    minUsageCtrl.clear();
    maxUsageCtrl.clear();
  }

  /// Tampilkan _ServiceFormSheet sebagai modal bottom sheet.
  void _openBottomSheet() {
    Get.bottomSheet(
      _ServiceFormSheet(),
      isScrollControlled: true,
      isDismissible     : true,
      enableDrag        : true,
      backgroundColor   : Colors.transparent,
      // Pastikan sheet naik ketika keyboard muncul
      ignoreSafeArea    : false,
    );
  }

  // ===========================================================================
  // CRUD OPERATIONS
  // ===========================================================================

  /// Simpan form — otomatis memilih create atau update berdasarkan [isEditMode].
  Future<void> onSavePressed() async {
    // Validasi semua field form sebelum dikirim
    if (!(formKey.currentState?.validate() ?? false)) return;

    // Bangun payload dari isi form
    final ServiceModel payload = ServiceModel(
      id: editingService.value?.id,
      name: nameCtrl.text.trim(),
      code: codeCtrl.text.trim().isNotEmpty
          ? codeCtrl.text.trim().toUpperCase()
          : ServiceModel.fromJson({'name': nameCtrl.text.trim()}).code,
      description: descCtrl.text.trim(),
      pricePerM3: double.tryParse(
            priceCtrl.text.trim().replaceAll('.', '').replaceAll(',', ''),
          ) ??
          0.0,
      minUsage: double.tryParse(minUsageCtrl.text.trim()) ?? 0.0,
      maxUsage: double.tryParse(maxUsageCtrl.text.trim()) ?? 0.0,
      isActive: formIsActive.value,
    );

    isSaving.value = true;
    try {
      if (isEditMode.value && editingService.value?.id != null) {
        final updated = await _repo.updateService(
          token: _authToken,
          id: editingService.value!.id!,
          payload: payload.toApiPayload(),
        );
        final merged = updated.copyWith(
          id: editingService.value!.id,
          code: payload.code,
          description: payload.description,
          isActive: payload.isActive,
        );
        final idx = _allServices.indexWhere(
          (s) => s.id == editingService.value!.id,
        );
        if (idx != -1) _allServices[idx] = merged;
        _showSuccessSnack('Data Layanan Berhasil Diperbarui');
      } else {
        final created = await _repo.createService(
          token: _authToken,
          payload: payload.toApiPayload(),
        );
        final merged = created.copyWith(
          code: payload.code,
          description: payload.description,
          isActive: payload.isActive,
        );
        _allServices.add(merged);
        _showSuccessSnack('Layanan Baru Berhasil Ditambahkan');
      }

      _applyFilterAndSearch();
      Get.back();
    } on AuthException catch (e) {
      _showErrorSnack(e.message);
    } on DioException catch (e) {
      _showErrorSnack(ServiceRepository.mapError(e).message);
    } catch (e) {
      _showErrorSnack('Gagal menyimpan data. Periksa koneksi dan coba lagi.');
    } finally {
      isSaving.value = false;
    }
  }

  /// Tampilkan dialog konfirmasi sebelum menghapus [service].
  void onDeletePressed(ServiceModel service) {
    Get.dialog(
      _DeleteConfirmDialog(service: service),
      barrierDismissible: true,
    );
  }

  /// Eksekusi penghapusan setelah user menekan "Ya, Hapus" di dialog.
  Future<void> confirmDelete(ServiceModel service) async {
    Get.back();
    if (service.id == null) {
      _showErrorSnack('ID layanan tidak valid.');
      return;
    }
    isDeleting.value = true;
    try {
      await _repo.deleteService(token: _authToken, id: service.id!);
      _allServices.removeWhere((s) => s.id == service.id);
      _applyFilterAndSearch();
      _showSuccessSnack('Layanan "${service.name}" berhasil dihapus');
    } on AuthException catch (e) {
      _showErrorSnack(e.message);
    } on DioException catch (e) {
      _showErrorSnack(ServiceRepository.mapError(e).message);
    } catch (e) {
      _showErrorSnack('Gagal menghapus layanan. Coba lagi.');
    } finally {
      isDeleting.value = false;
    }
  }

  // ===========================================================================
  // FORM VALIDATORS
  // Dikembalikan sebagai fungsi sehingga bisa langsung dipakai di validator:.
  // ===========================================================================

  String? validateName(String? v) {
    if (v == null || v.trim().isEmpty) {
      return 'Nama layanan tidak boleh kosong';
    }
    if (v.trim().length < 3) {
      return 'Nama layanan minimal 3 karakter';
    }
    return null;
  }

  String? validateCode(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    if (v.trim().length < 2) {
      return 'Kode minimal 2 karakter';
    }
    final bool duplicate = _allServices.any(
      (s) =>
          s.code.toUpperCase() == v.trim().toUpperCase() &&
          s.id != editingService.value?.id,
    );
    if (duplicate) {
      return 'Kode layanan "${v.trim().toUpperCase()}" sudah digunakan';
    }
    return null;
  }

  String? validatePrice(String? v) {
    if (v == null || v.trim().isEmpty) {
      return 'Harga tidak boleh kosong';
    }
    final double? parsed = double.tryParse(
      v.trim().replaceAll('.', '').replaceAll(',', ''),
    );
    if (parsed == null) {
      return 'Masukkan angka yang valid (contoh: 3500)';
    }
    if (parsed <= 0) {
      return 'Harga harus lebih dari 0';
    }
    return null;
  }

  String? validateMinUsage(String? v) {
    if (v == null || v.trim().isEmpty) {
      return 'Minimal pemakaian tidak boleh kosong';
    }
    final double? parsed = double.tryParse(v.trim());
    if (parsed == null) {
      return 'Masukkan angka yang valid';
    }
    if (parsed < 0) {
      return 'Minimal pemakaian tidak boleh negatif';
    }
    return null;
  }

  String? validateMaxUsage(String? v) {
    if (v == null || v.trim().isEmpty) {
      return 'Maksimal pemakaian tidak boleh kosong';
    }
    final double? parsed = double.tryParse(v.trim());
    if (parsed == null) {
      return 'Masukkan angka yang valid';
    }
    final double min = double.tryParse(minUsageCtrl.text.trim()) ?? 0.0;
    if (parsed <= min) {
      return 'Maks harus lebih besar dari Min (${min.toStringAsFixed(0)} m³)';
    }
    return null;
  }

  // ===========================================================================
  // SNACKBAR HELPERS
  // ===========================================================================

  void _showSuccessSnack(String message) {
    Get.snackbar(
      '',
      '',
      titleText: Row(
        children: [
          const Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color     : Colors.white,
                fontWeight: FontWeight.w600,
                fontSize  : 13,
              ),
            ),
          ),
        ],
      ),
      messageText    : const SizedBox.shrink(),
      backgroundColor: const Color(0xFF2E7D32),
      snackPosition  : SnackPosition.TOP,
      margin         : const EdgeInsets.all(14),
      borderRadius   : 12,
      duration       : const Duration(seconds: 3),
      isDismissible  : true,
    );
  }

  void _showErrorSnack(String message) {
    Get.snackbar(
      'Terjadi Kesalahan',
      message,
      backgroundColor: const Color(0xFFC62828),
      colorText      : Colors.white,
      snackPosition  : SnackPosition.TOP,
      margin         : const EdgeInsets.all(14),
      borderRadius   : 12,
      duration       : const Duration(seconds: 4),
      isDismissible  : true,
    );
  }

  // Form sheet & dialog widgets di bawah file ini.
}

// =============================================================================
// WIDGET: _ServiceFormSheet
//
// BottomSheet form untuk CREATE dan UPDATE layanan.
// Menggunakan DraggableScrollableSheet agar bisa di-drag user dan form
// dapat di-scroll saat keyboard muncul.
//
// Diletakkan di file yang sama dengan controller agar bisa memanggil
// Get.find<ServiceManagementController>() tanpa prop-drilling.
//
// FIX #2 DITERAPKAN:
//   Switch.trackColor menggunakan MaterialStateProperty.resolveWith
//   dan MaterialState — bukan WidgetStateProperty / WidgetState.
// =============================================================================
class _ServiceFormSheet extends StatelessWidget {
  _ServiceFormSheet();

  // Ambil instance controller yang sudah ada (bukan Get.put — controller
  // sudah didaftarkan oleh ServiceManagementPage).
  final ServiceManagementController c =
      Get.find<ServiceManagementController>();

  // ── Warna lokal untuk komponen sheet ──────────────────────────────────────
  static const Color _primary  = Color(0xFF0D47A1);
  static const Color _bgSheet  = Color(0xFFFFFFFF);
  static const Color _bgField  = Color(0xFFF4F7FA);
  static const Color _textDark = Color(0xFF1A2332);
  static const Color _textGray = Color(0xFF6B7A8D);
  static const Color _border   = Color(0xFFE2E8F4);
  static const Color _errorRed = Color(0xFFC62828);

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.92,
      minChildSize    : 0.60,
      maxChildSize    : 0.95,
      builder         : (_, ScrollController scrollCtrl) {
        return Container(
          decoration: const BoxDecoration(
            color       : _bgSheet,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [

              // ── Handle drag ────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 4),
                child  : Container(
                  width : 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color       : _border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // ── Header: judul + tombol close ──────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 12, 0),
                child  : Row(
                  children: [
                    Expanded(
                      child: Obx(() => Text(
                        c.isEditMode.value
                            ? 'Edit Layanan'
                            : 'Tambah Layanan Baru',
                        style: const TextStyle(
                          fontSize  : 18,
                          fontWeight: FontWeight.w700,
                          color     : _textDark,
                        ),
                      )),
                    ),
                    IconButton(
                      icon     : const Icon(Icons.close_rounded,
                          color: _textGray, size: 22),
                      onPressed: () => Get.back(),
                      tooltip  : 'Tutup',
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child  : Divider(color: _border, height: 20, thickness: 1),
              ),

              // ── Body form yang bisa di-scroll ─────────────────────────
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollCtrl,
                  padding   : const EdgeInsets.fromLTRB(20, 0, 20, 40),
                  child     : Form(
                    key : c.formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children          : [

                        // ── Nama Layanan ─────────────────────────────────
                        _fieldLabel('Nama Layanan'),
                        _buildTextField(
                          controller    : c.nameCtrl,
                          hint          : 'Contoh: Kategori Rumah Tangga Tier 1',
                          prefixIcon    : Icons.water_drop_outlined,
                          validator     : c.validateName,
                          capitalization: TextCapitalization.words,
                        ),
                        const SizedBox(height: 16),

                        // ── Kode Layanan ─────────────────────────────────
                        _fieldLabel('Kode Layanan (Opsional)'),
                        _buildTextField(
                          controller    : c.codeCtrl,
                          hint          : 'Contoh: RT-01',
                          prefixIcon    : Icons.tag_rounded,
                          validator     : c.validateCode,
                          capitalization: TextCapitalization.characters,
                        ),
                        const SizedBox(height: 16),

                        // ── Deskripsi (opsional) ──────────────────────────
                        _fieldLabel('Deskripsi (Opsional)'),
                        _buildTextField(
                          controller: c.descCtrl,
                          hint      : 'Keterangan singkat tentang layanan ini',
                          prefixIcon: Icons.notes_rounded,
                          validator : null,
                          maxLines  : 3,
                        ),
                        const SizedBox(height: 16),

                        // ── Min & Max Pemakaian dalam satu Row ───────────
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children          : [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children          : [
                                  _fieldLabel('Min Pemakaian (m³)'),
                                  _buildTextField(
                                    controller: c.minUsageCtrl,
                                    hint      : '0',
                                    prefixIcon: Icons.arrow_downward_rounded,
                                    validator : c.validateMinUsage,
                                    inputType : TextInputType.number,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children          : [
                                  _fieldLabel('Maks Pemakaian (m³)'),
                                  _buildTextField(
                                    controller: c.maxUsageCtrl,
                                    hint      : '10',
                                    prefixIcon: Icons.arrow_upward_rounded,
                                    validator : c.validateMaxUsage,
                                    inputType : TextInputType.number,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // ── Harga per m³ ──────────────────────────────────
                        _fieldLabel('Harga per m³ (Rp)'),
                        _buildTextField(
                          controller: c.priceCtrl,
                          hint      : 'Contoh: 3500',
                          prefixIcon: Icons.payments_outlined,
                          validator : c.validatePrice,
                          inputType : TextInputType.number,
                        ),
                        const SizedBox(height: 20),

                        // ── Toggle Status Aktif / Nonaktif ────────────────
                        Container(
                          padding   : const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical  : 14,
                          ),
                          decoration: BoxDecoration(
                            color       : _bgField,
                            borderRadius: BorderRadius.circular(12),
                            border      : Border.all(color: _border),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.toggle_on_outlined,
                                color: _textGray,
                                size : 22,
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children          : [
                                    Text(
                                      'Status Layanan',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color     : _textDark,
                                        fontSize  : 14,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Layanan nonaktif tidak dapat dipilih oleh pelanggan',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color   : _textGray,
                                        height  : 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // FIX #2: MaterialState (bukan WidgetState)
                              Obx(() => Switch(
                                value    : c.formIsActive.value,
                                onChanged: (bool v) =>
                                    c.formIsActive.value = v,
                                activeColor: _primary,
                                trackColor : MaterialStateProperty.resolveWith(
                                  (Set<MaterialState> states) {
                                    if (states.contains(
                                        MaterialState.selected)) {
                                      return _primary.withOpacity(0.28);
                                    }
                                    return Colors.grey.shade300;
                                  },
                                ),
                              )),
                            ],
                          ),
                        ),

                        const SizedBox(height: 28),

                        // ── Tombol Simpan ─────────────────────────────────
                        Obx(() => SizedBox(
                          width : double.infinity,
                          height: 52,
                          child : ElevatedButton.icon(
                            onPressed: c.isSaving.value
                                ? null
                                : c.onSavePressed,
                            icon: c.isSaving.value
                                ? const SizedBox(
                                    width : 18,
                                    height: 18,
                                    child : CircularProgressIndicator(
                                      color      : Colors.white,
                                      strokeWidth: 2.5,
                                    ),
                                  )
                                : Icon(
                                    c.isEditMode.value
                                        ? Icons.save_rounded
                                        : Icons.add_circle_outline_rounded,
                                    size: 20,
                                  ),
                            label: Text(
                              c.isSaving.value
                                  ? 'Menyimpan...'
                                  : c.isEditMode.value
                                      ? 'Perbarui Layanan'
                                      : 'Simpan Layanan',
                              style: const TextStyle(
                                fontSize  : 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor       : _primary,
                              foregroundColor       : Colors.white,
                              disabledBackgroundColor:
                                  _primary.withOpacity(0.50),
                              disabledForegroundColor:
                                  Colors.white.withOpacity(0.7),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              elevation  : 3,
                              shadowColor: _primary.withOpacity(0.40),
                            ),
                          ),
                        )),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── Helper: label di atas setiap field ────────────────────────────────────
  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child  : Text(
        text,
        style: const TextStyle(
          fontSize  : 13,
          fontWeight: FontWeight.w600,
          color     : _textDark,
          letterSpacing: 0.1,
        ),
      ),
    );
  }

  // ── Helper: TextFormField dengan gaya konsisten ───────────────────────────
  Widget _buildTextField({
    required TextEditingController          controller,
    required String                         hint,
    required IconData                       prefixIcon,
    required FormFieldValidator<String>?    validator,
    TextInputType    inputType      = TextInputType.text,
    TextCapitalization capitalization = TextCapitalization.none,
    int              maxLines       = 1,
  }) {
    return TextFormField(
      controller        : controller,
      keyboardType      : inputType,
      textCapitalization: capitalization,
      maxLines          : maxLines,
      validator         : validator,
      style             : const TextStyle(
        fontSize: 14,
        color   : _textDark,
      ),
      decoration: InputDecoration(
        hintText      : hint,
        hintStyle     : const TextStyle(color: _textGray, fontSize: 13),
        prefixIcon    : Icon(prefixIcon, color: _primary, size: 20),
        filled        : true,
        fillColor     : _bgField,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical  : 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide  : const BorderSide(color: _border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide  : const BorderSide(color: _border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide  : const BorderSide(color: _primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide  : const BorderSide(color: _errorRed, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide  : const BorderSide(color: _errorRed, width: 2),
        ),
        errorStyle: const TextStyle(
          fontSize  : 11.5,
          color     : _errorRed,
          height    : 1.3,
        ),
      ),
    );
  }
}

// =============================================================================
// WIDGET: _DeleteConfirmDialog
//
// Dialog konfirmasi premium sebelum menghapus satu entri service.
// Ditampilkan oleh ServiceManagementController.onDeletePressed() via Get.dialog().
//
// Menggunakan Get.find<ServiceManagementController>() untuk memanggil
// confirmDelete() saat user menekan "Ya, Hapus".
// =============================================================================
class _DeleteConfirmDialog extends StatelessWidget {
  const _DeleteConfirmDialog({required this.service});

  final ServiceModel service;

  static const Color _textDark = Color(0xFF1A2332);
  static const Color _textGray = Color(0xFF6B7A8D);
  static const Color _errorRed = Color(0xFFC62828);
  static const Color _errorBg  = Color(0xFFFFEBEE);
  static const Color _border   = Color(0xFFE2E8F4);

  @override
  Widget build(BuildContext context) {
    final ServiceManagementController c =
        Get.find<ServiceManagementController>();

    return Dialog(
      shape          : RoundedRectangleBorder(
        borderRadius : BorderRadius.circular(20),
      ),
      backgroundColor: Colors.white,
      insetPadding   : const EdgeInsets.symmetric(horizontal: 32),
      child          : Padding(
        padding: const EdgeInsets.all(24),
        child  : Column(
          mainAxisSize: MainAxisSize.min,
          children    : [

            // ── Ikon tempat sampah dalam lingkaran merah muda ───────────
            Container(
              width : 68,
              height: 68,
              decoration: const BoxDecoration(
                color: _errorBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.delete_outline_rounded,
                color: _errorRed,
                size : 34,
              ),
            ),
            const SizedBox(height: 18),

            // ── Judul dialog ────────────────────────────────────────────
            const Text(
              'Hapus Layanan Ini?',
              style: TextStyle(
                fontSize  : 18,
                fontWeight: FontWeight.w700,
                color     : _textDark,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),

            // ── Deskripsi: nama service di-bold ─────────────────────────
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 13.5,
                  color   : _textGray,
                  height  : 1.55,
                ),
                children: [
                  const TextSpan(text: 'Layanan '),
                  TextSpan(
                    text : '"${service.name}"',
                    style: const TextStyle(
                      color     : _textDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const TextSpan(
                    text: ' akan dihapus secara permanen.\n'
                        'Tindakan ini tidak dapat dibatalkan.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Garis pemisah tipis ─────────────────────────────────────
            const Divider(color: _border, height: 1, thickness: 1),
            const SizedBox(height: 20),

            // ── Tombol Batal & Ya, Hapus ────────────────────────────────
            Row(
              children: [

                // Tombol Batal
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    style    : OutlinedButton.styleFrom(
                      side        : const BorderSide(
                        color: _border,
                        width: 1.5,
                      ),
                      shape       : RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding     : const EdgeInsets.symmetric(vertical: 13),
                      foregroundColor: _textDark,
                    ),
                    child: const Text(
                      'Batal',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize  : 14,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // Tombol Ya, Hapus — menampilkan spinner saat isDeleting
                Expanded(
                  child: Obx(() => ElevatedButton(
                    onPressed: c.isDeleting.value
                        ? null
                        : () => c.confirmDelete(service),
                    style    : ElevatedButton.styleFrom(
                      backgroundColor       : _errorRed,
                      foregroundColor       : Colors.white,
                      disabledBackgroundColor: _errorRed.withOpacity(0.50),
                      disabledForegroundColor:
                          Colors.white.withOpacity(0.7),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding  : const EdgeInsets.symmetric(vertical: 13),
                      elevation: 2,
                    ),
                    child: c.isDeleting.value
                        ? const SizedBox(
                            width : 18,
                            height: 18,
                            child : CircularProgressIndicator(
                              color      : Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Text(
                            'Ya, Hapus',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize  : 14,
                            ),
                          ),
                  )),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}