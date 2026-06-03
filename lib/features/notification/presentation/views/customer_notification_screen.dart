import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/customer_notification_controller.dart';
import '../../data/models/customer_notification_model.dart';

class CustomerNotificationScreen
    extends GetView<CustomerNotificationController> {
  const CustomerNotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text(
          'Notifikasi',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
            fontSize: 18,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          TextButton(
            onPressed: () => controller.markAllAsRead(),
            child: const Text(
              'Tandai Semua Dibaca',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
      body: Obx(
        () => RefreshIndicator(
          onRefresh: () => controller.fetchNotifications(),
          child: _buildBody(context),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (controller.isLoading.value) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.notifications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_off_outlined,
              size: 80,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'Belum ada notifikasi baru',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade500,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: controller.notifications.length,
      itemBuilder: (context, index) {
        final CustomerNotificationModel item = controller.notifications[index];
        return _NotificationItem(
          item: item,
          onTap: () => controller.markAsRead(item.id),
        );
      },
    );
  }
}

class _NotificationItem extends StatelessWidget {
  final CustomerNotificationModel item;
  final VoidCallback onTap;

  const _NotificationItem({required this.item, required this.onTap});

  /// Handle nullable String? type dengan fallback ke default
  IconData _getIconByType(String? type) {
    switch (type) {
      case 'payment':
      case 'payment_verified':
        return Icons.receipt_long;
      case 'new_user':
        return Icons.person_add;
      case 'bill_issued':
        return Icons.description_outlined;
      default:
        return Icons.info_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        color: item.isRead ? Colors.white : const Color(0xFFF4F7FA),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Leading: CircleAvatar dengan icon dinamis (type nullable-safe)
            CircleAvatar(
              radius: 24,
              backgroundColor:
                  item.isRead ? Colors.grey.shade200 : Colors.blue.shade100,
              child: Icon(
                _getIconByType(item.type),
                color: item.isRead ? Colors.grey.shade500 : Colors.blue,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.message,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Gunakan formattedDate (String) bukan createdAt (DateTime)
                  Text(
                    item.formattedDate,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade400,
                    ),
                  ),
                ],
              ),
            ),

            // Trailing: dot merah jika unread
            if (!item.isRead)
              Padding(
                padding: const EdgeInsets.only(left: 8, top: 4),
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}