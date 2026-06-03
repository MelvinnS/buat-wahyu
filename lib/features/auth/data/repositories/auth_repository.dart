// =============================================================================
// FILE : lib/data/repositories/auth_repository.dart
// =============================================================================

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../models/auth_model.dart';

abstract final class _ApiConfig {
  static const String baseUrl          = 'https://learn.smktelkom-mlg.sch.id/pdam';
  
  // 🔴 PASTIKAN TOKEN PANJANG ASLI LU DARI POSTMAN SUDAH BENER DI SINI!
  static const String ownerToken       = 'f3aa59abad381c61c9917dad25c2b23e90d5b436';

  // Endpoint API
  static const String loginPath            = '/auth';
  static const String adminRegisterPath    = '/admins';
  static const String customerRegisterPath = '/customers';
  static const String adminProfilePath     = '/admins/me';
  static const String customerProfilePath  = '/customers/me';

  /// ID paket layanan wajib saat daftar customer (integer).
  /// Ubah angka ini jika backend menolak (mis. "Service is not found").
  static const int customerRegisterServiceId = 1354;

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
}

class AuthRepository {
  late final Dio _dio = _buildDio();

  Dio _buildDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl       : _ApiConfig.baseUrl,
        connectTimeout: _ApiConfig.connectTimeout,
        receiveTimeout: _ApiConfig.receiveTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept'      : 'application/json',
          'app-key'     : _ApiConfig.ownerToken,
        },
      ),
    );

    assert(() {
      dio.interceptors.add(
        LogInterceptor(
          requestBody : true,
          responseBody: true,
          logPrint    : (obj) => debugPrint('[DIO] $obj'),
        ),
      );
      return true;
    }());

    return dio;
  }

  // ─── FUNGSI REGISTER ADMIN ─────────────────────────────────────────────────
  Future<bool> registerAdmin({
    required String username,
    required String password,
    required String name,
    required String phone,
  }) async {
    try {
      final response = await _dio.post(
        _ApiConfig.adminRegisterPath,
        data: {
          'username': username,
          'password': password,
          'name': name,
          'phone': phone,
        },
      );

      final rawStatus = response.data['status'];
      return rawStatus == 'success' || rawStatus == true || rawStatus == 'ok' || response.statusCode == 201;
    } on DioException catch (e) {
      final code = e.response?.statusCode ?? 0;
      if (code == 400 || code == 422) {
        throw AuthException('Username "$username" sudah terdaftar! Gunakan username lain.');
      }
      throw AuthException(_parseDioError(e));
    }
  }

  // ─── REGISTER CUSTOMER (WARGA) ─────────────────────────────────────────────
  Future<String> registerCustomer({
    required String name,
    required String email,
    required String customerNumber,
    required String password,
    String phone = '',
    String address = '-',
  }) async {
    try {
      final response = await _dio.post(
        _ApiConfig.customerRegisterPath,
        data: {
          'name': name.trim(),
          'username': email.trim(),
          'password': password,
          'customer_number': customerNumber.trim(),
          'phone': phone.trim().isEmpty ? '-' : phone.trim(),
          'address': address.trim().isEmpty ? '-' : address.trim(),
          'service_id': _ApiConfig.customerRegisterServiceId,
        },
      );

      final map = _toMap(response.data);
      final rawStatus = map['status'] ?? map['success'];
      final bool ok = rawStatus == 'success' ||
          rawStatus == true ||
          rawStatus == 'ok' ||
          response.statusCode == 200 ||
          response.statusCode == 201;

      if (ok) {
        return map['message']?.toString() ??
            'Pendaftaran Berhasil! Silakan Login.';
      }
      throw AuthException(
        map['message']?.toString() ?? 'Registrasi gagal. Silakan coba lagi.',
      );
    } on DioException catch (e) {
      throw AuthException(_parseDioError(e));
    }
  }

  // ─── PROFIL USER LOGIN (Bearer token) ──────────────────────────────────────
  /// Mengambil profil lengkap user yang sedang login.
  /// Customer: GET /customers/me | Admin: GET /admins/me
  Future<AuthUser> fetchCurrentProfile(AuthUser baseUser) async {
    if (baseUser.token.isEmpty) {
      throw const AuthException('Token login tidak ditemukan.');
    }

    final String path = baseUser.role == UserRole.admin
        ? _ApiConfig.adminProfilePath
        : _ApiConfig.customerProfilePath;

    try {
      final response = await _dio.get(
        path,
        options: Options(
          headers: {'Authorization': 'Bearer ${baseUser.token}'},
        ),
      );

      final map = _toMap(response.data);
      final Map<String, dynamic> profileMap = map['data'] is Map
          ? Map<String, dynamic>.from(map['data'] as Map)
          : map;

      return baseUser.copyWith(
        id: profileMap['id'] is int
            ? profileMap['id'] as int
            : int.tryParse(profileMap['id']?.toString() ?? '') ?? baseUser.id,
        username: profileMap['username']?.toString() ?? baseUser.username,
        name: profileMap['name']?.toString() ?? baseUser.name,
        phone: profileMap['phone']?.toString() ?? baseUser.phone,
        role: (profileMap['role']?.toString() ?? baseUser.role).toLowerCase(),
        customerNumber: profileMap['customer_number']?.toString() ??
            baseUser.customerNumber,
        address: profileMap['address']?.toString() ?? baseUser.address,
        meterNumber: profileMap['meter_number']?.toString() ??
            profileMap['measurement_number']?.toString() ??
            baseUser.meterNumber,
        token: baseUser.token,
      );
    } on DioException catch (e) {
      throw AuthException(_parseDioError(e));
    }
  }

  // ─── LOGIN ─────────────────────────────────────────────────────────────────
  Future<LoginResponse> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        _ApiConfig.loginPath,
        data: LoginRequest(username: username, password: password).toJson(),
      );

      final map = _toMap(response.data);
      final String serverRole = _resolveRole(map);

      return LoginResponse.fromJson(map, role: serverRole);
    } on DioException catch (e) {
      final code = e.response?.statusCode ?? 0;
      final backendMsg = _messageFromBody(e.response?.data);
      if (code == 401 || code == 404 || code == 400 || code == 422) {
        throw AuthException(
          backendMsg ??
              'Email/username tidak ditemukan atau password salah.',
        );
      }
      throw AuthException(_parseDioError(e));
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Terjadi kesalahan parsing data login.');
    }
  }

  Map<String, dynamic> _toMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    throw AuthException('Format respons tidak dikenali.');
  }

  String _resolveRole(Map<String, dynamic> json) {
    final dynamic rootRole = json['role'];
    if (rootRole != null && rootRole.toString().isNotEmpty) {
      return rootRole.toString().toLowerCase();
    }
    final dynamic data = json['data'];
    if (data is Map) {
      final dynamic nestedRole = data['role'];
      if (nestedRole != null && nestedRole.toString().isNotEmpty) {
        return nestedRole.toString().toLowerCase();
      }
    }
    return UserRole.customer;
  }

  String? _messageFromBody(dynamic data) {
    if (data is Map) {
      final msg = data['message'] ?? data['error'] ?? data['msg'];
      if (msg != null && msg.toString().isNotEmpty) {
        return msg.toString();
      }
    }
    if (data is String && data.isNotEmpty) return data;
    return null;
  }

  String _parseDioError(DioException e) {
    final backendMsg = _messageFromBody(e.response?.data);
    if (backendMsg != null && backendMsg.isNotEmpty) return backendMsg;

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Koneksi timeout. Periksa internet Anda.';
      case DioExceptionType.connectionError:
        return 'Tidak dapat terhubung ke server.';
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode ?? 0;
        return 'Terjadi kesalahan server (HTTP $code).';
      default:
        return 'Terjadi kesalahan jaringan tidak terduga.';
    }
  }
}

class AuthException implements Exception {
  final String message;
  const AuthException(this.message);
  @override
  String toString() => message;
}

void debugPrint(String message) {
  print(message);
}