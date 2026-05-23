import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/supabase_service.dart';
import '../../models/employee_model.dart';
import '../../models/site_model.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/site_provider.dart';
import '../../services/ai_engine.dart';
import '../../services/report_service.dart';
import '../../services/database_service.dart';
import '../employees/employees_screen.dart';
import '../sites/sites_screen.dart';
import '../services/services_screen.dart';
import '../equipment/equipment_screen.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  final TextEditingController _preparedByController = TextEditingController();
  final TextEditingController _departureTimeController = TextEditingController(text: "07:30 AM");
  
  DateTime _selectedDate = DateTime.now();
  String _selectedRole = "صباحي";
  String _currentTime = "";
  List<dynamic> _dailyDistributions = [];
  bool _isLoading = true;
  bool _isAiProcessing = false;

  @override
  void initState() {
    super.initState();
    _updateClock();
    _loadAllData();
  }

  void _updateClock() {
    setState(() {
      _currentTime = DateFormat('hh:mm:ss a').format(DateTime.now());
    });
    Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _currentTime = DateFormat('hh:mm:ss a').format(DateTime.now());
        });
      }
    });
  }

  Future<void> _loadAllData() async {
    setState(() => _isLoading = true);
    try {
      final dateStr = _selectedDate.toIso8601String().split('T')[0];
      final response = await _supabaseService.client
          .from(AppConstants.tableAttendance)
          .select('*, employees(*), sites(*)')
          .eq('date', dateStr)
          .eq('shift_type', _selectedRole);
      
      setState(() {
        _dailyDistributions = response as List;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error loading distribution: $e");
      setState(() => _isLoading = false);
    }
  }

  Future<void> _runAiDistribution() async {
    setState(() => _isAiProcessing = true);
    try {
      final ai = AiEngine();
      await ai.autoDistribute(date: _selectedDate, shiftType: _selectedRole);
      await _loadAllData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم التوزيع الذكي بنجاح بنظام الذكاء الاصطناعي'), backgroundColor: AppTheme.primaryGreen)
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في التوزيع الذكي: $e'), backgroundColor: AppTheme.errorRed)
        );
      }
    } finally {
      if (mounted) setState(() => _isAiProcessing = false);
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2023),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
      _loadAllData();
    }
  }

  Future<void> _selectStartTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 7, minute: 30),
    );
    if (picked != null) {
      if (mounted) {
        setState(() {
          _departureTimeController.text = picked.format(context);
        });
      }
    }
  }

  Future<void> _exportToPdf() async {
    setState(() => _isLoading = true);
    try {
      final db = DatabaseService();
      final dateStr = _selectedDate.toIso8601String().split('T')[0];
      
      // Fetch vacations with employee data
      final vacations = await db.fetchVacationsForDate(dateStr);
      final sites = context.read<SiteProvider>().sites;

      await ReportService.generateDailyReport(
        date: _selectedDate,
        shift: _selectedRole,
        preparedBy: _preparedByController.text.isEmpty ? "غير محدد" : _preparedByController.text,
        departureTime: _departureTimeController.text,
        sites: sites,
        distributions: _dailyDistributions,
        vacations: vacations,
      );
    } catch (e) {
      debugPrint("Error exporting PDF: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في استخراج PDF: $e'), backgroundColor: AppTheme.errorRed),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sites = context.watch<SiteProvider>().sites;

    return Scaffold(
      appBar: AppBar(
        title: Text('لوحة التحكم اليومية', style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf, color: AppTheme.gold),
            tooltip: 'تصدير PDF',
            onPressed: _exportToPdf,
          ),
          IconButton(
            icon: const Icon(Icons.calendar_month, color: AppTheme.gold),
            onPressed: _selectDate,
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: AppTheme.gold),
            onPressed: _loadAllData,
          ),
        ],
      ),
      drawer: _buildMainDrawer(context),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isAiProcessing ? null : _runAiDistribution,
        backgroundColor: AppTheme.primaryGreen,
        icon: _isAiProcessing 
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : const Icon(Icons.auto_awesome, color: AppTheme.gold),
        label: Text('توزيع AI شامل', style: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: Colors.white)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeaderInfo(theme),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : sites.isEmpty
                      ? const Center(child: Text('لا توجد مواقع مسجلة'))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          itemCount: sites.length,
                          itemBuilder: (context, i) => _buildSiteCard(sites[i], theme),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderInfo(ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(bottom: BorderSide(color: Colors.grey.withOpacity(0.2))),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
        ]
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _preparedByController,
            style: GoogleFonts.cairo(fontSize: 14),
            decoration: InputDecoration(
              labelText: 'المسؤول الفني',
              labelStyle: GoogleFonts.cairo(),
              prefixIcon: const Icon(Icons.person_pin_rounded, size: 20, color: AppTheme.primaryGreen),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<String>(
                  value: _selectedRole,
                  isExpanded: true,
                  style: GoogleFonts.cairo(fontSize: 14, color: Colors.black),
                  decoration: InputDecoration(
                    labelText: 'الوردية',
                    labelStyle: GoogleFonts.cairo(),
                    prefixIcon: const Icon(Icons.wb_sunny_outlined, size: 20, color: AppTheme.primaryGreen),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                  items: ["صباحي", "مسائي"]
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (val) {
                    setState(() => _selectedRole = val!);
                    _loadAllData();
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: TextFormField(
                  controller: _departureTimeController,
                  readOnly: true,
                  onTap: () => _selectStartTime(context),
                  style: GoogleFonts.cairo(fontSize: 14),
                  decoration: InputDecoration(
                    labelText: 'وقت الدوام',
                    labelStyle: GoogleFonts.cairo(),
                    prefixIcon: const Icon(Icons.access_time_rounded, size: 20, color: AppTheme.primaryGreen),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF003300), Color(0xFF1B5E20)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTheme.gold.withOpacity(0.3), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                )
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.watch_later_rounded, color: AppTheme.gold, size: 22),
                    const SizedBox(width: 12),
                    Text(
                      'الوقت الآن',
                      style: GoogleFonts.cairo(
                        color: AppTheme.gold,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                Text(
                  _currentTime,
                  style: GoogleFonts.orbitron(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSiteCard(ProjectSite site, ThemeData theme) {
    final siteDist = _dailyDistributions.where((d) => d['site_id'] == site.id).toList();
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                const Icon(Icons.location_on, color: AppTheme.gold),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    site.siteName,
                    style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: AppTheme.gold, borderRadius: BorderRadius.circular(12)),
                  child: Text(
                    '${siteDist.length} فنيين',
                    style: const TextStyle(color: AppTheme.primaryGreen, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          ...siteDist.map((d) {
            final empJson = d['employees'];
            if (empJson == null) return const SizedBox.shrink();
            final emp = Employee.fromJson(empJson);
            return ListTile(
              dense: true,
              leading: CircleAvatar(
                radius: 16,
                backgroundColor: AppTheme.primaryGreen.withOpacity(0.1),
                child: const Icon(Icons.person, color: AppTheme.primaryGreen, size: 18),
              ),
              title: Text(emp.name, style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w500)),
              trailing: IconButton(
                icon: const Icon(Icons.remove_circle_outline, color: AppTheme.errorRed, size: 20),
                onPressed: () async {
                  await _supabaseService.delete(AppConstants.tableAttendance, d['id']);
                  _loadAllData();
                },
              ),
            );
          }),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton.icon(
                  onPressed: () => _showSmartAssignDialog(site),
                  icon: const Icon(Icons.auto_awesome, size: 18, color: AppTheme.primaryGreen),
                  label: Text('ترشيح ذكي', style: GoogleFonts.cairo(color: AppTheme.primaryGreen, fontSize: 13)),
                ),
                const SizedBox(height: 20, child: VerticalDivider()),
                TextButton.icon(
                  onPressed: () => _showManualAssignDialog(site),
                  icon: const Icon(Icons.add_circle_outline, size: 18, color: AppTheme.textGrey),
                  label: Text('إضافة يدوي', style: GoogleFonts.cairo(color: AppTheme.textGrey, fontSize: 13)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showSmartAssignDialog(ProjectSite site) async {
    final qualified = await _supabaseService.getQualifiedEmployees(site.id!);
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final theme = Theme.of(context);
        return Container(
          height: MediaQuery.of(context).size.height * 0.75,
          decoration: BoxDecoration(color: theme.colorScheme.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(35))),
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Text('ترشيحات الكوادر لـ ${site.siteName}', style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              Expanded(
                child: ListView.builder(
                  itemCount: qualified.length,
                  itemBuilder: (context, i) {
                    final emp = qualified[i]['employee'] as Employee;
                    final score = qualified[i]['match_score'] as double;
                    return ListTile(
                      title: Text(emp.name, style: GoogleFonts.cairo()),
                      subtitle: Text('مطابقة: ${(score).toStringAsFixed(1)}/10', style: GoogleFonts.cairo(fontSize: 12)),
                      trailing: const Icon(Icons.add_circle, color: AppTheme.primaryGreen),
                      onTap: () async {
                        await _supabaseService.client.from(AppConstants.tableAttendance).insert({
                          'employee_id': emp.id,
                          'site_id': site.id,
                          'date': _selectedDate.toIso8601String().split('T')[0],
                          'shift_type': _selectedRole,
                          'status': 'Working'
                        });
                        if (context.mounted) Navigator.pop(context);
                        _loadAllData();
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      }
    );
  }

  void _showManualAssignDialog(ProjectSite site) async {
    final employees = await _supabaseService.fetchAll(AppConstants.tableEmployees, orderColumn: 'name', ascending: true);
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final theme = Theme.of(context);
        return Container(
          height: MediaQuery.of(context).size.height * 0.75,
          decoration: BoxDecoration(color: theme.colorScheme.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(35))),
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Text('إضافة فني يدوياً - ${site.siteName}', style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              Expanded(
                child: ListView.builder(
                  itemCount: employees.length,
                  itemBuilder: (context, i) {
                    final empData = employees[i];
                    return ListTile(
                      title: Text(empData['name'], style: GoogleFonts.cairo()),
                      subtitle: Text(empData['job_title'] ?? '', style: GoogleFonts.cairo(fontSize: 12)),
                      trailing: const Icon(Icons.add, color: AppTheme.primaryGreen),
                      onTap: () async {
                        await _supabaseService.client.from(AppConstants.tableAttendance).insert({
                          'employee_id': empData['id'],
                          'site_id': site.id,
                          'date': _selectedDate.toIso8601String().split('T')[0],
                          'shift_type': _selectedRole,
                          'status': 'Working'
                        });
                        if (context.mounted) Navigator.pop(context);
                        _loadAllData();
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      }
    );
  }

  Widget _buildMainDrawer(BuildContext context) {
    final theme = Theme.of(context);
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: AppTheme.primaryGreen),
            child: Center(
              child: Text(
                'Concrete Petra',
                style: GoogleFonts.cairo(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          _buildDrawerItem(Icons.dashboard, 'لوحة التحكم اليومية', () => Navigator.pop(context), true),
          _buildDrawerItem(Icons.people, 'إدارة الكوادر البشرية', () => Navigator.push(context, MaterialPageRoute(builder: (context) => const EmployeesScreen())), false),
          _buildDrawerItem(Icons.location_on, 'المشاريع والمواقع', () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SitesScreen())), false),
          _buildDrawerItem(Icons.handyman, 'أسطول المعدات', () => Navigator.push(context, MaterialPageRoute(builder: (context) => const EquipmentScreen())), false),
          _buildDrawerItem(Icons.settings, 'الإعدادات المتقدمة', () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ServicesScreen())), false),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, VoidCallback onTap, bool isSelected) {
    return ListTile(
      leading: Icon(icon, color: isSelected ? AppTheme.gold : AppTheme.primaryGreen),
      title: Text(title, style: GoogleFonts.cairo(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      onTap: onTap,
      selected: isSelected,
    );
  }
}
