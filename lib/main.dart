// =============================================================================
// FILE : lib/main.dart
// UPDATE INI juga — hubungkan AppTheme dan LoginPage ke root aplikasi.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:intl/date_symbol_data_local.dart';

import 'utils/theme/app_theme.dart';

import 'views/auth/login_page.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();


  // Fix: Locale data has not been initialized
  // Locale yang dipakai di project: 'id_ID'
  await initializeDateFormatting('id_ID', null);
  runApp(const PdamApp());
}



class PdamApp extends StatelessWidget {
  const PdamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'PDAM Water Utility',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const LoginPage(),
    );
  }
}