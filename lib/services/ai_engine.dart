import 'package:flutter/foundation.dart';
import '../models/employee_model.dart';
import '../models/site_model.dart';
import '../models/service_skill_model.dart';
import 'database_service.dart';

class AiEngine {
  final DatabaseService _dbService = DatabaseService();

  Future<void> autoDistribute({required DateTime date, required String shiftType}) async {
    final dateStr = date.toIso8601String().split('T')[0];
    try {
      // 1. Fetch all data
      final allEmployees = await _dbService.fetchEmployees();
      final allSites = await _dbService.fetchSites();
      final vacations = await _dbService.fetchVacationsForDate(dateStr);
      final List<int> onVacationIds = vacations.map((v) => v['employee_id'] as int).toList();

      // 2. Filter available employees
      final List<Employee> available = allEmployees.where((e) => e.isActive && !onVacationIds.contains(e.id)).toList();
      
      // Clear previous distribution for this day/shift
      await _dbService.clearDistributionForDate(dateStr, shiftType);

      List<Map<String, dynamic>> finalDistribution = [];

      // 3. Skill-Based Assignment
      // Fetch skills for all available employees
      Map<int, List<ServiceSkill>> employeeSkillsMap = {};
      for (var emp in available) {
        if (emp.id != null) {
          employeeSkillsMap[emp.id!] = await _dbService.fetchEmployeeSkills(emp.id!);
        }
      }

      // Logic: Match Drivers first
      final drivers = available.where((e) => e.isDriver).toList();
      for (var driver in drivers) {
        if (allSites.isEmpty) break;
        // Simple matching logic: first available site or by some criteria
        final site = allSites.first; 
        finalDistribution.add(_buildEntry(driver.id!, site.id!, dateStr, shiftType));
        available.remove(driver);
      }

      // Logic: Match required skills for sites using scoring system
      for (var site in allSites) {
        if (site.id == null) continue;
        
        String requiredCategory = _inferCategoryFromSite(site.siteName);
        
        final matches = available.map((emp) => MapEntry(
          emp,
          _scoreEmployee(emp, employeeSkillsMap[emp.id] ?? [], requiredCategory)
        )).where((e) => e.value > 0)
          .toList();
        
        // Sort by best match score descending
        matches.sort((a, b) => b.value.compareTo(a.value));

        if (matches.isNotEmpty) {
          final bestMatch = matches.first.key;
          finalDistribution.add(_buildEntry(bestMatch.id!, site.id!, dateStr, shiftType));
          available.remove(bestMatch);
        }
      }

      // Fill remaining slots
      for (var site in allSites) {
        int currentCount = finalDistribution.where((d) => d['site_id'] == site.id).length;
        int target = site.workersCount ?? 4;
        while (currentCount < target && available.isNotEmpty) {
          final helper = available.removeAt(0);
          finalDistribution.add(_buildEntry(helper.id!, site.id!, dateStr, shiftType));
          currentCount++;
        }
      }

      if (finalDistribution.isNotEmpty) {
        await _dbService.saveDistribution(finalDistribution);
      }
    } catch (e) {
      debugPrint('AiEngine Error: $e');
      rethrow;
    }
  }

  String _inferCategoryFromSite(String siteName) {
    final name = siteName.toLowerCase();
    if (name.contains('قص') || name.contains('cut')) return 'قطع خرسانة';
    if (name.contains('حفر') || name.contains('drill') || 
        name.contains('كور') || name.contains('core')) return 'حفر';
    if (name.contains('لحام') || name.contains('weld')) return 'لحام';
    if (name.contains('سكان') || name.contains('scan')) return 'مسح';
    return 'عام';
  }

  int _scoreEmployee(Employee emp, List<ServiceSkill> skills, String requiredCategory) {
    int score = 0;
    // Category match is high priority
    if (skills.any((s) => s.category == requiredCategory)) score += 10;
    
    // Skill level adds weight
    if (emp.skillLevel.contains('معلم')) score += 5;
    if (emp.skillLevel.contains('مساعد')) score += 2;
    
    return score;
  }

  Map<String, dynamic> _buildEntry(int empId, int siteId, String date, String shift) {
    return {
      'employee_id': empId,
      'site_id': siteId,
      'date': date,
      'shift_type': shift,
      'status': 'Working'
    };
  }
}
