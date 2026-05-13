class Equipment {
  final int? id;
  final String name;
  final bool isWorking; // true = working, false = not working
  final int? siteId;

  Equipment({
    this.id,
    required this.name,
    this.isWorking = true,
    this.siteId,
  });

  factory Equipment.fromJson(Map<String, dynamic> json) {
    return Equipment(
      id: json['id'] as int?,
      name: json['name'] ?? '',
      isWorking: json['is_working'] ?? true,
      siteId: json['site_id'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'is_working': isWorking,
      'site_id': siteId,
    };
  }
}
