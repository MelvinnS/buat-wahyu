import 'dart:convert';

class CustomerNotificationModel {
  final String id;
  final String title;
  final String message;
  final DateTime createdAt;
  final bool isRead;
  final String? type;
  final int? referenceId;

  CustomerNotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
    this.isRead = false,
    this.type,
    this.referenceId,
  });

  /// Helper untuk menampilkan waktu di UI tanpa perlu import intl
  String get formattedDate {
    final now = DateTime.now();
    final diff = now.difference(createdAt);

    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit yang lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam yang lalu';
    if (diff.inDays < 7) return '${diff.inDays} hari yang lalu';

    // Format: DD/MM/YYYY
    final day = createdAt.day.toString().padLeft(2, '0');
    final month = createdAt.month.toString().padLeft(2, '0');
    final year = createdAt.year.toString();
    return '$day/$month/$year';
  }

  CustomerNotificationModel copyWith({
    String? id,
    String? title,
    String? message,
    DateTime? createdAt,
    bool? isRead,
    String? type,
    int? referenceId,
  }) {
    return CustomerNotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      type: type ?? this.type,
      referenceId: referenceId ?? this.referenceId,
    );
  }

  factory CustomerNotificationModel.fromMap(Map<String, dynamic> map) {
    return CustomerNotificationModel(
      id: map['id']?.toString() ?? '',
      title: map['title'] ?? '',
      message: map['message'] ?? '',
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'])
          : DateTime.now(),
      isRead: map['is_read'] == 1 || map['is_read'] == true,
      type: map['type']?.toString(),
      referenceId: map['reference_id'] != null
          ? int.tryParse(map['reference_id'].toString())
          : null,
    );
  }

  factory CustomerNotificationModel.fromJson(String source) =>
      CustomerNotificationModel.fromMap(json.decode(source));
}