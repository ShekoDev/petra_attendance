import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/database_service.dart';
import '../../services/pdf_service.dart';
import '../../models/site_model.dart';
import '../../models/employee_model.dart';
import '../../core/theme/app_theme.dart';
import '../employees/employees_screen.dart';
import '../sites/sites_screen.dart';
import '../equipment/equipment_screen.dart';
import '../services/services_screen.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final DatabaseService _dbService = DatabaseService();
  final PdfService _pdfService = PdfService();
  
  DateTime _selectedDate = DateTime.now();
  String _selectedRole = "صباحي";
  
  bool _isAutoDistributing = false;
  bool _isLoadingData = true;
  
  List<ProjectSite> _sites = [];
  List<dynamic> _dailyDistributions = [];

  final TextEditingController _preparedByController = TextEditingController(text: "م. عبد الناصر");
  final TextEditingController _departureTimeController = TextEditingController(text: "4:40 AM");

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    if (!mounted) return;
    setState(() => _isLoadingData = true);
    
    try {
      final dateStr = _selectedDate.toIso8601String().split('T')[0];
      final results = await Future.wait([
        _dbService.fetchSites(),
        _dbService.fetchDailyDistribution(dateStr, _selectedRole),
      ]);

      if (mounted) {
        setState(() {
          _sites = results[0] as List<ProjectSite>;
          _dailyDistributions = results[1] as List<dynamic>;
          _isLoadingData = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingData = false);
        _showErrorSnackBar('خطأ في تحميل البيانات: $e');
      }
    }
  }

  Future<void> _smartDistribute() async {
    setState(() => _isAutoDistributing = true);
    try {
      await _dbService.autoAssignEmployees(
        date: _selectedDate,
        shiftType: _selectedRole,
      );
      _showSuccessSnackBar('تم التوزيع الذكي بنجاح ✅');
      await _loadAllData();
    } catch (e) {
      _showErrorSnackBar('فشل التوزيع الذكي: $e');
    } finally {
      if (mounted) setState(() => _isAutoDistributing = false);
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontFamily: 'Amiri')), 
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontFamily: 'Amiri')), 
        backgroundColor: AppTheme.darkGreen,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Petra - كشف التوزيع اليومي'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_rounded, color: AppTheme.petraGold), 
            onPressed: _generatePdfReport
          ),
          IconButton(
            icon: const Icon(Icons.calendar_month_rounded, color: AppTheme.petraGold), 
            onPressed: _selectDate
          ),
        ],
      ),
      drawer: _buildMainDrawer(context),
      body: _isLoadingData 
        ? const Center(child: CircularProgressIndicator(color: AppTheme.petraGold))
        : Column(
            children: [
              _buildDateHeader(),
              _buildControlPanel(),
              Expanded(child: _buildSitesGrid()),
            ],
          ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isAutoDistributing ? null : _smartDistribute,
        backgroundColor: AppTheme.petraGold,
        icon: _isAutoDistributing 
          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: AppTheme.darkGreen, strokeWidth: 2))
          : const Icon(Icons.auto_awesome, color: AppTheme.darkGreen),
        label: Text('توزيع ذكي', style: TextStyle(color: AppTheme.darkGreen, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildControlPanel() {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
        border: Border.all(color: AppTheme.petraGold.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _preparedByController, 
              decoration: InputDecoration(
                labelText: 'المسؤول المهندس',
                prefixIcon: Icon(Icons.person_pin_rounded, color: AppTheme.darkGreen),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              )
            )
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _departureTimeController, 
              decoration: InputDecoration(
                labelText: 'وقت التحرك',
                prefixIcon: Icon(Icons.access_time_filled_rounded, color: AppTheme.darkGreen),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              )
            )
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppTheme.darkGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButton<String>(
              value: _selectedRole,
              underline: const SizedBox(),
              items: ["صباحي", "مسائي"].map((e) => DropdownMenuItem(
                value: e, 
                child: Text(e, style: TextStyle(color: AppTheme.darkGreen, fontWeight: FontWeight.bold))
              )).toList(),
              onChanged: (val) { 
                if (val != null) { 
                  setState(() => _selectedRole = val);
                  _loadAllData(); 
                } 
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSitesGrid() {
    if (_sites.isEmpty) return const Center(child: Text('لا توجد مواقع مضافة'));

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: _sites.length,
      itemBuilder: (context, index) {
        final site = _sites[index];
        final siteDist = _dailyDistributions.where((d) => d['site_id'] == site.id && d['status'] == 'Working').toList();

        return Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.darkGreen,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.location_on, color: AppTheme.petraGold, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        site.siteName, 
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(8),
                  itemCount: siteDist.length,
                  separatorBuilder: (context, i) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final emp = siteDist[i]['employees'];
                    if (emp == null) return const SizedBox.shrink();
                    final bool isMaster = (emp['skill_level'] ?? '').contains('معلم');
                    final bool isDriver = emp['is_driver'] == true;

                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        isDriver ? Icons.drive_eta_rounded : Icons.person, 
                        size: 16, 
                        color: isMaster ? AppTheme.petraGold : AppTheme.darkGreen
                      ),
                      title: Text(
                        emp['name'] ?? '', 
                        style: TextStyle(
                          fontSize: 12, 
                          fontWeight: isMaster ? FontWeight.bold : FontWeight.normal,
                          color: isMaster ? Colors.black : AppTheme.darkGrey,
                        )
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.close, size: 14, color: Colors.red),
                        onPressed: () async {
                          await _dbService.removeEmployeeFromAssignment(siteDist[i]['id']);
                          _loadAllData();
                        },
                      ),
                    );
                  },
                ),
              ),
              TextButton.icon(
                onPressed: () => _showAssignDialog(site),
                icon: const Icon(Icons.add, size: 16, color: AppTheme.darkGreen),
                label: const Text('إضافة يدوي', style: TextStyle(color: AppTheme.darkGreen, fontSize: 11)),
              )
            ],
          ),
        );
      },
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context, 
      initialDate: _selectedDate, 
      firstDate: DateTime(2023), 
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.darkGreen,
              onPrimary: Colors.white,
              onSurface: AppTheme.darkGreen,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) { 
      setState(() => _selectedDate = picked); 
      _loadAllData(); 
    }
  }

  Future<void> _generatePdfReport() async {
    Map<int, List<Employee>> allAssignments = {};
    for (var site in _sites) {
      allAssignments[site.id!] = _dailyDistributions
          .where((d) => d['site_id'] == site.id && d['status'] == 'Working')
          .map((d) => Employee.fromJson(d['employees']))
          .toList();
    }
    allAssignments[-1] = _dailyDistributions.where((d) => d['status'] == 'Vacation').map((d) => Employee.fromJson(d['employees'])).toList();
    allAssignments[-2] = _dailyDistributions.where((d) => d['status'] == 'InternationalVacation').map((d) => Employee.fromJson(d['employees'])).toList();

    try {
      await _pdfService.generateAttendanceReport(
        date: _selectedDate,
        sites: _sites,
        siteAssignments: allAssignments,
        vacations: [],
        preparedBy: _preparedByController.text,
        departureTime: _departureTimeController.text,
        role: _selectedRole,
      );
    } catch (e) {
      _showErrorSnackBar('خطأ في استخراج PDF: $e');
    }
  }

  void _showAssignDialog(ProjectSite site) async {
    try {
      final employees = await _dbService.fetchEmployees();
      if (!mounted) return;
      showModalBottomSheet(
        context: context,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        builder: (context) => Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text('إضافة فني لموقع ${site.siteName}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const Divider(),
              Expanded(
                child: ListView.builder(
                  itemCount: employees.length,
                  itemBuilder: (context, i) => ListTile(
                    title: Text(employees[i].name),
                    subtitle: Text(employees[i].jobTitle),
                    onTap: () async {
                      try {
                        await _dbService.saveDistribution([{
                          'employee_id': employees[i].id,
                          'site_id': site.id,
                          'date': _selectedDate.toIso8601String().split('T')[0],
                          'shift_type': _selectedRole,
                          'status': 'Working'
                        }]);
                        Navigator.pop(context);
                        _loadAllData();
                      } catch (e) {
                        _showErrorSnackBar('فشل في التوزيع: $e');
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      _showErrorSnackBar('خطأ في جلب الموظفين: $e');
    }
  }

  Widget _buildDateHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: const BoxDecoration(
        color: AppTheme.darkGreen,
        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(24), bottomRight: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Text(
            _getFormattedDate(), 
            style: const TextStyle(color: AppTheme.petraGold, fontSize: 24, fontWeight: FontWeight.bold, fontFamily: 'Amiri')
          ),
          const Text('شركة بترا للخرسانة - Petra Smart Distribution', style: TextStyle(color: Colors.white70, fontSize: 13)),
        ],
      ),
    );
  }

  String _getFormattedDate() {
    final days = ['الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت'];
    return '${days[_selectedDate.weekday % 7]}، ${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}';
  }

  Widget _buildMainDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: AppTheme.proGrey,
      child: ListView(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: AppTheme.darkGreen),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.business_center, color: AppTheme.petraGold, size: 50),
                const SizedBox(height: 10),
                Text('Concrete Petra', style: GoogleFonts.cairo(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          _buildDrawerItem(Icons.assignment, 'كشف التوزيع اليومي', () => Navigator.pop(context)),
          _buildDrawerItem(Icons.people, 'قائمة الموظفين', () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const EmployeesScreen()))),
          _buildDrawerItem(Icons.location_city, 'مواقع العمل', () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const SitesScreen()))),
          _buildDrawerItem(Icons.handyman, 'إدارة المعدات', () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const EquipmentScreen()))),
          _buildDrawerItem(Icons.settings, 'الخدمات والإعدادات', () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ServicesScreen()))),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.darkGreen),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      onTap: onTap,
    );
  }
}
