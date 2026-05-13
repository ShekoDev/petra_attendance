import 'package:flutter/material.dart';
import '../models/employee_model.dart';

class EmployeeListTile extends StatelessWidget {
  final Employee employee;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const EmployeeListTile({
    super.key,
    required this.employee,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    const Color brandColor = Color(0xFF1A3958);
    final skills = employee.skillLevel.split('، ').where((s) => s.isNotEmpty).toList();

    return Card(
      margin: const EdgeInsets.only(bottom: 12, left: 12, right: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 28,
          backgroundColor: brandColor,
          backgroundImage: employee.imageUrl != null && employee.imageUrl!.isNotEmpty 
              ? NetworkImage(employee.imageUrl!) 
              : null,
          child: employee.imageUrl == null || employee.imageUrl!.isEmpty
              ? Text(
                  employee.name.isNotEmpty ? employee.name[0] : '؟', 
                  style: const TextStyle(color: Colors.white, fontSize: 20)
                )
              : null,
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                employee.name, 
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
              ),
            ),
            if (employee.isDriver)
              const Padding(
                padding: EdgeInsets.only(right: 8.0),
                child: Icon(Icons.drive_eta, color: brandColor, size: 20),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              employee.jobTitle, 
              style: const TextStyle(fontSize: 13, color: brandColor, fontWeight: FontWeight.w600)
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: skills.map((skill) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: brandColor.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: brandColor.withValues(alpha: 0.3)),
                ),
                child: Text(
                  skill, 
                  style: const TextStyle(color: brandColor, fontWeight: FontWeight.bold, fontSize: 11)
                ),
              )).toList(),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (employee.hasSafetyCourse) 
              const Icon(Icons.verified_user, color: Colors.green, size: 20),
            if (onEdit != null)
              IconButton(
                icon: const Icon(Icons.edit, color: brandColor, size: 22),
                onPressed: onEdit,
              ),
            if (onDelete != null)
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red, size: 22),
                onPressed: onDelete,
              ),
          ],
        ),
      ),
    );
  }
}
