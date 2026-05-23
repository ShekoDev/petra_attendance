class AttendanceRecord {
  final int? id;
  final int employeeId;
  final int siteId;
  final String date;
  final String shiftType;
  final String status;
  final String? notes;

  AttendanceRecord({
    this.id,
    required this.employeeId,
    required this.siteId,
    required this.date,
    required this.shiftType,
    required this.status,
    this.notes,
  });

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      id: json['id'] as int?,
      employeeId: json['employee_id'] as int,
      siteId: json['site_id'] as int,
      date: json['date'] ?? '',
      shiftType: json['shift_type'] ?? 'Day',
      status: json['status'] ?? 'Working',
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'employee_id': employeeId,
      'site_id': siteId,
      'date': date,
      'shift_type': shiftType,
      'status': status,
      'notes': notes,
    };
  }
}
