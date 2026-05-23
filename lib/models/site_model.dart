class ProjectSite {
  final int? id;
  final String siteName;
  final double? latitude;
  final double? longitude;
  final int? workersCount;
  final int? machinesCount;
  final int? carsCount;
  final String? serviceType;
  final int? requiredMasters;
  final int? requiredHelpers;
  final String? location; // Address string
  final String? imageUrl;

  ProjectSite({
    this.id,
    required this.siteName,
    this.latitude,
    this.longitude,
    this.workersCount,
    this.machinesCount,
    this.carsCount,
    this.serviceType,
    this.requiredMasters,
    this.requiredHelpers,
    this.location,
    this.imageUrl,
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
      serviceType: json['service_type'],
      requiredMasters: json['required_masters'],
      requiredHelpers: json['required_helpers'],
      location: json['location'],
      imageUrl: json['image_url'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'site_name': siteName,
      'latitude': latitude,
      'longitude': longitude,
      'workers_count': workersCount,
      'machines_count': machinesCount,
      'cars_count': carsCount,
      'service_type': serviceType,
      'required_masters': requiredMasters,
      'required_helpers': requiredHelpers,
      'location': location,
      'image_url': imageUrl,
    };
  }
}
