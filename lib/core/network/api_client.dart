import 'package:dio/dio.dart';

class ApiClient {
  static const String baseUrl = 'https://learn.smktelkom-mlg.sch.id/pdam';
  
  // Simpan owner_token setelah login App Owner
  // Di aplikasi nyata, ini bisa diambil dari SharedPreferences
  static String ownerToken = 'f3aa59abad381c61c9917dad25c2b23e90d5b436'; // Isi ini setelah dapat token dari Register App Owner

  static Dio createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
          'app-key': ownerToken, // Header wajib untuk endpoint Admin
        },
      ),
    );
    return dio;
  }
}