import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/employee_model.dart';
import '../models/site_model.dart';
import '../models/equipment_model.dart';
import '../models/service_model.dart';
import '../models/service_skill_model.dart';

class DatabaseService {
  final _supabase = Supabase.instance.client;

  // ==========================================
  // Employees
  // ==========================================

  Future<List<Employee>> fetchEmployees() async {
    try {
      final response = await _supabase
          .from('employees')
          .select()
          .order('name', ascending: true);
      return (response as List).map((e) => Employee.fromJson(e)).toList();
    } catch (e) {
      debugPrint('DatabaseService Error (fetchEmployees): $e');
      rethrow;
    }
  }

  Future<void> addEmployee(Employee emp) async {
    try {
      await _supabase.from('employees').insert(emp.toJson());
    } catch (e) {
      debugPrint('DatabaseService Error (addEmployee): $e');
      rethrow;
    }
  }

  Future<void> updateEmployee(Employee emp) async {
    if (emp.id == null) return;
    try {
      await _supabase.from('employees').update(emp.toJson()).eq('id', emp.id!);
    } catch (e) {
      debugPrint('DatabaseService Error (updateEmployee): $e');
      rethrow;
    }
  }

  Future<void> deleteEmployee(int id) async {
    try {
      await _supabase.from('employees').delete().eq('id', id);
    } catch (e) {
      debugPrint('DatabaseService Error (deleteEmployee): $e');
      rethrow;
    }
  }

  Future<String?> uploadEmployeeImage(Uint8List fileBytes, String fileName) async {
    try {
      await _supabase.storage.from('employee_images').uploadBinary(
            fileName,
            fileBytes,
            fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
          );
      return _supabase.storage.from('employee_images').getPublicUrl(fileName);
    } catch (e) {
      debugPrint('DatabaseService Error (uploadEmployeeImage): $e');
      rethrow;
    }
  }

  // ==========================================
  // Sites
  // ==========================================

  Future<List<ProjectSite>> fetchSites() async {
    try {
      final response = await _supabase.from('sites').select().order('id', ascending: false);
      return (response as List).map((data) => ProjectSite.fromJson(data)).toList();
    } catch (e) {
      debugPrint('DatabaseService Error (fetchSites): $e');
      rethrow;
    }
  }

  Future<void> addSite(ProjectSite site) async {
    try {
      await _supabase.from('sites').insert(site.toJson());
    } catch (e) {
      debugPrint('DatabaseService Error (addSite): $e');
      rethrow;
    }
  }

  Future<void> updateSite(ProjectSite site) async {
    if (site.id == null) return;
    try {
      await _supabase.from('sites').update(site.toJson()).eq('id', site.id!);
    } catch (e) {
      debugPrint('DatabaseService Error (updateSite): $e');
      rethrow;
    }
  }

  Future<String?> uploadSiteImage(Uint8List fileBytes, String fileName) async {
    try {
      await _supabase.storage.from('site-images').uploadBinary(
            fileName,
            fileBytes,
            fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
          );
      return _supabase.storage.from('site-images').getPublicUrl(fileName);
    } catch (e) {
      debugPrint('DatabaseService Error (uploadSiteImage): $e');
      rethrow;
    }
  }

  // ==========================================
  // Entity Resolution (Smart Lookup)
  // ==========================================

  Future<int> getOrCreateEmployee(String name, {String jobTitle = 'عامل'}) async {
    try {
      final existing = await _supabase.from('employees').select('id').ilike('name', '%$name%').maybeSingle();
      if (existing != null) return existing['id'] as int;
      final inserted = await _supabase.from('employees').insert({'name': name, 'job_title': jobTitle}).select('id').single();
      return inserted['id'] as int;
    } catch (e) {
      debugPrint('Error in getOrCreateEmployee: $e');
      rethrow;
    }
  }

  Future<int> getOrCreateSite(String siteName) async {
    try {
      final existing = await _supabase.from('sites').select('id').ilike('site_name', '%$siteName%').maybeSingle();
      if (existing != null) return existing['id'] as int;
      final inserted = await _supabase.from('sites').insert({'site_name': siteName}).select('id').single();
      return inserted['id'] as int;
    } catch (e) {
      debugPrint('Error in getOrCreateSite: $e');
      rethrow;
    }
  }

  // ==========================================
  // Smart Daily Distribution
  // ==========================================

  Future<void> saveDistribution(List<Map<String, dynamic>> data) async {
    try {
      await _supabase.from('daily_distribution').upsert(
        data,
        onConflict: 'employee_id, date, shift_type',
      );
    } catch (e) {
      debugPrint('DatabaseService Error (saveDistribution): $e');
      rethrow;
    }
  }

  Future<void> clearDistributionForDate(String date, String shift) async {
    try {
      await _supabase.from('daily_distribution').delete().eq('date', date).eq('shift_type', shift);
    } catch (e) {
      debugPrint('DatabaseService Error (clearDistribution): $e');
      rethrow;
    }
  }

  Future<List<dynamic>> fetchDailyDistribution(String date, String shift) async {
    try {
      final response = await _supabase
          .from('daily_distribution')
          .select('*, employees(*), sites(*)')
          .eq('date', date)
          .eq('shift_type', shift);
      return response as List;
    } catch (e) {
      debugPrint('DatabaseService Error (fetchDailyDistribution): $e');
      rethrow;
    }
  }

  Future<void> removeEmployeeFromAssignment(int assignmentId) async {
    try {
      await _supabase.from('daily_distribution').delete().eq('id', assignmentId);
    } catch (e) {
      debugPrint('DatabaseService Error (removeEmployeeFromAssignment): $e');
      rethrow;
    }
  }

  // ==========================================
  // Vacations
  // ==========================================

  Future<List<dynamic>> fetchVacationsForDate(String date) async {
    try {
      final response = await _supabase
          .from('vacations')
          .select('*, employees(*)')
          .lte('start_date', date)
          .gte('end_date', date);
      return response as List;
    } catch (e) {
      debugPrint('DatabaseService Error (fetchVacations): $e');
      rethrow;
    }
  }

  Future<List<dynamic>> fetchAllVacations() async {
    try {
      final response = await _supabase
          .from('vacations')
          .select('*, employees(*)')
          .order('end_date', ascending: true);
      return response as List;
    } catch (e) {
      debugPrint('DatabaseService Error (fetchAllVacations): $e');
      rethrow;
    }
  }

  Future<void> addVacation(int empId, DateTime start, DateTime end, String type) async {
    try {
      await _supabase.from('vacations').insert({
        'employee_id': empId,
        'start_date': start.toIso8601String().split('T')[0],
        'end_date': end.toIso8601String().split('T')[0],
        'type': type,
      });
    } catch (e) {
      debugPrint('DatabaseService Error (addVacation): $e');
      rethrow;
    }
  }

  Future<void> deleteVacation(int id) async {
    try {
      await _supabase.from('vacations').delete().eq('id', id);
    } catch (e) {
      debugPrint('DatabaseService Error (deleteVacation): $e');
      rethrow;
    }
  }

  // ==========================================
  // Smart AI Assignment Logic (Petra AI Engine)
  // ==========================================

  Future<void> autoAssignEmployees({required DateTime date, required String shiftType}) async {
    final dateStr = date.toIso8601String().split('T')[0];
    try {
      final employees = await fetchEmployees();
      final sites = await fetchSites();
      final vacations = await fetchVacationsForDate(dateStr);
      final List<int> onVacationIds = vacations.map((v) => v['employee_id'] as int).toList();

      final available = employees.where((e) => e.isActive && !onVacationIds.contains(e.id)).toList();
      await clearDistributionForDate(dateStr, shiftType);

      List<Map<String, dynamic>> finalDistribution = [];

      // Logic: Match Drivers to Sites (Buses)
      final drivers = available.where((e) => e.isDriver).toList();
      for (var driver in drivers) {
        if (sites.isEmpty) break;
        // Match by name or default to first site
        final matchingSite = sites.firstWhere(
          (s) => s.siteName.toLowerCase().contains(driver.name.split(' ')[0].toLowerCase()),
          orElse: () => sites.first,
        );
        finalDistribution.add({
          'employee_id': driver.id,
          'site_id': matchingSite.id,
          'date': dateStr,
          'shift_type': shiftType,
          'status': 'Working'
        });
        available.remove(driver);
      }

      // Logic: Match Specialists (Masters) to sites
      for (var site in sites) {
        if (site.id == null) continue;
        
        final specialists = available.where((e) {
          final isMaster = e.skillLevel.contains('معلم');
          if (!isMaster) return false;
          // Site-specific logic: Core sites need Core masters
          if (site.siteName.contains('كور') || site.siteName.contains('Core')) {
            return e.skillLevel.contains('كور') || e.skillLevel.contains('Core');
          }
          if (site.siteName.contains('قص') || site.siteName.contains('Cut')) {
            return e.skillLevel.contains('قص') || e.skillLevel.contains('Cut');
          }
          return true; // Any master for other sites
        }).toList();

        if (specialists.isNotEmpty) {
          final s = specialists.first;
          finalDistribution.add({
            'employee_id': s.id,
            'site_id': site.id,
            'date': dateStr,
            'shift_type': shiftType,
            'status': 'Working'
          });
          available.remove(s);
        }
      }

      // Logic: Engineers/Foremen to Sites (Engineers often lead sites)
      final leaders = available.where((e) => e.jobTitle.contains('مهندس') || e.jobTitle.contains('فورمان')).toList();
      for (var site in sites) {
        if (leaders.isEmpty) break;
        if (finalDistribution.any((d) => d['site_id'] == site.id && employees.firstWhere((emp) => emp.id == d['employee_id']).jobTitle.contains('مهندس'))) continue;
        
        final leader = leaders.removeAt(0);
        finalDistribution.add({
          'employee_id': leader.id,
          'site_id': site.id,
          'date': dateStr,
          'shift_type': shiftType,
          'status': 'Working'
        });
        available.remove(leader);
      }

      // Fill remaining slots
      for (var site in sites) {
        int currentCount = finalDistribution.where((d) => d['site_id'] == site.id).length;
        int target = site.workersCount ?? 4;
        while (currentCount < target && available.isNotEmpty) {
          final helper = available.removeAt(0);
          finalDistribution.add({
            'employee_id': helper.id,
            'site_id': site.id,
            'date': dateStr,
            'shift_type': shiftType,
            'status': 'Working'
          });
          currentCount++;
        }
      }

      if (finalDistribution.isNotEmpty) {
        await saveDistribution(finalDistribution);
      }
    } catch (e) {
      debugPrint('Error in Petra AI Engine: $e');
      rethrow;
    }
  }

  // ==========================================
  // Equipment & Services
  // ==========================================

  Future<List<Equipment>> fetchEquipment() async {
    try {
      final response = await _supabase.from('equipment').select().order('name');
      return (response as List).map((e) => Equipment.fromJson(e)).toList();
    } catch (e) {
      debugPrint('DatabaseService Error (fetchEquipment): $e');
      rethrow;
    }
  }

  Future<void> addEquipment(Equipment eq) async {
    try {
      await _supabase.from('equipment').insert(eq.toJson());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateEquipment(Equipment eq) async {
    if (eq.id == null) return;
    try {
      await _supabase.from('equipment').update(eq.toJson()).eq('id', eq.id!);
    } catch (e) {
      rethrow;
    }
  }

  Future<List<ServiceModel>> fetchServices() async {
    try {
      // Explicitly select columns that are known to exist to avoid PGRST204 errors
      final response = await _supabase
          .from('services')
          .select('id, name, description, category, unit_price') 
          .order('name');
      return (response as List).map((e) => ServiceModel.fromJson(e)).toList();
    } catch (e) {
      debugPrint('DatabaseService Error (fetchServices): $e');
      rethrow;
    }
  }

  Future<void> addService(ServiceModel service) async {
    try {
      await _supabase.from('services').insert(service.toJson());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateService(ServiceModel service) {
    if (service.id == null) return Future.value();
    try {
      return _supabase.from('services').update(service.toJson()).eq('id', service.id!);
    } catch (e) {
      rethrow;
    }
  }

  // ==========================================
  // Services & Skills (New Feature)
  // ==========================================

  Future<List<ServiceSkill>> fetchServiceSkills() async {
    try {
      final response = await _supabase.from('services_skills').select().order('name');
      return (response as List).map((e) => ServiceSkill.fromJson(e)).toList();
    } catch (e) {
      debugPrint('DatabaseService Error (fetchServiceSkills): $e');
      rethrow;
    }
  }

  Future<void> addServiceSkill(ServiceSkill skill) async {
    try {
      await _supabase.from('services_skills').insert(skill.toJson());
    } catch (e) {
      debugPrint('DatabaseService Error (addServiceSkill): $e');
      rethrow;
    }
  }

  Future<void> updateServiceSkill(ServiceSkill skill) async {
    if (skill.id == null) return;
    try {
      await _supabase.from('services_skills').update(skill.toJson()).eq('id', skill.id!);
    } catch (e) {
      debugPrint('DatabaseService Error (updateServiceSkill): $e');
      rethrow;
    }
  }

  Future<void> deleteServiceSkill(int id) async {
    try {
      await _supabase.from('services_skills').delete().eq('id', id);
    } catch (e) {
      debugPrint('DatabaseService Error (deleteServiceSkill): $e');
      rethrow;
    }
  }

  Future<List<ServiceSkill>> fetchEmployeeSkills(int employeeId) async {
    try {
      final response = await _supabase
          .from('employee_skills')
          .select('*, services_skills(*)')
          .eq('employee_id', employeeId);
      return (response as List).map((e) => ServiceSkill.fromJson(e['services_skills'])).toList();
    } catch (e) {
      debugPrint('DatabaseService Error (fetchEmployeeSkills): $e');
      rethrow;
    }
  }

  Future<void> assignSkillToEmployee(int employeeId, int skillId) async {
    try {
      await _supabase.from('employee_skills').upsert({
        'employee_id': employeeId,
        'skill_id': skillId,
      });
    } catch (e) {
      debugPrint('DatabaseService Error (assignSkillToEmployee): $e');
      rethrow;
    }
  }
}
