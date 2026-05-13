import 'package:flutter/material.dart';
import '../../services/database_service.dart';
import '../../models/employee_model.dart';
import '../../core/theme/app_theme.dart';
import 'employee_profile_screen.dart';

class EmployeesScreen extends StatefulWidget {
  const EmployeesScreen({super.key});

  @override
  State<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends State<EmployeesScreen> {
  final DatabaseService _dbService = DatabaseService();
  final _searchController = TextEditingController();
  String _searchQuery = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Petra - إدارة الموظفين'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: AppTheme.petraGold, size: 28),
            onPressed: () => _showAddEmployeeDialog(),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchHeader(),
          Expanded(child: _buildEmployeeList()),
        ],
      ),
    );
  }

  Widget _buildSearchHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppTheme.darkGreen,
      child: TextField(
        controller: _searchController,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: 'ابحث عن موظف بالاسم أو المهنة...',
          hintStyle: const TextStyle(color: Colors.white70),
          prefixIcon: const Icon(Icons.search, color: AppTheme.petraGold),
          filled: true,
          fillColor: Colors.white.withOpacity(0.1),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        ),
        onChanged: (val) => setState(() => _searchQuery = val),
      ),
    );
  }

  Widget _buildEmployeeList() {
    return FutureBuilder<List<Employee>>(
      future: _dbService.fetchEmployees(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: AppTheme.petraGold));
        }
        
        var employees = snapshot.data ?? [];
        if (_searchQuery.isNotEmpty) {
          employees = employees.where((e) => 
            e.name.toLowerCase().contains(_searchQuery.toLowerCase()) || 
            e.jobTitle.toLowerCase().contains(_searchQuery.toLowerCase())
          ).toList();
        }

        if (employees.isEmpty) return const Center(child: Text('لا يوجد موظفين حالياً'));

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: employees.length,
          itemBuilder: (context, index) {
            final emp = employees[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.darkGreen.withOpacity(0.1),
                  child: Icon(emp.isDriver ? Icons.drive_eta : Icons.person, color: AppTheme.darkGreen),
                ),
                title: Text(emp.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(emp.jobTitle),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _showAddEmployeeDialog(employee: emp),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _confirmDelete(emp),
                    ),
                  ],
                ),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => EmployeeProfileScreen(employee: emp))),
              ),
            );
          },
        );
      },
    );
  }

  void _showAddEmployeeDialog({Employee? employee}) {
    // Basic dialog for adding/editing - can be expanded
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => _EmployeeForm(employee: employee, onSave: () => setState(() {})),
    );
  }

  void _confirmDelete(Employee emp) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل أنت متأكد من حذف الموظف ${emp.name}؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          TextButton(
            onPressed: () async {
              await _dbService.deleteEmployee(emp.id!);
              Navigator.pop(context);
              setState(() {});
            }, 
            child: const Text('حذف', style: TextStyle(color: Colors.red))
          ),
        ],
      ),
    );
  }
}

class _EmployeeForm extends StatefulWidget {
  final Employee? employee;
  final VoidCallback onSave;
  const _EmployeeForm({this.employee, required this.onSave});

  @override
  State<_EmployeeForm> createState() => __EmployeeFormState();
}

class __EmployeeFormState extends State<_EmployeeForm> {
  final _nameController = TextEditingController();
  final _jobController = TextEditingController();
  bool _isDriver = false;

  @override
  void initState() {
    super.initState();
    if (widget.employee != null) {
      _nameController.text = widget.employee!.name;
      _jobController.text = widget.employee!.jobTitle;
      _isDriver = widget.employee!.isDriver;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.employee == null ? 'إضافة موظف جديد' : 'تعديل بيانات موظف', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 20),
          TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'الاسم كامل')),
          const SizedBox(height: 12),
          TextField(controller: _jobController, decoration: const InputDecoration(labelText: 'المسمى الوظيفي')),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text('هل هو سائق؟'),
            value: _isDriver, 
            onChanged: (v) => setState(() => _isDriver = v),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () async {
              final emp = Employee(
                id: widget.employee?.id,
                name: _nameController.text,
                jobTitle: _jobController.text,
                skillLevel: widget.employee?.skillLevel ?? 'عامل',
                isDriver: _isDriver,
              );
              if (widget.employee == null) {
                await DatabaseService().addEmployee(emp);
              } else {
                await DatabaseService().updateEmployee(emp);
              }
              widget.onSave();
              Navigator.pop(context);
            },
            child: const Text('حفظ البيانات'),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
