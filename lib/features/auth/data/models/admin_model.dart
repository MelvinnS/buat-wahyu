// Model untuk Request (payload yang dikirim ke API)
class AdminRegisterRequest {
  final String username;
  final String password;
  final String name;
  final String phone;

  AdminRegisterRequest({
    required this.username,
    required this.password,
    required this.name,
    required this.phone,
  });

  // Ubah object dart menjadi Map JSON untuk dikirim ke API
  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'password': password,
      'name': name,
      'phone': phone,
    };
  }
}

// Model untuk Response (data yang diterima dari API)
class AdminRegisterResponse {
  final String status;
  final String message;
  final AdminData? data;

  AdminRegisterResponse({
    required this.status,
    required this.message,
    this.data,
  });

  // Ubah Map JSON dari API menjadi object dart
  factory AdminRegisterResponse.fromJson(Map<String, dynamic> json) {
    return AdminRegisterResponse(
      status: json['status'] ?? '',
      message: json['message'] ?? '',
      data: json['data'] != null ? AdminData.fromJson(json['data']) : null,
    );
  }
}

class AdminData {
  final int id;
  final String username;
  final String name;
  final String phone;

  AdminData({
    required this.id,
    required this.username,
    required this.name,
    required this.phone,
  });

  factory AdminData.fromJson(Map<String, dynamic> json) {
    return AdminData(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
    );
  }
}