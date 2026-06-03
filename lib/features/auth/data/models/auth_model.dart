// =============================================================================
// FILE : lib/data/models/auth_model.dart
// =============================================================================

abstract final class UserRole {
  static const String admin = 'admin';
  static const String customer = 'customer';
}

class LoginRequest {
  final String username;
  final String password;

  const LoginRequest({
    required this.username,
    required this.password,
  });

  Map<String, dynamic> toJson() => {
        'username': username,
        'password': password,
      };
}

class AuthUser {
  final int id;
  final String username;
  final String name;
  final String phone;
  final String role;
  final String token;
  final String customerNumber;
  final String address;
  final String meterNumber;

  const AuthUser({
    required this.id,
    required this.username,
    required this.name,
    required this.phone,
    required this.role,
    required this.token,
    this.customerNumber = '',
    this.address = '',
    this.meterNumber = '',
  });

  factory AuthUser.fromJson(Map<String, dynamic> json, {required String role}) {
    final String token = json['token'] as String? ??
        json['access_token'] as String? ??
        json['admin_token'] as String? ??
        json['customer_token'] as String? ??
        '';

    final String serverRole = json['role'] as String? ?? role;

    return AuthUser(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      username: json['username']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      role: serverRole.toLowerCase(),
      token: token,
      customerNumber: json['customer_number']?.toString() ??
          json['customerNumber']?.toString() ??
          '',
      address: json['address']?.toString() ?? '',
      meterNumber: json['meter_number']?.toString() ??
          json['measurement_number']?.toString() ??
          '',
    );
  }

  @override
  String toString() =>
      'AuthUser(id: $id, username: $username, role: $role, customerNumber: $customerNumber)';

  AuthUser copyWith({
    int? id,
    String? username,
    String? name,
    String? phone,
    String? role,
    String? token,
    String? customerNumber,
    String? address,
    String? meterNumber,
  }) {
    return AuthUser(
      id: id ?? this.id,
      username: username ?? this.username,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      token: token ?? this.token,
      customerNumber: customerNumber ?? this.customerNumber,
      address: address ?? this.address,
      meterNumber: meterNumber ?? this.meterNumber,
    );
  }
}

class LoginResponse {
  final bool isSuccess;
  final String message;
  final AuthUser? user;

  const LoginResponse({
    required this.isSuccess,
    required this.message,
    this.user,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json, {required String role}) {
    final rawSuccess = json['success'] ?? json['status'];
    final bool hasToken = json['token'] != null ||
        json['access_token'] != null ||
        json['admin_token'] != null ||
        json['customer_token'] != null ||
        (json['data'] is Map &&
            ((json['data'] as Map)['token'] != null ||
                (json['data'] as Map)['access_token'] != null));

    final bool success = rawSuccess == true ||
        rawSuccess == 'success' ||
        rawSuccess == 1 ||
        rawSuccess == 'ok' ||
        hasToken;

    final String message = json['message'] as String? ?? '';
    AuthUser? user;

    if (success) {
      final Map<String, dynamic> userDataMap = (json['data'] is Map)
          ? Map<String, dynamic>.from(json['data'] as Map)
          : json;

      user = AuthUser.fromJson(
        userDataMap,
        role: role,
      );
    }

    return LoginResponse(
      isSuccess: success,
      message: message,
      user: user,
    );
  }

  factory LoginResponse.failure(String message) => LoginResponse(
        isSuccess: false,
        message: message,
        user: null,
      );
}
