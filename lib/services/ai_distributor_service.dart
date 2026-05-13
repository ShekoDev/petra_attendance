import '../models/employee_model.dart';
import '../models/site_model.dart';
import 'database_service.dart';

class AiDistributorService {
  final DatabaseService _dbService = DatabaseService();

  Future<List<Map<String, dynamic>>> autoDistributeEmployees({
    required DateTime date,
    required String shiftType,
  }) async {
    final dateStr = date.toIso8601String().split('T')[0];
    
    // 1. جلب البيانات (موظفين، مواقع، إجازات)
    final allEmployees = await _dbService.fetchEmployees();
    final sites = await _dbService.fetchSites();
    
    // جلب الإجازات لليوم ده (نفترض وجود دالة fetchVacations)
    // لتسهيل الكود، هنفترض إننا بنجيبهم من الـ DB مباشرة هنا
    final vacationsResponse = await _dbService.fetchVacationsForDate(dateStr);
    final List<int> onVacationIds = vacationsResponse.map((v) => v['employee_id'] as int).toList();

    // 2. تصفية الموظفين المتاحين فقط
    final availableEmployees = allEmployees.where((e) => 
      e.isActive && !onVacationIds.contains(e.id)
    ).toList();

    List<Map<String, dynamic>> distributions = [];

    // 3. إضافة الموظفين اللي في إجازة أولاً (عشان يظهروا في التقرير)
    for (var v in vacationsResponse) {
      distributions.add({
        'employee_id': v['employee_id'],
        'site_id': null, // ملوش موقع لأنه في إجازة
        'date': dateStr,
        'shift_type': shiftType,
        'status': v['type'] == 'International' ? 'InternationalVacation' : 'Vacation',
      });
    }

    // 4. توزيع المتاحين على المواقع
    List<Employee> drivers = availableEmployees.where((e) => e.isDriver).toList();
    List<Employee> masters = availableEmployees.where((e) => e.skillLevel.contains('معلم')).toList();
    List<Employee> helpers = availableEmployees.where((e) => !e.isDriver && !e.skillLevel.contains('معلم')).toList();

    for (var site in sites) {
      if (site.id == null) continue;
      
      // منطق البحث عن مهارة معينة بناءً على احتياج الموقع (Skill-Based Routing)
      // يمكن تطويره لاحقاً ليقرأ من جدول متطلبات المواقع
      int targetCount = site.workersCount ?? 4;
      int currentSiteCount = 0;

      // أ. تخصيص سائق
      if (drivers.isNotEmpty) {
        final d = drivers.removeAt(0);
        distributions.add(_buildEntry(d.id!, site.id!, dateStr, shiftType));
        currentSiteCount++;
      }

      // ب. تخصيص معلم
      if (masters.isNotEmpty) {
        final m = masters.removeAt(0);
        distributions.add(_buildEntry(m.id!, site.id!, dateStr, shiftType));
        currentSiteCount++;
      }

      // ج. تكملة العدد بالعمال
      while (currentSiteCount < targetCount && helpers.isNotEmpty) {
        final h = helpers.removeAt(0);
        distributions.add(_buildEntry(h.id!, site.id!, dateStr, shiftType));
        currentSiteCount++;
      }
    }

    // 5. أي موظف متبقي ولم يوزع (نعتبره إجازة محلية طوارئ)
    for (var rem in [...drivers, ...masters, ...helpers]) {
      distributions.add({
        'employee_id': rem.id,
        'site_id': null,
        'date': dateStr,
        'shift_type': shiftType,
        'status': 'Vacation',
      });
    }

    return distributions;
  }

  Map<String, dynamic> _buildEntry(int empId, int siteId, String date, String shift) {
    return {
      'employee_id': empId,
      'site_id': siteId,
      'date': date,
      'shift_type': shift,
      'status': 'Working',
    };
  }
}
