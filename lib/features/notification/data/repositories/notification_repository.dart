import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/admin_notification_model.dart';
import '../models/customer_notification_model.dart';

class NotificationRepository {
  // Ganti URL ini dengan Base URL API backend UKL lu
  static const String baseUrl = 'https://api-ukl-pdam-lu.com/api'; 

  /// Mengambil daftar notifikasi untuk ADMIN
  Future<List<AdminNotificationModel>> fetchAdminNotifications({required String token}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/admin/notifications'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = json.decode(response.body);
        final List<dynamic> data = body['data'] ?? [];
        return data.map((e) => AdminNotificationModel.fromMap(e)).toList();
      } else {
        throw Exception('Gagal mengambil data notifikasi admin');
      }
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  /// Mengambil daftar notifikasi untuk CUSTOMER
  Future<List<CustomerNotificationModel>> fetchCustomerNotifications({required String token}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/customer/notifications'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = json.decode(response.body);
        final List<dynamic> data = body['data'] ?? [];
        return data.map((e) => CustomerNotificationModel.fromMap(e)).toList();
      } else {
        throw Exception('Gagal mengambil data notifikasi customer');
      }
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  /// Menandai notifikasi sebagai "Sudah Dibaca" (Bisa dipakai Admin & Customer)
  Future<bool> markAsRead({required String token, required String notificationId}) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/notifications/$notificationId/read'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      
      return response.statusCode == 200;
    } catch (e) {
      return false; // Kalau gagal, biarkan saja UI tidak crash
    }
  }
}