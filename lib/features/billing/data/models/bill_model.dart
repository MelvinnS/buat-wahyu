// =============================================================================
// FILE : lib/features/billing/data/models/bill_model.dart
// =============================================================================

enum CustomerBillStatus {
  unpaid,
  processing,
  paid,
  unknown,
}

/// Tarif acuan untuk perkiraan UI admin (sinkron rumus backend: usage × tarif).
abstract final class BillTariffConfig {
  /// Tarif per m³ — sama dengan kalkulasi backend (contoh: 80 m³ × 2500 = Rp 200.000).
  static const double referenceTariffPerM3 = 2500;
}

/// Payload untuk membuat tagihan baru (admin) — sesuai validasi API backend.
class CreateBillRequest {
  const CreateBillRequest({
    required this.measurementNumber,
    required this.usageValue,
    required this.month,
    required this.year,
    this.customerId,
    this.periodLabel,
  });

  /// Nomor meter / nomor pelanggan (string, wajib diisi).
  final String measurementNumber;

  /// Pemakaian air — key API: `usage_value` (minimal 0.01).
  final double usageValue;

  final int month;
  final int year;
  final int? customerId;
  final String? periodLabel;

  Map<String, dynamic> toJson() {
    final String period = periodLabel ?? BillPeriodParser.format(month, year);
    return {
      'measurement_number': measurementNumber,
      'usage_value': usageValue,
      if (customerId != null) 'customer_id': customerId,
      'month': month,
      'year': year,
      'period': period,
      'billing_period': period,
    };
  }
}

/// Parser teks periode Indonesia, mis. "Juni 2026".
abstract final class BillPeriodParser {
  static const Map<String, int> _monthNames = {
    'januari': 1,
    'februari': 2,
    'maret': 3,
    'april': 4,
    'mei': 5,
    'juni': 6,
    'juli': 7,
    'agustus': 8,
    'september': 9,
    'oktober': 10,
    'november': 11,
    'desember': 12,
  };

  static String format(int month, int year) {
    if (month >= 1 && month <= 12) {
      return '${BillModel._monthName(month)} $year';
    }
    return '$month/$year';
  }

  /// Mengembalikan null jika format tidak valid.
  static ({int month, int year})? parse(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;

    final slash = RegExp(r'^(\d{1,2})\s*/\s*(\d{4})$').firstMatch(trimmed);
    if (slash != null) {
      final month = int.tryParse(slash.group(1)!);
      final year = int.tryParse(slash.group(2)!);
      if (month != null && year != null && month >= 1 && month <= 12) {
        return (month: month, year: year);
      }
    }

    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length < 2) return null;

    final month = _monthNames[parts.first.toLowerCase()];
    final year = int.tryParse(parts.last);
    if (month == null || year == null) return null;
    return (month: month, year: year);
  }
}

/// Menentukan `measurement_number` untuk API (sama untuk POST admin & GET customer).
abstract final class BillCustomerIdentity {
  static String measurementNumber({
    required int id,
    String? meterNumber,
    String? customerNumber,
  }) {
    final meter = meterNumber?.trim() ?? '';
    if (meter.isNotEmpty && meter != '-') return meter;

    final number = customerNumber?.trim() ?? '';
    if (number.isNotEmpty && number != '-') return number;

    return id.toString();
  }
}

/// Identitas pelanggan untuk query tagihan (GET).
class CustomerBillQuery {
  const CustomerBillQuery({
    this.customerId,
    this.customerNumber,
    this.measurementNumbers = const [],
  });

  final int? customerId;
  final String? customerNumber;
  final List<String> measurementNumbers;

  bool get hasFilters =>
      (customerId != null && customerId! > 0) ||
      (customerNumber != null && customerNumber!.trim().isNotEmpty) ||
      measurementNumbers.isNotEmpty;
}

class BillModel {
  final int id;
  final String periodLabel;
  final DateTime? periodDate;
  final double usageM3;
  final double totalAmount;
  final CustomerBillStatus status;
  final String? dueDateLabel;
  final String? dueDateValue;
  final int? customerId;
  final String? customerName;
  final String? customerNumber;
  final String? measurementNumber;

  /// Tarif per m³ dari backend (untuk kalkulasi otomatis).
  final double? unitPrice;

  /// URL bukti transfer dari customer (relatif atau absolut).
  final String? paymentProofUrl;

  const BillModel({
    required this.id,
    required this.periodLabel,
    this.periodDate,
    required this.usageM3,
    required this.totalAmount,
    required this.status,
    this.dueDateLabel,
    this.dueDateValue,
    this.customerId,
    this.customerName,
    this.customerNumber,
    this.measurementNumber,
    this.unitPrice,
    this.paymentProofUrl,
  });

  bool get hasPaymentProof =>
      paymentProofUrl != null && paymentProofUrl!.trim().isNotEmpty;

  BillModel copyWith({
    int? id,
    String? periodLabel,
    DateTime? periodDate,
    double? usageM3,
    double? totalAmount,
    CustomerBillStatus? status,
    String? dueDateLabel,
    String? dueDateValue,
    int? customerId,
    String? customerName,
    String? customerNumber,
    String? measurementNumber,
    double? unitPrice,
    String? paymentProofUrl,
  }) {
    return BillModel(
      id: id ?? this.id,
      periodLabel: periodLabel ?? this.periodLabel,
      periodDate: periodDate ?? this.periodDate,
      usageM3: usageM3 ?? this.usageM3,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      dueDateLabel: dueDateLabel ?? this.dueDateLabel,
      dueDateValue: dueDateValue ?? this.dueDateValue,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerNumber: customerNumber ?? this.customerNumber,
      measurementNumber: measurementNumber ?? this.measurementNumber,
      unitPrice: unitPrice ?? this.unitPrice,
      paymentProofUrl: paymentProofUrl ?? this.paymentProofUrl,
    );
  }

  /// Menyusun URL absolut untuk gambar bukti dari backend.
  static String resolveProofUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return trimmed;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    if (trimmed.startsWith('/')) {
      return 'https://learn.smktelkom-mlg.sch.id/pdam$trimmed';
    }
    return 'https://learn.smktelkom-mlg.sch.id/pdam/$trimmed';
  }

  /// Total tampilan: `total_price`/`grand_total` dari API, atau `usage_value × tarif/m³`.
  double get displayTotal {
    if (totalAmount > 0) return totalAmount;
    return calculateTotalFromUsage(usageM3, unitPrice);
  }

  /// Kalkulasi manual saat backend tidak mengirim total tagihan.
  static double calculateTotalFromUsage(double usage, double? tariffPerM3) {
    final rate = tariffPerM3 ?? 0;
    if (usage >= 0.01 && rate > 0) return usage * rate;
    return 0;
  }

  factory BillModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> flat = _flattenBillJson(json);
    final usage = _parseUsage(flat);
    final unitPrice = _parseUnitPrice(flat);
    final apiTotal = _parseApiBillTotal(
      flat,
      usage: usage,
      unitPrice: unitPrice,
    );
    return BillModel(
      id: _parseId(flat),
      periodLabel: _parsePeriodLabel(flat),
      periodDate: _parsePeriodDate(flat),
      usageM3: usage,
      totalAmount: apiTotal,
      status: _parseStatus(flat),
      dueDateLabel: flat['due_date_label']?.toString(),
      dueDateValue: flat['due_date']?.toString() ??
          flat['due_at']?.toString() ??
          flat['payment_date']?.toString() ??
          flat['paid_at']?.toString(),
      customerId: _parseCustomerId(flat),
      customerName: _parseCustomerName(flat),
      customerNumber: _parseCustomerNumber(flat),
      measurementNumber: _parseMeasurementNumber(flat),
      unitPrice: unitPrice > 0 ? unitPrice : null,
      paymentProofUrl: _parsePaymentProofUrl(flat),
    );
  }

  static String? _parsePaymentProofUrl(Map<String, dynamic> json) {
    for (final key in [
      'payment_proof_url',
      'payment_proof',
      'proof_url',
      'proof_image',
      'proof_image_url',
      'bukti_transfer',
      'receipt_url',
      'image_url',
      'transfer_proof',
    ]) {
      final raw = json[key]?.toString();
      if (raw != null && raw.isNotEmpty && raw != '-') {
        return resolveProofUrl(raw);
      }
    }
    return null;
  }

  /// Gabungkan objek nested (bill, usage, customer) ke satu map datar.
  static Map<String, dynamic> _flattenBillJson(Map<String, dynamic> json) {
    final Map<String, dynamic> out = Map<String, dynamic>.from(json);

    for (final key in ['bill', 'billing', 'usage', 'data']) {
      final nested = json[key];
      if (nested is Map) {
        out.addAll(Map<String, dynamic>.from(nested));
      }
    }

    final customer = json['customer'];
    if (customer is Map) {
      final c = Map<String, dynamic>.from(customer);
      out.putIfAbsent('customer_id', () => c['id']);
      out.putIfAbsent('customer_name', () => c['name']);
      out.putIfAbsent('customer_number', () => c['customer_number']);
      out.putIfAbsent('meter_number', () => c['meter_number']);
      out.putIfAbsent('measurement_number', () => c['measurement_number']);
    }

    final service = json['service'];
    if (service is Map) {
      final s = Map<String, dynamic>.from(service);
      out.putIfAbsent('unit_price', () => s['unit_price'] ?? s['price']);
      out.putIfAbsent('tariff', () => s['tariff'] ?? s['tariff_rate']);
      out.putIfAbsent('price_per_m3', () => s['price_per_m3']);
    }

    return out;
  }

  static int _parseId(Map<String, dynamic> json) {
    final dynamic raw = json['id'] ?? json['bill_id'] ?? json['usage_id'];
    if (raw is int) return raw;
    return int.tryParse(raw?.toString() ?? '') ?? 0;
  }

  static String? _parseMeasurementNumber(Map<String, dynamic> json) {
    final direct = json['measurement_number']?.toString();
    if (direct != null && direct.isNotEmpty) return direct;
    final meter = json['meter_number']?.toString();
    if (meter != null && meter.isNotEmpty && meter != '-') return meter;
    return null;
  }

  static int? _parseCustomerId(Map<String, dynamic> json) {
    final direct = json['customer_id'];
    if (direct is int) return direct;
    if (direct != null) return int.tryParse(direct.toString());
    final nested = json['customer'];
    if (nested is Map) {
      final id = nested['id'];
      if (id is int) return id;
      return int.tryParse(id?.toString() ?? '');
    }
    return null;
  }

  static String? _parseCustomerName(Map<String, dynamic> json) {
    final direct = json['customer_name']?.toString();
    if (direct != null && direct.isNotEmpty) return direct;
    final nested = json['customer'];
    if (nested is Map) {
      final name = nested['name']?.toString();
      if (name != null && name.isNotEmpty) return name;
    }
    return null;
  }

  static String? _parseCustomerNumber(Map<String, dynamic> json) {
    final direct = json['customer_number']?.toString();
    if (direct != null && direct.isNotEmpty) return direct;
    final nested = json['customer'];
    if (nested is Map) {
      final number = nested['customer_number']?.toString();
      if (number != null && number.isNotEmpty) return number;
    }
    return null;
  }

  static String _parsePeriodLabel(Map<String, dynamic> json) {
    final direct = json['period']?.toString() ??
        json['billing_period']?.toString() ??
        json['periode']?.toString() ??
        json['period_name']?.toString();
    if (direct != null && direct.isNotEmpty) return direct;

    final billingMonth = json['billing_month'] ?? json['period_month'];
    final month = billingMonth ?? json['month'];
    final year = json['billing_year'] ?? json['period_year'] ?? json['year'];
    if (month != null && year != null) {
      return '${_monthName(month)} $year';
    }

    final created = json['created_at']?.toString();
    if (created != null) {
      final dt = DateTime.tryParse(created);
      if (dt != null) return '${_monthName(dt.month)} ${dt.year}';
    }

    return 'Periode Tagihan';
  }

  static DateTime? _parsePeriodDate(Map<String, dynamic> json) {
    final candidates = [
      json['period_date'],
      json['billing_date'],
      json['billing_at'],
      json['created_at'],
      json['updated_at'],
    ];
    for (final c in candidates) {
      if (c == null) continue;
      final dt = DateTime.tryParse(c.toString());
      if (dt != null) return dt;
    }

    final month = int.tryParse(
      (json['billing_month'] ?? json['period_month'] ?? json['month'])
          ?.toString() ??
          '',
    );
    final year = int.tryParse(
      (json['billing_year'] ?? json['period_year'] ?? json['year'])
          ?.toString() ??
          '',
    );
    if (month != null && year != null && month >= 1 && month <= 12) {
      return DateTime(year, month);
    }
    return null;
  }

  static double _parseUsage(Map<String, dynamic> json) {
    final dynamic raw = json['usage_value'] ??
        json['usage_amount'] ??
        json['water_usage_value'] ??
        (json['usage'] is num ? json['usage'] : null) ??
        json['usage_m3'] ??
        json['water_usage'] ??
        json['pemakaian'] ??
        json['consumption'];
    if (raw is num) return raw.toDouble();
    if (raw is String) {
      final cleaned = raw.replaceAll(RegExp(r'[^0-9.,]'), '');
      return double.tryParse(cleaned.replaceAll(',', '.')) ?? 0;
    }
    return 0;
  }

  static double? _toDouble(dynamic raw) {
    if (raw is num) return raw.toDouble();
    if (raw is String) {
      final cleaned = raw.replaceAll(RegExp(r'[^0-9.,]'), '');
      return double.tryParse(cleaned.replaceAll(',', '.'));
    }
    return null;
  }

  /// Tarif per m³ dari API — `price` dipakai sebagai total tagihan (lihat [_apiBillTotalFieldKeys]).
  static double _parseUnitPrice(Map<String, dynamic> json) {
    for (final key in [
      'unit_price',
      'price_per_m3',
      'tariff_rate',
      'tariff',
      'rate',
      'cost_per_m3',
      'harga_per_m3',
      'service_rate',
    ]) {
      final v = _pickTariffPerM3(json[key]);
      if (v != null) return v;
    }
    return 0;
  }

  /// Nilai yang masuk akal sebagai tarif per m³ (bukan total rupiah tagihan).
  static double? _pickTariffPerM3(dynamic raw) {
    final v = _toDouble(raw);
    if (v == null || v <= 0) return null;
    // Total tagihan biasanya > 50rb; tarif per m³ biasanya di bawah itu.
    if (v >= 50000) return null;
    return v;
  }

  /// Field JSON nominal tagihan resmi dari backend (Soal UKL: `price` = total).
  static const List<String> _apiBillTotalFieldKeys = [
    'price',
    'total_price',
    'grand_total',
    'total_bill',
    'total_amount',
    'bill_amount',
    'payment_amount',
    'final_amount',
    'nominal',
    'tagihan_total',
    'total_tagihan',
  ];

  /// Hanya membaca total resmi API (`total_price`, `grand_total`, ...).
  static double _parseApiBillTotal(
    Map<String, dynamic> json, {
    required double usage,
    required double unitPrice,
  }) {
    double? pickBillTotal(dynamic raw) {
      final v = _toDouble(raw);
      if (v == null || v <= 0) return null;

      if (usage >= 0.01 && (v - usage).abs() < 0.001) return null;

      if (unitPrice > 0 && (v - unitPrice).abs() < 0.001) return null;

      return v;
    }

    for (final key in _apiBillTotalFieldKeys) {
      final v = pickBillTotal(json[key]);
      if (v != null) return v;
    }

    return 0;
  }

  static CustomerBillStatus _parseStatus(Map<String, dynamic> json) {
    final candidates = [
      json['status'],
      json['payment_status'],
      json['bill_status'],
      json['state'],
    ];

    for (final c in candidates) {
      if (c == null) continue;
      final parsed = _parseStatusString(c.toString());
      if (parsed != CustomerBillStatus.unknown) return parsed;
    }

    if (json['is_paid'] == true || json['paid'] == true) {
      return CustomerBillStatus.paid;
    }
    if (json['paid'] == false) {
      if (json['has_payment_proof'] == true ||
          json['payment_proof_url'] != null ||
          json['proof_url'] != null) {
        return CustomerBillStatus.processing;
      }
      return CustomerBillStatus.unpaid;
    }
    if (json['is_verified'] == true && json['is_paid'] != true) {
      return CustomerBillStatus.processing;
    }

    return CustomerBillStatus.unpaid;
  }

  static CustomerBillStatus _parseStatusString(String raw) {
    final s = raw.toLowerCase().trim();
    if (s.isEmpty) return CustomerBillStatus.unknown;

    if (s.contains('lunas') ||
        s.contains('paid') ||
        s == 'success' ||
        s == 'completed' ||
        s == '1') {
      return CustomerBillStatus.paid;
    }
    if (s.contains('proses') ||
        s.contains('verif') ||
        s.contains('pending') ||
        s.contains('waiting') ||
        s.contains('review') ||
        s == '2') {
      return CustomerBillStatus.processing;
    }
    if (s.contains('belum') ||
        s.contains('unpaid') ||
        s.contains('outstanding') ||
        s == 'unpaid' ||
        s == '0') {
      return CustomerBillStatus.unpaid;
    }
    return CustomerBillStatus.unknown;
  }

  static String _monthName(dynamic month) {
    const names = [
      '',
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    final int m = month is int ? month : int.tryParse(month.toString()) ?? 0;
    if (m >= 1 && m <= 12) return names[m];
    return month.toString();
  }

  /// Nama bulan periode tagihan (contoh: Juni).
  String get monthLabel {
    final month = periodDate?.month;
    if (month != null && month >= 1 && month <= 12) {
      return _monthName(month);
    }
    final parts = periodLabel.trim().split(RegExp(r'\s+'));
    if (parts.isNotEmpty && parts.first.isNotEmpty) return parts.first;
    return '-';
  }

  /// Tahun periode tagihan (contoh: 2026).
  String get yearLabel {
    final year = periodDate?.year;
    if (year != null) return '$year';
    final parts = periodLabel.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) return parts.last;
    return '-';
  }

  /// Apakah tagihan belum lunas (`paid: false` dari API).
  bool get isUnpaidForPayment =>
      status == CustomerBillStatus.unpaid ||
      status == CustomerBillStatus.unknown;

  String get statusLabel {
    switch (status) {
      case CustomerBillStatus.unpaid:
        return 'Belum Bayar';
      case CustomerBillStatus.processing:
        return 'Diproses';
      case CustomerBillStatus.paid:
        return 'Lunas';
      case CustomerBillStatus.unknown:
        return 'Tidak Diketahui';
    }
  }
}
