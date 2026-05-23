import 'package:flutter/material.dart';
import '../models/service_skill_model.dart';
import '../services/database_service.dart';

class ServiceSkillProvider with ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();

  List<ServiceSkill> _skills = [];
  bool _isLoading = false;
  String? _error;

  List<ServiceSkill> get skills => _skills;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchSkills() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _skills = await _dbService.fetchServiceSkills();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addSkill(ServiceSkill skill) async {
    try {
      await _dbService.addServiceSkill(skill);
      await fetchSkills();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateSkill(ServiceSkill skill) async {
    try {
      await _dbService.updateServiceSkill(skill);
      await fetchSkills();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteSkill(int id) async {
    try {
      await _dbService.deleteServiceSkill(id);
      await fetchSkills();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }
}
