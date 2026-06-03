// =============================================================================
// FILE : lib/features/auth/data/models/service_model.dart
// =============================================================================

class ServiceModel {
  final int? id;
  final String name;
  final String code;
  final String description;
  final double pricePerM3;
  final double minUsage;
  final double maxUsage;
  final bool isActive;

  const ServiceModel({
    this.id,
    required this.name,
    required this.code,
    required this.description,
    required this.pricePerM3,
    required this.minUsage,
    required this.maxUsage,
    required this.isActive,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    final priceRaw = json['price'] ?? json['price_per_m3'] ?? json['tariff'];
    final minRaw = json['min_usage'] ?? json['minUsage'] ?? json['min'];
    final maxRaw = json['max_usage'] ?? json['maxUsage'] ?? json['max'];

    return ServiceModel(
      id: _parseInt(json['id']),
      name: json['name']?.toString() ?? '',
      code: json['code']?.toString() ?? _fallbackCode(json['name']),
      description: json['description']?.toString() ?? '',
      pricePerM3: _parseDouble(priceRaw),
      minUsage: _parseDouble(minRaw),
      maxUsage: _parseDouble(maxRaw),
      isActive: json['is_active'] as bool? ??
          json['isActive'] as bool? ??
          json['active'] as bool? ??
          true,
    );
  }

  /// Payload UKL Soal No. 4 — POST/PATCH `/services`.
  Map<String, dynamic> toApiPayload() => {
        'name': name,
        'min_usage': minUsage.round(),
        'max_usage': maxUsage.round(),
        'price': pricePerM3.round(),
      };

  Map<String, dynamic> toJson() => {
        ...toApiPayload(),
        if (code.isNotEmpty) 'code': code,
        if (description.isNotEmpty) 'description': description,
        'is_active': isActive,
      };

  ServiceModel copyWith({
    int? id,
    String? name,
    String? code,
    String? description,
    double? pricePerM3,
    double? minUsage,
    double? maxUsage,
    bool? isActive,
  }) {
    return ServiceModel(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      description: description ?? this.description,
      pricePerM3: pricePerM3 ?? this.pricePerM3,
      minUsage: minUsage ?? this.minUsage,
      maxUsage: maxUsage ?? this.maxUsage,
      isActive: isActive ?? this.isActive,
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  static String _fallbackCode(dynamic name) {
    final text = name?.toString().trim() ?? '';
    if (text.isEmpty) return 'SRV';
    final parts = text.split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final buffer = StringBuffer();
    for (final part in parts) {
      if (part.isNotEmpty) buffer.write(part[0].toUpperCase());
    }
    final code = buffer.toString();
    return code.isEmpty ? 'SRV' : code;
  }

  @override
  String toString() =>
      'ServiceModel(id: $id, name: $name, price: $pricePerM3)';
}
