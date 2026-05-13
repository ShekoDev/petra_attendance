class ServiceModel {
  final int? id;
  final String name;
  final String description;
  final double unitPrice;
  final bool isActive;
  final String category; // 'COR CUT SCAN' or 'REPAIR'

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
    return {
      if (id != null) 'id': id,
      'name': name,
      'description': description,
      'unit_price': unitPrice,
      'is_active': isActive,
      'category': category,
    };
  }
}
