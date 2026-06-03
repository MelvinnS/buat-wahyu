// =============================================================================
// FILE: lib/features/auth/data/models/customer_model.dart
//
// DESKRIPSI:
//   Model data untuk satu pelanggan PDAM.
//   Berisi field-field yang ditampilkan di UI CustomerManagementPage,
//   lengkap dengan factory constructor fromJson untuk parsing API response.
//
// CONTOH STRUKTUR JSON API YANG DIHARAPKAN:
// {
//   "id": 1,
//   "name": "Budi Santoso",
//   "username": "budisantoso",
//   "customer_number": "00123456789",
//   "phone": "+62 812-3456-7890",
//   "address": "Jl. Melati No. 10, RT 03/RW 05",
//   "service_package": "Kategori Rumah Tangga Tier 1",
//   "status": "aktif",
//   "meter_number": "MTR-2024-001",
//   "created_at": "2024-01-10T08:00:00.000Z",
//   "updated_at": "2024-06-15T10:30:00.000Z"
// }
// =============================================================================

class CustomerModel {
  // ---------------------------------------------------------------------------
  // FIELD-FIELD MODEL
  // ---------------------------------------------------------------------------

  /// ID unik pelanggan dari database (bisa int atau String tergantung API).
  final int id;

  /// Nama lengkap pelanggan — ditampilkan di kartu dan avatar inisial.
  final String name;

  /// Username untuk login pelanggan.
  final String username;

  /// Nomor pelanggan resmi PDAM — ditampilkan di kartu sebagai ID Pelanggan.
  /// Dipetakan dari field `customer_number` pada JSON.
  final String customerNumber;

  /// Nomor telepon pelanggan.
  final String phone;

  /// Alamat lengkap pelanggan.
  final String address;

  /// Nama paket layanan yang digunakan pelanggan,
  /// cth. "Kategori Rumah Tangga Tier 1".
  final String servicePackage;

  /// ID paket layanan pelanggan dari database.
  final int serviceId;

  /// Status akun pelanggan dalam format string dari API,
  /// cth. 'aktif', 'nonaktif', 'suspended'.
  final String status;

  /// Nomor meter fisik terpasang di lokasi pelanggan.
  final String meterNumber;

  /// Waktu data dibuat (dari field `created_at` API).
  final DateTime? createdAt;

  /// Waktu terakhir data diperbarui (dari field `updated_at` API).
  final DateTime? updatedAt;

  // ---------------------------------------------------------------------------
  // CONSTRUCTOR UTAMA
  // ---------------------------------------------------------------------------

  const CustomerModel({
    required this.id,
    required this.name,
    required this.username,
    required this.customerNumber,
    required this.phone,
    required this.address,
    required this.servicePackage,
    required this.serviceId,
    required this.status,
    required this.meterNumber,
    this.createdAt,
    this.updatedAt,
  });

  // ---------------------------------------------------------------------------
  // COMPUTED PROPERTY: isActive
  //
  // UI memanggil `customer.isActive` (bool) untuk menampilkan badge status.
  // Property ini mengkonversi string status dari API menjadi boolean.
  // ---------------------------------------------------------------------------

  /// Mengembalikan `true` jika status pelanggan adalah 'aktif'.
  /// UI menggunakan ini untuk menampilkan badge hijau "Aktif" atau oranye "Nonaktif".
  bool get isActive => status.toLowerCase() == 'aktif';

  /// ID pelanggan untuk tampilan list (prioritas id numerik dari API).
  String get displayCustomerId {
    if (id > 0) return id.toString();
    if (customerNumber.isNotEmpty && customerNumber != '-') {
      return customerNumber;
    }
    return '-';
  }

  // ---------------------------------------------------------------------------
  // FACTORY: fromJson
  //
  // Memetakan satu object JSON dari API response menjadi CustomerModel.
  // Menggunakan null-safety dan fallback kosong agar parsing tidak crash
  // meskipun ada field yang null atau tidak ada dari server.
  // ---------------------------------------------------------------------------

  /// Membuat instance [CustomerModel] dari satu Map JSON.
  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      // Tangani kemungkinan id berupa int atau String
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id'].toString()) ?? 0,

      name: json['name']?.toString() ?? '',

      username: json['username']?.toString() ?? '',

      // Coba field 'customer_number', fallback ke 'meter_number' jika kosong
      customerNumber: json['customer_number']?.toString() ??
          json['meter_number']?.toString() ??
          '-',

      phone: json['phone']?.toString() ?? '-',

      address: json['address']?.toString() ?? '-',

      // Coba beberapa kemungkinan nama field paket layanan dari API
      servicePackage: json['service_package']?.toString() ??
          json['layanan']?.toString() ??
          json['package']?.toString() ??
          '-',

      // Ambil service_id, jika null coba parsing dari map
      serviceId: json['service_id'] is int
          ? json['service_id'] as int
          : int.tryParse(json['service_id']?.toString() ?? '') ?? 0,

      // Normalisasi status: pastikan selalu lowercase untuk perbandingan
      status: json['status']?.toString().toLowerCase() ?? 'nonaktif',

      meterNumber: json['meter_number']?.toString() ?? '-',

      // Parse tanggal dengan aman, kembalikan null jika format salah
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,

      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }

  // ---------------------------------------------------------------------------
  // METHOD: toJson
  //
  // Mengkonversi model kembali ke Map untuk keperluan POST/PUT request ke API.
  // ---------------------------------------------------------------------------

  /// Mengkonversi [CustomerModel] menjadi Map JSON untuk dikirim ke API.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'username': username,
      'customer_number': customerNumber,
      'phone': phone,
      'address': address,
      'service_package': servicePackage,
      'service_id': serviceId,
      'status': status,
      'meter_number': meterNumber,
    };
  }

  // ---------------------------------------------------------------------------
  // METHOD: copyWith
  //
  // Membuat salinan model dengan beberapa field yang diubah.
  // Berguna untuk operasi update di controller tanpa mutasi langsung.
  // ---------------------------------------------------------------------------

  /// Membuat salinan baru [CustomerModel] dengan field tertentu diganti.
  CustomerModel copyWith({
    int? id,
    String? name,
    String? username,
    String? customerNumber,
    String? phone,
    String? address,
    String? servicePackage,
    int? serviceId,
    String? status,
    String? meterNumber,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CustomerModel(
      id: id ?? this.id,
      name: name ?? this.name,
      username: username ?? this.username,
      customerNumber: customerNumber ?? this.customerNumber,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      servicePackage: servicePackage ?? this.servicePackage,
      serviceId: serviceId ?? this.serviceId,
      status: status ?? this.status,
      meterNumber: meterNumber ?? this.meterNumber,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // ---------------------------------------------------------------------------
  // OVERRIDE: toString (untuk debugging)
  // ---------------------------------------------------------------------------

  @override
  String toString() {
    return 'CustomerModel(id: $id, name: $name, customerNumber: $customerNumber, '
        'status: $status, isActive: $isActive, serviceId: $serviceId)';
  }

  // ---------------------------------------------------------------------------
  // OVERRIDE: equality
  // ---------------------------------------------------------------------------

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CustomerModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}