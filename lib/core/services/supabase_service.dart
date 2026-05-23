import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/employee_model.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  final SupabaseClient client = Supabase.instance.client;

  // Generic Fetch
  Future<List<Map<String, dynamic>>> fetchAll(String table, {String orderColumn = 'id', bool ascending = false}) async {
    try {
      final response = await client.from(table).select().order(orderColumn, ascending: ascending);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('Supabase Fetch Error ($table): $e');
      rethrow;
    }
  }

  // Generic Upsert
  Future<void> upsert(String table, Map<String, dynamic> data) async {
    try {
      await client.from(table).upsert(data);
    } catch (e) {
      debugPrint('Supabase Upsert Error ($table): $e');
      rethrow;
    }
  }

  // Generic Update
  Future<void> update(String table, Map<String, dynamic> data, dynamic id) async {
    try {
      await client.from(table).update(data).eq('id', id);
    } catch (e) {
      debugPrint('Supabase Update Error ($table): $e');
      rethrow;
    }
  }

  // Generic Delete
  Future<void> delete(String table, dynamic id) async {
    try {
      await client.from(table).delete().eq('id', id);
    } catch (e) {
      debugPrint('Supabase Delete Error ($table): $e');
      rethrow;
    }
  }

  // Skills Management
  Future<List<Map<String, dynamic>>> getEmployeeSkills(int employeeId) async {
    try {
      final response = await client.from('employee_skills').select().eq('employee_id', employeeId);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('Error getEmployeeSkills: $e');
      return [];
    }
  }

  Future<void> saveEmployeeSkills(int employeeId, List<Map<String, dynamic>> skills) async {
    try {
      await client.from('employee_skills').delete().eq('employee_id', employeeId);
      final dataToInsert = skills.map((s) => {
        'employee_id': employeeId,
        'skill_name': s['skill_name'],
        'rating': s['rating'],
      }).toList();
      if (dataToInsert.isNotEmpty) {
        await client.from('employee_skills').insert(dataToInsert);
      }
    } catch (e) {
      debugPrint('Error saveEmployeeSkills: $e');
      rethrow;
    }
  }

  // Smart Matching Logic
  Future<List<Map<String, dynamic>>> getQualifiedEmployees(int siteId) async {
    try {
      final employeesData = await client.from('employees').select('*, skill_ratings:employee_skills(*)').eq('is_active', true);
      final employees = (employeesData as List).map((e) => Employee.fromJson(e)).toList();
      final siteData = await client.from('sites').select().eq('id', siteId).single();
      final siteName = (siteData['site_name'] as String).toLowerCase();
      
      List<Map<String, dynamic>> results = [];
      for (var emp in employees) {
        double score = 1.0; // Base score
        for (var skill in emp.skillRatings) {
          final skillName = (skill['skill_name'] as String).toLowerCase();
          final rating = (skill['rating'] as num).toDouble();
          if (siteName.contains(skillName.split(' ')[0])) {
            score += rating;
          }
        }
        results.add({'employee': emp, 'match_score': score});
      }
      results.sort((a, b) => (b['match_score'] as double).compareTo(a['match_score'] as double));
      return results;
    } catch (e) {
      debugPrint('Error getQualifiedEmployees: $e');
      return [];
    }
  }

  // Storage
  Future<String?> uploadFile(String bucket, String path, Uint8List bytes) async {
    try {
      await client.storage.from(bucket).uploadBinary(
        path,
        bytes,
        fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
      );
      return client.storage.from(bucket).getPublicUrl(path);
    } catch (e) {
      debugPrint('Supabase Upload Error: $e');
      return null;
    }
  }
}
