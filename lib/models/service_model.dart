class ServiceModel {
  final int? id;
  final String name;
  final String description;
  final double unitPrice;
  final bool isActive;
  final String category; // 'COR CUT SCAN', 'REPAIR', 'SITE_SERVICE', 'WORKER_SKILL'

  ServiceModel({
    this.id,
    required this.name,
    required this.description,
    this.unitPrice = 0.0,
    this.isActive = true,
    required this.category,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['id'] as int?,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      unitPrice: (json['unit_price'] as num?)?.toDouble() ?? 0.0,
      isActive: json['is_active'] ?? true,
      category: json['category'] ?? 'COR CUT SCAN',
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'name': name,
      'description': description,
      'unit_price': unitPrice,
      'category': category,
    };
    if (id != null) map['id'] = id;
    // Removed is_active from toJson to prevent errors if column is missing
    return map;
  }
}
