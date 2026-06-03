import 'package:get/get.dart';
import '../../data/models/customer_notification_model.dart';
import '../../data/repositories/notification_repository.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

class CustomerNotificationController extends GetxController {
  final NotificationRepository _repository;

  CustomerNotificationController(this._repository);

  // Reactive State
  RxList<CustomerNotificationModel> notifications =
      <CustomerNotificationModel>[].obs;
  RxBool isLoading = false.obs;
  RxString errorMessage = ''.obs;

  // Getter
  int get unreadCount => notifications.where((n) => !n.isRead).length;

  @override
  void onInit() {
    super.onInit();
    fetchNotifications();
  }

  /// Fetch semua notifikasi customer dari repository
  Future<void> fetchNotifications() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final String token = Get.find<AuthController>().token;
      final List<CustomerNotificationModel> result =
          await _repository.fetchCustomerNotifications(token: token);

      notifications.clear();
      notifications.addAll(result);
    } catch (e) {
      errorMessage.value = 'Gagal memuat notifikasi: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  /// Tandai satu notifikasi sebagai sudah dibaca dengan Optimistic Update
  Future<void> markAsRead(String id) async {
    // Cari index item yang akan diubah
    final int index = notifications.indexWhere((n) => n.id == id);
    if (index == -1) return;

    // Simpan data asli untuk revert jika gagal
    final CustomerNotificationModel originalItem = notifications[index];

    // Jika sudah dibaca, tidak perlu melakukan apa-apa
    if (originalItem.isRead) return;

    // Optimistic Update: ubah isRead jadi true di lokal dulu
    notifications[index] = originalItem.copyWith(isRead: true);
    notifications.refresh();

    try {
      final String token = Get.find<AuthController>().token;
      final bool success =
          await _repository.markAsRead(token: token, notificationId: id);

      if (!success) {
        // Jika API mengembalikan false, revert ke data asli
        notifications[index] = originalItem;
        notifications.refresh();
        Get.snackbar(
          'Gagal',
          'Tidak dapat menandai notifikasi sebagai dibaca.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      // Jika terjadi error, revert ke data asli
      notifications[index] = originalItem;
      notifications.refresh();
      Get.snackbar(
        'Error',
        'Terjadi kesalahan: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Tandai semua notifikasi sebagai sudah dibaca secara paralel
  Future<void> markAllAsRead() async {
    // Ambil semua data unread beserta index-nya
    final List<MapEntry<int, CustomerNotificationModel>> unreadEntries =
        notifications
            .asMap()
            .entries
            .where((entry) => !entry.value.isRead)
            .toList();

    if (unreadEntries.isEmpty) return;

    // Simpan data asli untuk revert jika gagal
    final List<CustomerNotificationModel> originalItems =
        unreadEntries.map((e) => e.value).toList();

    // Ubah semua menjadi isRead = true di lokal secara reaktif
    for (final entry in unreadEntries) {
      notifications[entry.key] = entry.value.copyWith(isRead: true);
    }
    notifications.refresh();

    try {
      final String token = Get.find<AuthController>().token;

      // Hit API secara paralel untuk semua ID unread
      final List<Future<bool>> futures = unreadEntries
          .map(
            (entry) => _repository.markAsRead(
              token: token,
              notificationId: entry.value.id,
            ),
          )
          .toList();

      await Future.wait(futures);
    } catch (e) {
      // Jika terjadi error, revert semua ke data asli
      for (int i = 0; i < unreadEntries.length; i++) {
        notifications[unreadEntries[i].key] = originalItems[i];
      }
      notifications.refresh();
      Get.snackbar(
        'Error',
        'Gagal menandai semua notifikasi: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}