class AppConstants {
  static const String supabaseUrl = 'https://qypzocxppahwbtpqkzni.supabase.co';
  static const String supabaseAnonKey = 'sb_publishable_3L9qJzgqXLHHbLHNudKs5g__GXxPgQC';
  
  // Table Names
  static const String tableEmployees = 'employees';
  static const String tableSites = 'sites';
  static const String tableAttendance = 'daily_distribution';
  static const String tableVacations = 'vacations';
  static const String tableServices = 'services';
  
  static const List<String> serviceCategories = [
    'Core Cutting',
    'Wall Sawing',
    'Wire Sawing',
    'Scanning',
    'Anchoring',
    'Repair & Injection',
  ];
  
  // Storage Buckets
  static const String bucketEmployeeImages = 'employee_images';
  static const String bucketSiteImages = 'site-images';
}
