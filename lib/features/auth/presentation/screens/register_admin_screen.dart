import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';

class RegisterAdminScreen extends StatelessWidget {
  RegisterAdminScreen({super.key});

  // Controller untuk masing-masing field input
  final TextEditingController usernameCtrl = TextEditingController();
  final TextEditingController passwordCtrl = TextEditingController();
  final TextEditingController nameCtrl     = TextEditingController();
  final TextEditingController phoneCtrl    = TextEditingController();

  // Inisialisasi GetX Controller
  final AuthController authController = Get.put(AuthController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register Admin')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Field Username
            TextField(
              controller: usernameCtrl,
              decoration: const InputDecoration(
                labelText: 'Username',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // Field Password
            TextField(
              controller: passwordCtrl,
              obscureText: true, // Sembunyikan karakter password
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // Field Name
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama Lengkap',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // Field Phone
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Nomor HP',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            // Tampilkan pesan error jika ada
            Obx(() {
              if (authController.errorMessage.isNotEmpty) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    authController.errorMessage.value,
                    style: const TextStyle(color: Colors.red),
                  ),
                );
              }
              return const SizedBox.shrink();
            }),

            // Tombol Register
            Obx(() {
              return SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: authController.isLoading.value
                      ? null // Disable tombol saat loading
                      : () {
                          authController.registerAdmin(
                            username: usernameCtrl.text.trim(),
                            password: passwordCtrl.text.trim(),
                            name: nameCtrl.text.trim(),
                            phone: phoneCtrl.text.trim(),
                          );
                        },
                  child: authController.isLoading.value
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Register Admin'),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}