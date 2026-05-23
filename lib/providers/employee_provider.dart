import 'package:flutter/material.dart';
import '../models/employee_model.dart';
import '../core/services/supabase_service.dart';
import '../core/constants/app_constants.dart';

class EmployeeProvider with ChangeNotifier {
  final SupabaseService _db = SupabaseService();
  List<Employee> _employees = [];
  bool _isLoading = false;

  List<Employee> get employees => _employees;
  bool get isLoading => _isLoading;

  Future<void> loadEmployees() async {
    _isLoading = true;
    notifyListeners();
    try {
      final data = await _db.fetchAll(AppConstants.tableEmployees, orderColumn: 'name', ascending: true);
      _employees = data.map((e) => Employee.fromJson(e)).toList();
    } catch (e) {
      debugPrint('Error loading employees: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addEmployee(Employee employee) async {
    await _db.upsert(AppConstants.tableEmployees, employee.toJson());
    await loadEmployees();
  }

  Future<void> updateEmployee(Employee employee) async {
    if (employee.id == null) return;
    await _db.update(AppConstants.tableEmployees, employee.toJson(), employee.id);
    await loadEmployees();
  }

  Future<void> deleteEmployee(int id) async {
    await _db.delete(AppConstants.tableEmployees, id);
    await loadEmployees();
  }
}
