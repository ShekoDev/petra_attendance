class ProjectSite {
  final int? id; // تغيير النوع من String لـ int عشان يطابق الـ bigint
  final String siteName;
  final double? latitude;
  final double? longitude;
  final int? workersCount;
  final int? machinesCount;
  final int? carsCount;

  ProjectSite({
    this.id,
    required this.siteName,
    this.latitude,
    this.longitude,
    this.workersCount,
    this.machinesCount,
    this.carsCount,
  });

  factory ProjectSite.fromJson(Map<String, dynamic> json) {
    return ProjectSite(
      id: json['id'] as int?,
      siteName: json['site_name'] ?? '',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      workersCount: json['workers_count'] as int?,
      machinesCount: json['machines_count'] as int?,
      carsCount: json['cars_count'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    // ركز هنا: شلنا الـ location_name لأنه مش موجود في جدول الـ SQL بتاعك
    return {
      'site_name': siteName,
      'latitude': latitude,
      'longitude': longitude,
      'workers_count': workersCount,
      'machines_count': machinesCount,
      'cars_count': carsCount,
    };
  }
}
