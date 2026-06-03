// =============================================================================
// FILE : lib/features/auth/presentation/controllers/auth_controller.dart
// =============================================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ukl_pdam/features/auth/data/models/auth_model.dart';
import 'package:ukl_pdam/features/auth/data/repositories/auth_repository.dart' hide debugPrint;
import 'package:ukl_pdam/views/admin/admin_shell.dart';
import 'package:ukl_pdam/views/auth/login_page.dart';
import 'package:ukl_pdam/features/billing/presentation/controllers/customer_billing_controller.dart';
import 'package:ukl_pdam/views/customer/customer_shell.dart';

class AuthController extends GetxController {
  AuthController({AuthRepository? repository})
      : _repo = repository ?? AuthRepository();

  final AuthRepository _repo;

  final RxBool isLoading = false.obs;
  final RxBool isProfileLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString usernameFieldError = ''.obs;
  final RxString passwordFieldError = ''.obs;
  final Rxn<AuthUser> currentUser = Rxn<AuthUser>();

  bool get isLoggedIn => currentUser.value != null;
  String get role => currentUser.value?.role ?? '';
  String get token => currentUser.value?.token ?? '';

  String get displayName {
    final String name = currentUser.value?.name ?? '';
    if (name.isNotEmpty) return name;
    return role == UserRole.admin ? 'Admin PDAM' : 'Pelanggan';
  }

  String get displayPhone {
    final String phone = currentUser.value?.phone ?? '';
    return phone.isNotEmpty && phone != '-' ? phone : '-';
  }

  String get displayAddress {
    final String address = currentUser.value?.address ?? '';
    return address.isNotEmpty && address != '-' ? address : '-';
  }

  String get displayCustomerNumber {
    final String number = currentUser.value?.customerNumber ?? '';
    return number.isNotEmpty ? number : '-';
  }

  String displayIdLabel(String pageRole) {
    final user = currentUser.value;
    if (pageRole == UserRole.admin) {
      final int id = user?.id ?? 0;
      return id > 0 ? 'ID Pegawai: $id' : 'ID Pegawai: -';
    }
    final String customerNo = displayCustomerNumber;
    return customerNo != '-' ? 'ID Pelanggan: $customerNo' : 'ID Pelanggan: -';
  }

  // ─── REGISTER ADMIN (internal) ─────────────────────────────────────────────
  Future<void> registerAdmin({
    required String username,
    required String password,
    required String name,
    required String phone,
  }) async {
    if (username.isEmpty || password.isEmpty || name.isEmpty || phone.isEmpty) {
      errorMessage.value = 'Semua field wajib diisi!';
      return;
    }

    _clearErrors();
    isLoading.value = true;

    try {
      final bool success = await _repo.registerAdmin(
        username: username.trim(),
        password: password,
        name: name,
        phone: phone,
      );

      if (success) {
        Get.back();
        Get.snackbar(
          'Registrasi Sukses',
          'Akun Admin berhasil dibuat! Silakan login.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      } else {
        errorMessage.value = 'Registrasi gagal. Silakan coba lagi.';
      }
    } on AuthException catch (e) {
      errorMessage.value = e.message;
      _showErrorSnackbar(e.message);
    } catch (_) {
      const msg = 'Terjadi kesalahan tidak terduga saat registrasi.';
      errorMessage.value = msg;
      _showErrorSnackbar(msg);
    } finally {
      isLoading.value = false;
    }
  }

  // ─── REGISTER CUSTOMER (WARGA) ─────────────────────────────────────────────
  Future<bool> registerCustomer({
    required String name,
    required String email,
    required String customerNumber,
    required String password,
  }) async {
    _clearErrors();
    isLoading.value = true;

    try {
      final String successMessage = await _repo.registerCustomer(
        name: name,
        email: email,
        customerNumber: customerNumber,
        password: password,
      );
      _showSuccessSnackbar(successMessage);
      return true;
    } on AuthException catch (e) {
      _showErrorSnackbar(e.message);
      return false;
    } catch (_) {
      const msg = 'Terjadi kesalahan tidak terduga saat pendaftaran.';
      _showErrorSnackbar(msg);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ─── AMBIL PROFIL DARI API ─────────────────────────────────────────────────
  Future<void> refreshCurrentProfile() async {
    final AuthUser? user = currentUser.value;
    if (user == null || user.token.isEmpty) return;

    isProfileLoading.value = true;
    try {
      currentUser.value = await _repo.fetchCurrentProfile(user);
    } on AuthException catch (e) {
      debugPrint('[AuthController] Gagal memuat profil: ${e.message}');
    } catch (e) {
      debugPrint('[AuthController] Gagal memuat profil: $e');
    } finally {
      isProfileLoading.value = false;
    }
  }

  // ─── LOGIN + AUTO-ROUTING BY ROLE ──────────────────────────────────────────
  Future<void> login({
    required String username,
    required String password,
  }) async {
    _clearErrors();
    isLoading.value = true;

    try {
      final LoginResponse response = await _repo.login(
        username: username.trim(),
        password: password,
      );

      if (response.isSuccess && response.user != null) {
        currentUser.value = response.user;
        await refreshCurrentProfile();
        _navigateByRole(currentUser.value?.role ?? response.user!.role);
        return;
      }

      final String msg = response.message.isNotEmpty
          ? response.message
          : 'Login gagal. Periksa email dan password Anda.';
      _setLoginFailedState(
        banner: msg,
        usernameError: 'Periksa kembali email Anda',
        passwordError: 'Periksa kembali password Anda',
      );
      _showErrorSnackbar(msg);
    } on AuthException catch (e) {
      _setLoginFailedState(
        banner: e.message,
        usernameError: 'Tidak sesuai',
        passwordError: 'Tidak sesuai',
      );
      _showErrorSnackbar(e.message);
    } catch (_) {
      const msg = 'Terjadi kesalahan sistem. Coba lagi.';
      _setLoginFailedState(banner: msg);
      _showErrorSnackbar(msg);
    } finally {
      isLoading.value = false;
    }
  }

  void _navigateByRole(String rawRole) {
    final String userRole = rawRole.toLowerCase().trim();

    if (userRole == UserRole.admin) {
      Get.offAll(
        () => const AdminShell(),
        transition: Transition.fadeIn,
        duration: const Duration(milliseconds: 400),
      );
      return;
    }

    // FIX: Tambahkan parameter force: true karena controller ini di-put dengan permanent: true
    if (Get.isRegistered<CustomerBillingController>()) {
      Get.delete<CustomerBillingController>(force: true);
    }
    Get.put(CustomerBillingController(), permanent: true);

    Get.offAll(
      () => const CustomerShell(),
      transition: Transition.fadeIn,
      duration: const Duration(milliseconds: 400),
    );
  }

  Future<void> logout() async {
    currentUser.value = null;
    _clearErrors();
    
    // PERBAIKAN: Kosongkan isi list tagihan secara manual sebelum controller dihapus
    if (Get.isRegistered<CustomerBillingController>()) {
      final billingCtrl = Get.find<CustomerBillingController>();
      
      // Kosongkan list bills (sesuaikan dengan nama variabel RxList di controller kamu, biasanya 'bills')
      if (billingCtrl.bills != null) {
        billingCtrl.bills.clear();
      }
      
      // Jika ada variabel reaktif lain seperti total tagihan belum dibayar, reset ke 0
      // billingCtrl.unpaidBillsCount?.value = 0;

      // Baru hapus secara paksa dari memori
      Get.delete<CustomerBillingController>(force: true);
    }
    
    Get.offAll(() => const LoginPage());
  }

  void dismissError() => _clearErrors();

  void clearFieldError(String field) {
    if (field == 'username') usernameFieldError.value = '';
    if (field == 'password') passwordFieldError.value = '';
    if (usernameFieldError.isEmpty && passwordFieldError.isEmpty) {
      errorMessage.value = '';
    }
  }

  void _clearErrors() {
    errorMessage.value = '';
    usernameFieldError.value = '';
    passwordFieldError.value = '';
  }

  void _setLoginFailedState({
    required String banner,
    String usernameError = '',
    String passwordError = '',
  }) {
    errorMessage.value = banner;
    usernameFieldError.value = usernameError;
    passwordFieldError.value = passwordError;
  }

  void _showErrorSnackbar(String message) {
    Get.snackbar(
      'Gagal',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFFD32F2F),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 4),
      icon: const Icon(Icons.error_outline, color: Colors.white),
    );
  }

  void _showSuccessSnackbar(String message) {
    Get.snackbar(
      'Berhasil',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF2E7D32),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 3),
      icon: const Icon(Icons.check_circle_outline, color: Colors.white),
    );
  }
}