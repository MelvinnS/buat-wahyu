import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:ukl_pdam/features/auth/data/repositories/auth_repository.dart';
import 'package:ukl_pdam/features/auth/data/models/customer_model.dart';
import 'package:ukl_pdam/features/billing/data/models/bill_model.dart';

abstract final class _BillApiConfig {
  static const String baseUrl = 'https://learn.smktelkom-mlg.sch.id/pdam';
  /// Gambar dummy untuk upload bukti saat dev/web/emulator tanpa file lokal.
  static const String devProofPlaceholderUrl =
      'https://placeholder.co/600x400';
  static const String ownerToken = 'f3aa59abad381c61c9917dad25c2b23e90d5b436';
  static const String billsMePath = '/bills/me';
  static const String paymentsPath = '/payments';
  static const String billsPath = '/bills';
  static const String usagesPath = '/usages';
  static const String usagesMePath = '/usages/me';
  static const String customersPath = '/customers';
}

class _BillFetchAttempt {
  const _BillFetchAttempt({
    required this.path,
    this.query,
    this.filterResults = false,
  });

  final String path;
  final Map<String, String>? query;
  final bool filterResults;
}

class BillRepository {
  late final Dio _dio = _buildDio();

  Dio _buildDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: _BillApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'app-key': _BillApiConfig.ownerToken,
        },
      ),
    );

    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          logPrint: (obj) => print('[BILL DIO] $obj'),
        ),
      );
    }

    return dio;
  }

  /// Mengambil tagihan pelanggan login — prioritas `measurement_number` dari backend.
  Future<List<BillModel>> fetchMyBills({
    required String token,
    CustomerBillQuery? query,
    bool noCache = false,
  }) async {
    if (token.isEmpty) {
      throw const AuthException('Token tidak valid. Silakan login ulang.');
    }

    final q = query ?? const CustomerBillQuery();
    final headers = {'Authorization': 'Bearer $token'};
    final attempts = _buildCustomerFetchAttempts(q);
    DioException? lastError;

    for (final attempt in attempts) {
      try {
        final Map<String, String> queryParams = {
          if (attempt.query != null) ...attempt.query!,
          if (noCache) '_t': '${DateTime.now().millisecondsSinceEpoch}',
        };

        final response = await _dio.get(
          attempt.path,
          queryParameters: queryParams.isEmpty ? null : queryParams,
          options: Options(
            headers: {
              ...headers,
              if (noCache) 'Cache-Control': 'no-cache',
            },
          ),
        );
        var list = _parseBillList(response.data);
        if (list.isEmpty) continue;

        if (attempt.filterResults && q.hasFilters) {
          list = _filterBillsForCustomer(list, q);
          if (list.isEmpty) continue;
        }

        return _sortBillsNewestFirst(list);
      } on DioException catch (e) {
        lastError = e;
        final code = e.response?.statusCode ?? 0;
        if (code == 404 || code == 405) continue;
        if (code == 401) {
          throw const AuthException(
            'Sesi habis atau token tidak valid. Silakan login ulang.',
          );
        }
      }
    }

    if (lastError != null) {
      throw AuthException(_parseDioError(lastError));
    }
    return [];
  }

  List<_BillFetchAttempt> _buildCustomerFetchAttempts(CustomerBillQuery q) {
    // Soal UKL No. 9 — prioritas endpoint resmi tagihan pelanggan login.
    final attempts = <_BillFetchAttempt>[
      const _BillFetchAttempt(path: _BillApiConfig.billsMePath),
    ];

    final measurementSet = <String>{};
    for (final mn in q.measurementNumbers) {
      final trimmed = mn.trim();
      if (trimmed.isNotEmpty && trimmed != '-') {
        measurementSet.add(trimmed);
      }
    }

    for (final mn in measurementSet) {
      attempts.add(
        _BillFetchAttempt(
          path: _BillApiConfig.billsPath,
          query: {'measurement_number': mn},
        ),
      );
      attempts.add(
        _BillFetchAttempt(
          path: _BillApiConfig.usagesPath,
          query: {'measurement_number': mn},
        ),
      );
    }

    final customerNumber = q.customerNumber?.trim();
    if (customerNumber != null && customerNumber.isNotEmpty) {
      attempts.add(
        _BillFetchAttempt(
          path: _BillApiConfig.billsPath,
          query: {'customer_number': customerNumber},
        ),
      );
      attempts.add(
        _BillFetchAttempt(
          path: _BillApiConfig.usagesPath,
          query: {'customer_number': customerNumber},
        ),
      );
      if (!measurementSet.contains(customerNumber)) {
        attempts.add(
          _BillFetchAttempt(
            path: _BillApiConfig.billsPath,
            query: {'measurement_number': customerNumber},
          ),
        );
        attempts.add(
          _BillFetchAttempt(
            path: _BillApiConfig.usagesPath,
            query: {'measurement_number': customerNumber},
          ),
        );
      }
    }

    if (q.customerId != null && q.customerId! > 0) {
      final id = '${q.customerId}';
      attempts.add(
        _BillFetchAttempt(
          path: _BillApiConfig.billsPath,
          query: {'customer_id': id},
        ),
      );
      attempts.add(
        _BillFetchAttempt(
          path: _BillApiConfig.usagesPath,
          query: {'customer_id': id},
        ),
      );
    }

    attempts.add(
      const _BillFetchAttempt(
        path: _BillApiConfig.billsPath,
        filterResults: true,
      ),
    );
    attempts.add(
      const _BillFetchAttempt(
        path: _BillApiConfig.usagesPath,
        filterResults: true,
      ),
    );

    return attempts;
  }

  List<BillModel> _filterBillsForCustomer(
    List<BillModel> bills,
    CustomerBillQuery q,
  ) {
    final mnSet = q.measurementNumbers
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty && e != '-')
        .toSet();
    final cn = q.customerNumber?.trim();

    return bills.where((bill) {
      final billMn = bill.measurementNumber?.trim();
      if (billMn != null &&
          billMn.isNotEmpty &&
          (mnSet.contains(billMn) || (cn != null && cn == billMn))) {
        return true;
      }

      if (q.customerId != null &&
          q.customerId! > 0 &&
          bill.customerId == q.customerId) {
        return true;
      }

      if (cn != null &&
          cn.isNotEmpty &&
          bill.customerNumber != null &&
          bill.customerNumber == cn) {
        return true;
      }

      return false;
    }).toList();
  }

  /// Daftar semua tagihan (admin) — `GET /bills`.
  Future<List<BillModel>> fetchAllBills({required String token}) async {
    if (token.isEmpty) {
      throw const AuthException('Token tidak valid. Silakan login ulang.');
    }

    final headers = {'Authorization': 'Bearer $token'};
    try {
      final response = await _dio.get(
        _BillApiConfig.billsPath,
        options: Options(headers: headers),
      );
      return _sortBillsNewestFirst(_parseBillList(response.data));
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw const AuthException(
          'Sesi habis atau token tidak valid. Silakan login ulang.',
        );
      }
      throw AuthException(_parseDioError(e));
    }
  }

  /// Daftar pelanggan untuk dropdown form tagihan — `GET /customers`.
  Future<List<CustomerModel>> fetchCustomers({required String token}) async {
    if (token.isEmpty) {
      throw const AuthException('Token tidak valid. Silakan login ulang.');
    }

    final headers = {'Authorization': 'Bearer $token'};
    try {
      final response = await _dio.get(
        _BillApiConfig.customersPath,
        options: Options(headers: headers),
      );
      return _parseCustomerList(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw const AuthException(
          'Sesi habis atau token tidak valid. Silakan login ulang.',
        );
      }
      throw AuthException(_parseDioError(e));
    }
  }

  /// Membuat tagihan baru — `POST /bills`, fallback `POST /usages`.
  Future<BillModel> createBill({
    required String token,
    required CreateBillRequest request,
  }) async {
    if (token.isEmpty) {
      throw const AuthException('Token tidak valid. Silakan login ulang.');
    }

    final headers = {'Authorization': 'Bearer $token'};
    final body = request.toJson();
    DioException? lastError;

    for (final path in [_BillApiConfig.billsPath, _BillApiConfig.usagesPath]) {
      try {
        final response = await _dio.post(
          path,
          data: body,
          options: Options(headers: headers),
        );
        final code = response.statusCode ?? 0;
        if (code >= 200 && code < 300) {
          return _parseCreatedBill(response.data, request);
        }
      } on DioException catch (e) {
        lastError = e;
        final status = e.response?.statusCode ?? 0;
        if (status == 401) {
          throw const AuthException(
            'Sesi habis atau token tidak valid. Silakan login ulang.',
          );
        }
        if (status == 404 || status == 405) continue;
        throw AuthException(_parseDioError(e));
      }
    }

    if (lastError != null) {
      throw AuthException(_parseDioError(lastError));
    }
    throw const AuthException('Gagal membuat tagihan. Endpoint tidak tersedia.');
  }

  BillModel _parseCreatedBill(dynamic data, CreateBillRequest request) {
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      final dynamic raw = map['data'] ?? map['bill'] ?? map;
      if (raw is Map) {
        return BillModel.fromJson(Map<String, dynamic>.from(raw));
      }
    }
    return BillModel(
      id: 0,
      periodLabel: request.periodLabel ??
          BillPeriodParser.format(request.month, request.year),
      periodDate: DateTime(request.year, request.month),
      usageM3: request.usageValue,
      totalAmount: request.usageValue * BillTariffConfig.referenceTariffPerM3,
      status: CustomerBillStatus.unpaid,
      customerId: request.customerId,
    );
  }

  List<CustomerModel> _parseCustomerList(dynamic data) {
    if (data is List) {
      return data
          .whereType<Map>()
          .map((e) => CustomerModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      final dynamic raw =
          map['data'] ?? map['customers'] ?? map['items'] ?? map['results'];
      if (raw is List) {
        return raw
            .whereType<Map>()
            .map((e) => CustomerModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    }

    return [];
  }

  List<BillModel> _parseBillList(dynamic data) {
    if (data is List) {
      return data
          .whereType<Map>()
          .map((e) => BillModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      final dynamic raw = map['data'] ??
          map['bills'] ??
          map['usages'] ??
          map['usage'] ??
          map['items'] ??
          map['results'];
      if (raw is List) {
        return raw
            .whereType<Map>()
            .map((e) => BillModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
      if (raw is Map) {
        return [BillModel.fromJson(Map<String, dynamic>.from(raw))];
      }
    }

    return [];
  }

  List<BillModel> _sortBillsNewestFirst(List<BillModel> bills) {
    final sorted = List<BillModel>.from(bills);
    sorted.sort((a, b) {
      final ad = a.periodDate ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bd = b.periodDate ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bd.compareTo(ad);
    });
    return sorted;
  }

  /// Upload bukti transfer — multipart di mobile; JSON di web (tanpa file fisik).
  Future<BillModel> submitPaymentProof({
    required String token,
    required int billId,
    required String filePath,
    Uint8List? fileBytes,
    String? fileName,
  }) async {
    if (token.isEmpty) {
      throw const AuthException('Token tidak valid. Silakan login ulang.');
    }
    if (billId <= 0) {
      throw const AuthException('ID tagihan tidak valid.');
    }

    if (kIsWeb) {
      return _submitPaymentProofWeb(
        token: token,
        billId: billId,
      );
    }

    final name = fileName ?? _fileNameFromPath(filePath);

    // FIX TERGOKIL: Kita buat objek MultipartFile baru secara independen untuk tiap key.
    // Ini mencegah data hilang/kosong saat Dio mencoba membaca ulang satu objek yang sama.
    final formData = FormData.fromMap({
      'bill_id': billId,
      'proof': await _buildProofMultipart(filePath, name, fileBytes),
      'proof_image': await _buildProofMultipart(filePath, name, fileBytes),
      'payment_proof': await _buildProofMultipart(filePath, name, fileBytes),
      'proof_file': await _buildProofMultipart(filePath, name, fileBytes),
    });

    final headers = {'Authorization': 'Bearer $token'};
    DioException? lastError;

    // Soal UKL No. 7 — prioritas POST /payments.
    final paths = [
      _BillApiConfig.paymentsPath,
      '/payments/upload',
      '$_BillApiConfig.billsPath/$billId/pay',
      '$_BillApiConfig.billsPath/$billId/payment',
      '$_BillApiConfig.billsPath/$billId/upload-proof',
    ];

    for (final path in paths) {
      try {
        final response = await _dio.post(
          path,
          data: formData,
          options: Options(
            headers: headers,
            contentType: 'multipart/form-data',
          ),
        );
        final code = response.statusCode ?? 0;
        if (code >= 200 && code < 300) {
          return _parseSingleBillResponse(response.data, billId);
        }
      } on DioException catch (e) {
        lastError = e;
        final status = e.response?.statusCode ?? 0;
        if (status == 401) {
          throw const AuthException(
            'Sesi habis atau token tidak valid. Silakan login ulang.',
          );
        }
        if (status == 404 || status == 405) continue;
        throw AuthException(_parseDioError(e));
      }
    }

    if (lastError != null) {
      throw AuthException(_parseDioError(lastError));
    }
    throw const AuthException('Gagal mengunggah bukti pembayaran.');
  }

  /// Web: kirim status diproses via JSON (browser tidak mendukung multipart file lokal).
  Future<BillModel> _submitPaymentProofWeb({
    required String token,
    required int billId,
  }) async {
    final headers = {'Authorization': 'Bearer $token'};
    DioException? lastError;

    final payloads = <Map<String, dynamic>>[
      {
        'bill_id': billId,
        'proof_url': _BillApiConfig.devProofPlaceholderUrl,
      },
      {
        'bill_id': billId,
        'status': 'diproses',
        'payment_status': 'diproses',
      },
      {
        'status': 'diproses',
        'payment_status': 'diproses',
      },
      {'status': 'diproses'},
      {
        'status': 'processing',
        'payment_status': 'processing',
      },
    ];

    final attempts = <({String method, String path, Map<String, dynamic> data})>[];
    for (final body in payloads) {
      attempts.addAll([
        (
          method: 'POST',
          path: _BillApiConfig.paymentsPath,
          data: body,
        ),
        (
          method: 'POST',
          path: '$_BillApiConfig.billsPath/$billId/pay',
          data: body,
        ),
        (
          method: 'POST',
          path: '$_BillApiConfig.billsPath/$billId/payment',
          data: body,
        ),
        (
          method: 'POST',
          path: '$_BillApiConfig.billsPath/$billId/upload-proof',
          data: body,
        ),
        (
          method: 'PATCH',
          path: '$_BillApiConfig.billsPath/$billId',
          data: body,
        ),
        (
          method: 'PUT',
          path: '$_BillApiConfig.billsPath/$billId',
          data: body,
        ),
      ]);
    }

    for (final attempt in attempts) {
      try {
        final response = await _sendJsonBillRequest(
          method: attempt.method,
          path: attempt.path,
          data: attempt.data,
          headers: headers,
        );
        final code = response.statusCode ?? 0;
        if (code >= 200 && code < 300) {
          return _parseSingleBillResponse(response.data, billId);
        }
      } on DioException catch (e) {
        lastError = e;
        final status = e.response?.statusCode ?? 0;
        if (status == 401) {
          throw const AuthException(
            'Sesi habis atau token tidak valid. Silakan login ulang.',
          );
        }
        if (status == 404 || status == 405 || status == 422) continue;
        if (e.type == DioExceptionType.connectionError) continue;
        throw AuthException(_parseDioError(e));
      }
    }

    if (lastError != null) {
      throw AuthException(_parseDioError(lastError));
    }
    throw const AuthException(
      'Gagal mengonfirmasi pembayaran dari browser web.',
    );
  }

  Future<Response<dynamic>> _sendJsonBillRequest({
    required String method,
    required String path,
    required Map<String, dynamic> data,
    required Map<String, String> headers,
  }) async {
    final options = Options(
      headers: headers,
      contentType: Headers.jsonContentType,
    );

    switch (method) {
      case 'POST':
        return _dio.post(path, data: data, options: options);
      case 'PUT':
        return _dio.put(path, data: data, options: options);
      default:
        return _dio.patch(path, data: data, options: options);
    }
  }

  /// Setujui pembayaran → status Lunas.
  Future<BillModel> approvePayment({
    required String token,
    required int billId,
  }) async {
    return _reviewPayment(
      token: token,
      billId: billId,
      approve: true,
    );
  }

  /// Tolak pembayaran → status Belum Bayar.
  Future<BillModel> rejectPayment({
    required String token,
    required int billId,
  }) async {
    return _reviewPayment(
      token: token,
      billId: billId,
      approve: false,
    );
  }

  Future<BillModel> _reviewPayment({
    required String token,
    required int billId,
    required bool approve,
  }) async {
    if (token.isEmpty) {
      throw const AuthException('Token tidak valid. Silakan login ulang.');
    }

    final headers = {'Authorization': 'Bearer $token'};
    final body = approve
        ? {'status': 'paid', 'payment_status': 'paid'}
        : {'status': 'unpaid', 'payment_status': 'unpaid'};

    DioException? lastError;

    final attempts = <({String method, String path, Object? data})>[
      (
        method: 'POST',
        path: '$_BillApiConfig.billsPath/$billId/${approve ? 'approve' : 'reject'}',
        data: body,
      ),
      (
        method: 'PUT',
        path: '$_BillApiConfig.billsPath/$billId/${approve ? 'approve' : 'reject'}',
        data: body,
      ),
      (
        method: 'PATCH',
        path: '$_BillApiConfig.billsPath/$billId',
        data: body,
      ),
      (
        method: 'PUT',
        path: '$_BillApiConfig.billsPath/$billId',
        data: body,
      ),
    ];

    for (final attempt in attempts) {
      try {
        final Response<dynamic> response;
        switch (attempt.method) {
          case 'POST':
            response = await _dio.post(
              attempt.path,
              data: attempt.data,
              options: Options(headers: headers),
            );
          case 'PUT':
            response = await _dio.put(
              attempt.path,
              data: attempt.data,
              options: Options(headers: headers),
            );
          default:
            response = await _dio.patch(
              attempt.path,
              data: attempt.data,
              options: Options(headers: headers),
            );
        }
        final code = response.statusCode ?? 0;
        if (code >= 200 && code < 300) {
          return _parseSingleBillResponse(response.data, billId);
        }
      } on DioException catch (e) {
        lastError = e;
        final status = e.response?.statusCode ?? 0;
        if (status == 401) {
          throw const AuthException(
            'Sesi habis atau token tidak valid. Silakan login ulang.',
          );
        }
        if (status == 404 || status == 405) continue;
        throw AuthException(_parseDioError(e));
      }
    }

    if (lastError != null) {
      throw AuthException(_parseDioError(lastError));
    }
    throw AuthException(
      approve ? 'Gagal menyetujui pembayaran.' : 'Gagal menolak pembayaran.',
    );
  }

  Future<MultipartFile> _buildProofMultipart(
    String filePath,
    String filename,
    Uint8List? fileBytes,
  ) async {
    final safeName =
        filename.trim().isNotEmpty ? filename.trim() : 'bukti_transfer.jpg';

    if (fileBytes != null && fileBytes.isNotEmpty) {
      return MultipartFile.fromBytes(
        fileBytes,
        filename: safeName,
      );
    }

    final trimmedPath = filePath.trim();
    if (trimmedPath.isNotEmpty && !kIsWeb) {
      try {
        return await MultipartFile.fromFile(trimmedPath, filename: safeName);
      } catch (_) {
        if (!kDebugMode) rethrow;
        if (kDebugMode) {
          print(
            '[BILL DIO] File lokal tidak dapat dibaca, fallback dummy dev.',
          );
        }
      }
    }

    if (kDebugMode) {
      return _buildDevPlaceholderMultipart(safeName);
    }

    throw const AuthException('Bukti transfer belum dipilih.');
  }

  Future<MultipartFile> _buildDevPlaceholderMultipart(String filename) async {
    if (kDebugMode) {
      print(
        '[BILL DIO] Dev mode: unggah bukti dummy dari '
        '${_BillApiConfig.devProofPlaceholderUrl}',
      );
    }

    final response = await Dio().get<List<int>>(
      _BillApiConfig.devProofPlaceholderUrl,
      options: Options(responseType: ResponseType.bytes),
    );
    final bytes = response.data;
    if (bytes == null || bytes.isEmpty) {
      throw const AuthException('Gagal memuat gambar dummy pengembangan.');
    }

    final devName = filename.contains('.')
        ? filename
        : 'bukti_transfer_dev.jpg';

    return MultipartFile.fromBytes(
      bytes,
      filename: devName,
    );
  }

  BillModel _parseSingleBillResponse(dynamic data, int billId) {
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      final dynamic raw = map['data'] ?? map['bill'] ?? map;
      if (raw is Map) {
        return BillModel.fromJson(Map<String, dynamic>.from(raw));
      }
    }
    return BillModel(
      id: billId,
      periodLabel: 'Periode Tagihan',
      usageM3: 0,
      totalAmount: 0,
      status: CustomerBillStatus.processing,
    );
  }

  static String _fileNameFromPath(String filePath) {
    final normalized = filePath.replaceAll('\\', '/');
    final parts = normalized.split('/');
    return parts.isNotEmpty ? parts.last : 'bukti_transfer.jpg';
  }

  String _parseDioError(DioException e) {
    final data = e.response?.data;
    if (data is Map) {
      final msg = data['message'] ?? data['error'];
      if (msg != null) return msg.toString();
    }
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Koneksi timeout saat memuat tagihan.';
      case DioExceptionType.connectionError:
        if (kIsWeb) {
          return 'Tidak dapat terhubung ke server tagihan dari browser. '
              'Pastikan koneksi internet aktif dan API '
              '${_BillApiConfig.baseUrl} mengizinkan akses CORS.';
        }
        return 'Tidak dapat terhubung ke server tagihan.';
      default:
        return 'Gagal memuat data tagihan (HTTP ${e.response?.statusCode ?? '-'}).';
    }
  }
}