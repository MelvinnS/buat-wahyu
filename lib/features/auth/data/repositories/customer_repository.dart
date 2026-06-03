// =============================================================================
// FILE : lib/features/auth/data/repositories/customer_repository.dart
// CRUD pelanggan — Soal UKL No. 5
// =============================================================================

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:ukl_pdam/features/auth/data/models/customer_model.dart';
import 'package:ukl_pdam/features/auth/data/repositories/auth_repository.dart';

abstract final class _CustomerApiConfig {
  static const String baseUrl = 'https://learn.smktelkom-mlg.sch.id/pdam';
  static const String ownerToken =
      'f3aa59abad381c61c9917dad25c2b23e90d5b436';
  static const String customersPath = '/customers';
}

class CustomerRepository {
  late final Dio _dio = _buildDio();

  Dio _buildDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: _CustomerApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'app-key': _CustomerApiConfig.ownerToken,
        },
      ),
    );

    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          logPrint: (obj) => print('[CUSTOMER DIO] $obj'),
        ),
      );
    }

    return dio;
  }

  Map<String, String> _authHeaders(String token) => {
        if (token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

  Future<List<CustomerModel>> fetchCustomers({required String token}) async {
    final response = await _dio.get(
      _CustomerApiConfig.customersPath,
      options: Options(headers: _authHeaders(token)),
    );
    return _parseList(response.data);
  }

  Future<CustomerModel> createCustomer({
    required String token,
    required Map<String, dynamic> payload,
  }) async {
    final response = await _dio.post(
      _CustomerApiConfig.customersPath,
      data: payload,
      options: Options(headers: _authHeaders(token)),
    );
    return _parseSingle(response.data);
  }

  Future<CustomerModel> updateCustomer({
    required String token,
    required int id,
    required Map<String, dynamic> payload,
  }) async {
    final response = await _dio.patch(
      '${_CustomerApiConfig.customersPath}/$id',
      data: payload,
      options: Options(headers: _authHeaders(token)),
    );
    return _parseSingle(response.data);
  }

  Future<void> deleteCustomer({
    required String token,
    required int id,
  }) async {
    await _dio.delete(
      '${_CustomerApiConfig.customersPath}/$id',
      options: Options(headers: _authHeaders(token)),
    );
  }

  List<CustomerModel> _parseList(dynamic data) {
    final raw = _unwrapList(data);
    return raw
        .whereType<Map>()
        .map((e) => CustomerModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  CustomerModel _parseSingle(dynamic data) {
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      final dynamic raw = map['data'] ?? map['customer'] ?? map;
      if (raw is Map) {
        return CustomerModel.fromJson(Map<String, dynamic>.from(raw));
      }
    }
    throw AuthException('Format respons pelanggan tidak valid.');
  }

  List<dynamic> _unwrapList(dynamic data) {
    if (data is List) return data;
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      for (final key in ['data', 'customers', 'items', 'results']) {
        final value = map[key];
        if (value is List) return value;
      }
    }
    return const [];
  }

  static AuthException mapError(DioException e) {
    final status = e.response?.statusCode ?? 0;
    if (status == 401) {
      return const AuthException(
        'Sesi habis atau token tidak valid. Silakan login ulang.',
      );
    }
    final data = e.response?.data;
    if (data is Map) {
      final msg = data['message'] ?? data['error'];
      if (msg != null && msg.toString().trim().isNotEmpty) {
        return AuthException(msg.toString());
      }
    }
    if (e.type == DioExceptionType.connectionError) {
      return const AuthException('Tidak dapat terhubung ke server pelanggan.');
    }
    return AuthException(
      'Gagal memproses data pelanggan (HTTP ${status > 0 ? status : '-'}).',
    );
  }
}
