class Employee {
  final int? id;
  final String name;
  final String jobTitle;
  final String skillLevel;
  final bool isDriver;
  final bool isActive;
  final String? imageUrl;
  final bool hasSafetyCourse;
  final List<Map<String, dynamic>> skillRatings;

  Employee({
    this.id,
    required this.name,
    required this.jobTitle,
    required this.skillLevel,
    this.isDriver = false,
    this.isActive = true,
    this.imageUrl,
    this.hasSafetyCourse = false,
    this.skillRatings = const [],
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'] as int?,
      name: json['name'] ?? '',
      jobTitle: json['job_title'] ?? '',
      skillLevel: json['skill_level'] ?? '',
      isDriver: json['is_driver'] ?? false,
      isActive: json['is_active'] ?? true,
      imageUrl: json['image_url'],
      hasSafetyCourse: json['has_safety_course'] ?? false,
      skillRatings: json['skill_ratings'] != null
          ? List<Map<String, dynamic>>.from(json['skill_ratings'])
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'job_title': jobTitle,
      'skill_level': skillLevel,
      'is_driver': isDriver,
      'is_active': isActive,
      'image_url': imageUrl,
      'has_safety_course': hasSafetyCourse,
      'skill_ratings': skillRatings,
    };
  }
}
