import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/services/supabase_service.dart';
import '../../services/database_service.dart';
import '../../models/employee_model.dart';
import '../../models/service_model.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import 'employee_profile_screen.dart';

/// This file manages the employee administration interface.
/// 
/// It includes the [EmployeesScreen] for listing and searching employees,
/// and the [_EmployeeForm] for adding or editing employee details, 
/// including profile images and technical skill ratings.

class EmployeesScreen extends StatefulWidget {
  const EmployeesScreen({super.key});

  @override
  State<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends State<EmployeesScreen> {
  final SupabaseService _dbService = SupabaseService();
  String _query = "";

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.employeesTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add), 
            onPressed: () => _showForm(),
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: AppStrings.searchHint, 
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _dbService.fetchAll(AppConstants.tableEmployees),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                var emps = (snapshot.data ?? []).map((e) => Employee.fromJson(e)).toList();
                if (_query.isNotEmpty) {
                  emps = emps.where((e) => e.name.contains(_query)).toList();
                }
                return ListView.separated(
                  itemCount: emps.length,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) => ListTile(
                    leading: GestureDetector(
                      onTap: () => Navigator.push(
                        context, 
                        MaterialPageRoute(builder: (context) => EmployeeProfileScreen(employee: emps[i]))
                      ),
                      child: CircleAvatar(
                        backgroundColor: theme.colorScheme.surfaceContainerHighest,
                        backgroundImage: emps[i].imageUrl != null ? NetworkImage(emps[i].imageUrl!) : null,
                        child: emps[i].imageUrl == null ? Icon(Icons.person, color: theme.colorScheme.primary) : null,
                      ),
                    ),
                    title: Text(emps[i].name),
                    subtitle: Text(emps[i].jobTitle),
                    trailing: IconButton(
                      icon: Icon(Icons.edit, color: theme.colorScheme.secondary), 
                      onPressed: () => _showForm(employee: emps[i]),
                    ),
                    onTap: () => Navigator.push(
                      context, 
                      MaterialPageRoute(builder: (context) => EmployeeProfileScreen(employee: emps[i]))
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showForm({Employee? employee}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _EmployeeForm(employee: employee, onSave: () => setState(() {})),
    );
  }
}

class _EmployeeForm extends StatefulWidget {
  final Employee? employee;
  final VoidCallback onSave;
  const _EmployeeForm({this.employee, required this.onSave});

  @override
  State<_EmployeeForm> createState() => _EmployeeFormState();
}

class _EmployeeFormState extends State<_EmployeeForm> {
  final _nameController = TextEditingController();
  final _jobController = TextEditingController();
  final DatabaseService _dbService = DatabaseService();
  Map<String, int> _skills = {};
  List<ServiceModel> _availableServices = [];
  bool _isLoading = false;
  XFile? _imageFile;
  String? _currentImageUrl;

  @override
  void initState() {
    super.initState();
    _currentImageUrl = widget.employee?.imageUrl;
    if (widget.employee != null) {
      _nameController.text = widget.employee!.name;
      _jobController.text = widget.employee!.jobTitle;
    }
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final allServices = await _dbService.fetchServices();
      _availableServices = allServices.where((s) => s.category == 'WORKER_SKILL').toList();
      
      Map<String, int> initialSkills = {for (var s in _availableServices) s.name: 0};
      
      if (widget.employee != null) {
        final skillsData = await SupabaseService().getEmployeeSkills(widget.employee!.id!);
        for (var s in skillsData) {
          if (initialSkills.containsKey(s['skill_name'])) {
            initialSkills[s['skill_name']] = s['rating'] as int;
          }
        }
      }
      
      setState(() {
        _skills = initialSkills;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("${AppStrings.errorLoadingForm}: $e");
      setState(() => _isLoading = false);
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 50);
    if (image != null) {
      setState(() => _imageFile = image);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface, 
        borderRadius: const BorderRadius.vertical(top: Radius.circular(35))
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(AppStrings.employeeDetails, style: theme.textTheme.titleLarge),
                IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
              ],
            ),
            const SizedBox(height: 20),
            Center(
              child: GestureDetector(
                onTap: _pickImage,
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  backgroundImage: _imageFile != null 
                    ? FileImage(File(_imageFile!.path)) 
                    : (_currentImageUrl != null ? NetworkImage(_currentImageUrl!) : null) as ImageProvider?,
                  child: (_imageFile == null && _currentImageUrl == null) 
                    ? Icon(Icons.camera_alt, size: 40, color: theme.colorScheme.primary.withOpacity(0.5)) 
                    : null,
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: AppStrings.labelName)),
            const SizedBox(height: 12),
            TextField(controller: _jobController, decoration: const InputDecoration(labelText: AppStrings.labelJobTitle)),
            const SizedBox(height: 24),
            Text(AppStrings.technicalRating, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary)),
            const SizedBox(height: 10),
            if (_isLoading) const Center(child: CircularProgressIndicator())
            else ..._skills.keys.map((c) => Row(
              children: [
                Expanded(flex: 3, child: Text(c, style: theme.textTheme.bodyMedium)),
                Expanded(
                  flex: 5,
                  child: Slider(
                    value: _skills[c]!.toDouble(),
                    min: 0, max: 10, divisions: 10,
                    label: _skills[c].toString(),
                    activeColor: theme.colorScheme.secondary,
                    onChanged: (v) => setState(() => _skills[c] = v.toInt()),
                  ),
                ),
                Text(_skills[c].toString(), style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
              ],
            )),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _isLoading ? null : () async {
                  setState(() => _isLoading = true);
                  
                  String? uploadedUrl = _currentImageUrl;
                  if (_imageFile != null) {
                    final bytes = await _imageFile!.readAsBytes();
                    final fileName = 'emp_${DateTime.now().millisecondsSinceEpoch}.jpg';
                    uploadedUrl = await _dbService.uploadEmployeeImage(bytes, fileName);
                  }

                  final emp = Employee(
                    id: widget.employee?.id,
                    name: _nameController.text,
                    jobTitle: _jobController.text,
                    skillLevel: AppStrings.notAvailable,
                    imageUrl: uploadedUrl,
                    isActive: widget.employee?.isActive ?? true,
                    isDriver: widget.employee?.isDriver ?? false,
                    hasSafetyCourse: widget.employee?.hasSafetyCourse ?? false,
                  );

                  int empId;
                  if (widget.employee == null) {
                    final res = await SupabaseService().client.from(AppConstants.tableEmployees).insert(emp.toJson()).select('id').single();
                    empId = res['id'];
                  } else {
                    await _dbService.updateEmployee(emp);
                    empId = widget.employee!.id!;
                  }
                  
                  final skillsList = _skills.entries.map((e) => {'skill_name': e.key, 'rating': e.value}).toList();
                  await SupabaseService().saveEmployeeSkills(empId, skillsList);
                  
                  if (!context.mounted) return;
                  widget.onSave();
                  Navigator.pop(context);
                },
                child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text(AppStrings.saveButton),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
