// =============================================================================
// FILE: lib/features/auth/presentation/controllers/customer_management_controller.dart
// Kelola Pelanggan (Admin) — GET/POST/PATCH/DELETE /customers
// =============================================================================

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ukl_pdam/features/auth/data/models/customer_model.dart';
import 'package:ukl_pdam/features/auth/data/repositories/auth_repository.dart';
import 'package:ukl_pdam/features/auth/data/repositories/customer_repository.dart';
import 'package:ukl_pdam/features/auth/presentation/controllers/auth_controller.dart';

class CustomerManagementController extends GetxController {
  CustomerManagementController({CustomerRepository? repository})
      : _repo = repository ?? CustomerRepository();

  final CustomerRepository _repo;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController usernameCtrl = TextEditingController();
  final TextEditingController passwordCtrl = TextEditingController();
  final TextEditingController phoneCtrl = TextEditingController();
  final TextEditingController addressCtrl = TextEditingController();
  final TextEditingController searchCtrl = TextEditingController();

  final RxList<CustomerModel> _allCustomers = <CustomerModel>[].obs;
  final RxList<CustomerModel> filteredCustomers = <CustomerModel>[].obs;

  final RxBool isLoading = true.obs;
  final RxBool isSaving = false.obs;
  final RxBool isDeleting = false.obs;
  final RxBool isEditMode = false.obs;
  final RxBool isPasswordVisible = false.obs;
  final Rxn<CustomerModel> editingCustomer = Rxn<CustomerModel>();

  int get totalCustomers => _allCustomers.length;

  String get _authToken {
    if (Get.isRegistered<AuthController>()) {
      final token = Get.find<AuthController>().token;
      if (token.isNotEmpty) return token;
    }
    return '';
  }

  @override
  void onInit() {
    super.onInit();
    fetchCustomers();
    searchCtrl.addListener(_applySearch);
  }

  @override
  void onClose() {
    nameCtrl.dispose();
    usernameCtrl.dispose();
    passwordCtrl.dispose();
    phoneCtrl.dispose();
    addressCtrl.dispose();
    searchCtrl.dispose();
    super.onClose();
  }

  Future<void> fetchCustomers() async {
    if (_authToken.isEmpty) {
      _showErrorSnack('Token admin tidak ditemukan. Silakan login ulang.');
      isLoading.value = false;
      return;
    }

    isLoading.value = true;
    try {
      final list = await _repo.fetchCustomers(token: _authToken);
      _allCustomers.assignAll(list);
      _applySearch();
    } on AuthException catch (e) {
      _showErrorSnack(e.message);
    } on DioException catch (e) {
      _showErrorSnack(CustomerRepository.mapError(e).message);
    } catch (e) {
      _showErrorSnack('Gagal memuat data pelanggan: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> onRefresh() async => fetchCustomers();

  void _applySearch() {
    final query = searchCtrl.text.trim().toLowerCase();
    if (query.isEmpty) {
      filteredCustomers.assignAll(_allCustomers);
      return;
    }

    filteredCustomers.assignAll(
      _allCustomers.where((c) {
        return c.name.toLowerCase().contains(query) ||
            c.phone.toLowerCase().contains(query) ||
            c.address.toLowerCase().contains(query) ||
            c.username.toLowerCase().contains(query) ||
            c.displayCustomerId.toLowerCase().contains(query);
      }).toList(),
    );
  }

  void openAddSheet() {
    isEditMode.value = false;
    editingCustomer.value = null;
    isPasswordVisible.value = false;
    _clearFormFields();
    _openFormSheet();
  }

  void openEditSheet(CustomerModel customer) {
    isEditMode.value = true;
    editingCustomer.value = customer;
    isPasswordVisible.value = false;

    nameCtrl.text = customer.name;
    usernameCtrl.text = customer.username;
    passwordCtrl.clear();
    phoneCtrl.text = customer.phone == '-' ? '' : customer.phone;
    addressCtrl.text = customer.address == '-' ? '' : customer.address;

    _openFormSheet();
  }

  void _clearFormFields() {
    formKey.currentState?.reset();
    nameCtrl.clear();
    usernameCtrl.clear();
    passwordCtrl.clear();
    phoneCtrl.clear();
    addressCtrl.clear();
  }

  void _openFormSheet() {
    Get.bottomSheet(
      const _CustomerFormSheet(),
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
    );
  }

  Map<String, dynamic> _buildPayload({required bool includePassword}) {
    final payload = <String, dynamic>{
      'name': nameCtrl.text.trim(),
      'phone': phoneCtrl.text.trim(),
      'address': addressCtrl.text.trim(),
      'username': usernameCtrl.text.trim(),
    };
    if (includePassword && passwordCtrl.text.isNotEmpty) {
      payload['password'] = passwordCtrl.text;
    }
    return payload;
  }

  Future<void> onSavePressed() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    if (_authToken.isEmpty) {
      _showErrorSnack('Token admin tidak ditemukan. Silakan login ulang.');
      return;
    }

    isSaving.value = true;
    try {
      if (isEditMode.value && editingCustomer.value != null) {
        final id = editingCustomer.value!.id;
        final payload = _buildPayload(
          includePassword: passwordCtrl.text.isNotEmpty,
        );
        await _repo.updateCustomer(
          token: _authToken,
          id: id,
          payload: payload,
        );
        _showSuccessSnack('Data pelanggan berhasil diperbarui');
      } else {
        final payload = _buildPayload(includePassword: true);
        if (!payload.containsKey('password')) {
          _showErrorSnack('Password wajib diisi untuk pelanggan baru.');
          return;
        }
        await _repo.createCustomer(token: _authToken, payload: payload);
        _showSuccessSnack('Pelanggan baru berhasil ditambahkan');
      }

      await fetchCustomers();
      Get.back();
    } on AuthException catch (e) {
      _showErrorSnack(e.message);
    } on DioException catch (e) {
      _showErrorSnack(CustomerRepository.mapError(e).message);
    } catch (e) {
      _showErrorSnack('Gagal menyimpan data pelanggan. Coba lagi.');
    } finally {
      isSaving.value = false;
    }
  }

  void onDeletePressed(CustomerModel customer) {
    Get.dialog(
      _DeleteConfirmDialog(customer: customer),
      barrierDismissible: true,
    );
  }

  Future<void> confirmDelete(CustomerModel customer) async {
    Get.back();

    if (_authToken.isEmpty) {
      _showErrorSnack('Token admin tidak ditemukan. Silakan login ulang.');
      return;
    }

    isDeleting.value = true;
    try {
      await _repo.deleteCustomer(token: _authToken, id: customer.id);
      await fetchCustomers();
      _showSuccessSnack('Pelanggan "${customer.name}" berhasil dihapus');
    } on AuthException catch (e) {
      _showErrorSnack(e.message);
    } on DioException catch (e) {
      _showErrorSnack(CustomerRepository.mapError(e).message);
    } catch (e) {
      _showErrorSnack('Gagal menghapus pelanggan. Coba lagi.');
    } finally {
      isDeleting.value = false;
    }
  }

  String? validateName(String? v) {
    if (v == null || v.trim().isEmpty) return 'Nama pelanggan wajib diisi';
    if (v.trim().length < 2) return 'Nama minimal 2 karakter';
    return null;
  }

  String? validateUsername(String? v) {
    if (v == null || v.trim().isEmpty) return 'Username wajib diisi';
    if (v.trim().length < 3) return 'Username minimal 3 karakter';
    return null;
  }

  String? validatePassword(String? v) {
    if (!isEditMode.value && (v == null || v.isEmpty)) {
      return 'Password wajib diisi';
    }
    if (v != null && v.isNotEmpty && v.length < 6) {
      return 'Password minimal 6 karakter';
    }
    return null;
  }

  String? validatePhone(String? v) {
    if (v == null || v.trim().isEmpty) return 'Nomor telepon wajib diisi';
    final digits = v.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < 9 || digits.length > 15) {
      return 'Nomor telepon tidak valid (9–15 digit)';
    }
    return null;
  }

  String? validateAddress(String? v) {
    if (v == null || v.trim().isEmpty) return 'Alamat wajib diisi';
    if (v.trim().length < 5) return 'Alamat minimal 5 karakter';
    return null;
  }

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
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
      messageText: const SizedBox.shrink(),
      backgroundColor: const Color(0xFF2E7D32),
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(14),
      borderRadius: 12,
      duration: const Duration(seconds: 3),
      isDismissible: true,
    );
  }

  void _showErrorSnack(String message) {
    Get.snackbar(
      'Terjadi Kesalahan',
      message,
      backgroundColor: const Color(0xFFC62828),
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(14),
      borderRadius: 12,
      duration: const Duration(seconds: 4),
      isDismissible: true,
    );
  }
}

// =============================================================================
// Bottom sheet form tambah / edit pelanggan
// =============================================================================

class _CustomerFormSheet extends StatelessWidget {
  const _CustomerFormSheet();

  static const Color _primary = Color(0xFF0D47A1);
  static const Color _bgField = Color(0xFFF4F7FA);
  static const Color _textDark = Color(0xFF1A2332);
  static const Color _textGray = Color(0xFF6B7A8D);
  static const Color _border = Color(0xFFE2E8F4);

  @override
  Widget build(BuildContext context) {
    final CustomerManagementController c =
        Get.find<CustomerManagementController>();

    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.55,
      maxChildSize: 0.95,
      builder: (_, ScrollController scrollCtrl) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 4),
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
                padding: const EdgeInsets.fromLTRB(20, 10, 12, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Obx(
                        () => Text(
                          c.isEditMode.value
                              ? 'Edit Pelanggan'
                              : 'Tambah Pelanggan Baru',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: _textDark,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        color: _textGray,
                        size: 22,
                      ),
                      onPressed: () => Get.back(),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Divider(color: _border, height: 20, thickness: 1),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                  child: Form(
                    key: c.formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('Nama Pelanggan'),
                        _field(
                          controller: c.nameCtrl,
                          hint: 'Nama lengkap pelanggan',
                          icon: Icons.person_outline_rounded,
                          validator: c.validateName,
                          capitalization: TextCapitalization.words,
                        ),
                        const SizedBox(height: 14),
                        _label('Username'),
                        _field(
                          controller: c.usernameCtrl,
                          hint: 'Username untuk login pelanggan',
                          icon: Icons.alternate_email_rounded,
                          validator: c.validateUsername,
                        ),
                        const SizedBox(height: 14),
                        Obx(
                          () => _label(
                            c.isEditMode.value
                                ? 'Password (kosongkan jika tidak diubah)'
                                : 'Password',
                          ),
                        ),
                        const SizedBox(height: 6),
                        Obx(
                          () => TextFormField(
                            controller: c.passwordCtrl,
                            obscureText: !c.isPasswordVisible.value,
                            validator: c.validatePassword,
                            decoration: InputDecoration(
                              hintText: c.isEditMode.value
                                  ? 'Opsional saat edit'
                                  : 'Minimal 6 karakter',
                              prefixIcon: const Icon(
                                Icons.lock_outline_rounded,
                                color: _textGray,
                                size: 20,
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  c.isPasswordVisible.value
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: _textGray,
                                  size: 20,
                                ),
                                onPressed: () => c.isPasswordVisible.value =
                                    !c.isPasswordVisible.value,
                              ),
                              filled: true,
                              fillColor: _bgField,
                              border: _borderShape(),
                              enabledBorder: _borderShape(),
                              focusedBorder: _borderShape(
                                color: _primary,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        _label('Nomor Telepon'),
                        _field(
                          controller: c.phoneCtrl,
                          hint: 'Contoh: 081234567890',
                          icon: Icons.phone_outlined,
                          validator: c.validatePhone,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 14),
                        _label('Alamat'),
                        _field(
                          controller: c.addressCtrl,
                          hint: 'Alamat lengkap pelanggan',
                          icon: Icons.location_on_outlined,
                          validator: c.validateAddress,
                          maxLines: 3,
                          capitalization: TextCapitalization.sentences,
                        ),
                        const SizedBox(height: 24),
                        Obx(
                          () => SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: c.isSaving.value
                                  ? null
                                  : c.onSavePressed,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _primary,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor:
                                    _primary.withOpacity(0.5),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 0,
                              ),
                              child: c.isSaving.value
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      c.isEditMode.value
                                          ? 'Simpan Perubahan'
                                          : 'Simpan Pelanggan',
                                      style: const TextStyle(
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
              ),
            ],
          ),
        );
      },
    );
  }

  static Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: _textDark,
          ),
        ),
      );

  static Widget _field({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    TextCapitalization capitalization = TextCapitalization.none,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      maxLines: maxLines,
      textCapitalization: capitalization,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: _textGray, size: 20),
        filled: true,
        fillColor: _bgField,
        border: _borderShape(),
        enabledBorder: _borderShape(),
        focusedBorder: _borderShape(color: _primary, width: 1.5),
      ),
    );
  }

  static OutlineInputBorder _borderShape({
    Color color = _border,
    double width = 1,
  }) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );
}

// =============================================================================
// Dialog konfirmasi hapus
// =============================================================================

class _DeleteConfirmDialog extends StatelessWidget {
  const _DeleteConfirmDialog({required this.customer});

  final CustomerModel customer;

  static const Color _primary = Color(0xFF0D47A1);
  static const Color _textDark = Color(0xFF1A2332);
  static const Color _textGray = Color(0xFF6B7A8D);
  static const Color _errorRed = Color(0xFFC62828);

  @override
  Widget build(BuildContext context) {
    final CustomerManagementController c =
        Get.find<CustomerManagementController>();

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: _errorRed.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.delete_outline_rounded,
                color: _errorRed,
                size: 32,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Hapus Pelanggan?',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: _textDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Pelanggan "${customer.name}" (ID: ${customer.displayCustomerId}) '
              'akan dihapus permanen dari sistem.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                color: _textGray,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _textGray,
                      side: const BorderSide(color: _border),
                      padding: const EdgeInsets.symmetric(vertical: 13),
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
                Expanded(
                  child: Obx(
                    () => ElevatedButton(
                      onPressed: c.isDeleting.value
                          ? null
                          : () => c.confirmDelete(customer),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _errorRed,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: c.isDeleting.value
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Ya, Hapus',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static const Color _border = Color(0xFFE2E8F4);
}
