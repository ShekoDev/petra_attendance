class ServiceSkill {
  final int? id;
  final String name;
  final String category;
  final String skillLevelRequired;
  final String? description;

  ServiceSkill({
    this.id,
    required this.name,
    required this.category,
    this.skillLevelRequired = 'عامل',
    this.description,
  });

  factory ServiceSkill.fromJson(Map<String, dynamic> json) {
    return ServiceSkill(
      id: json['id'] as int?,
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      skillLevelRequired: json['skill_level_required'] ?? 'عامل',
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'category': category,
      'skill_level_required': skillLevelRequired,
      'description': description,
    };
  }
}
