import 'package:flutter/material.dart';
import '../models/attendance.dart';
import '../core/services/supabase_service.dart';
import '../core/constants/app_constants.dart';

class AttendanceProvider with ChangeNotifier {
  final SupabaseService _db = SupabaseService();
  List<AttendanceRecord> _records = [];
  bool _isLoading = false;

  List<AttendanceRecord> get records => _records;
  bool get isLoading => _isLoading;

  Future<void> loadAttendance(String date, String shift) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _db.client
          .from(AppConstants.tableAttendance)
          .select()
          .eq('date', date)
          .eq('shift_type', shift);
      _records = (response as List).map((e) => AttendanceRecord.fromJson(e)).toList();
    } catch (e) {
      debugPrint('Error loading attendance: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveAttendance(List<AttendanceRecord> records) async {
    final data = records.map((r) => r.toJson()).toList();
    await _db.client.from(AppConstants.tableAttendance).upsert(data);
    notifyListeners();
  }
}
