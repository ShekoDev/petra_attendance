import 'package:flutter/material.dart';
import '../../services/database_service.dart';
import '../../models/equipment_model.dart';
import '../../core/theme/app_theme.dart';
import '../employees/employees_screen.dart';
import '../sites/sites_screen.dart';
import '../home/attendance_screen.dart';
import '../services/services_screen.dart';

class EquipmentScreen extends StatefulWidget {
  const EquipmentScreen({super.key});

  @override
  State<EquipmentScreen> createState() => _EquipmentScreenState();
}

class _EquipmentScreenState extends State<EquipmentScreen> {
  final DatabaseService _dbService = DatabaseService();

  void _showEquipmentDialog({Equipment? equipment}) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => EquipmentFormDialog(
        equipment: equipment,
        onSave: () {
          if (mounted) setState(() {});
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color brandColor = AppTheme.brandColor;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(title: const Text('المعدات')),
      drawer: _buildMainDrawer(context, brandColor),
      body: FutureBuilder<List<Equipment>>(
        future: _dbService.fetchEquipment(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('لا توجد معدات مسجلة حالياً'));
          }

          final equipments = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: equipments.length,
            itemBuilder: (context, index) {
              final eq = equipments[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: eq.isWorking
                        ? Colors.green.withValues(alpha: 0.1)
                        : Colors.red.withValues(alpha: 0.1),
                    child: Icon(
                      Icons.settings_suggest_rounded,
                      color: eq.isWorking ? Colors.green : Colors.red,
                    ),
                  ),
                  title: Text(
                    eq.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: eq.isWorking ? Colors.green : Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        eq.isWorking ? 'جاهزة للعمل' : 'تحتاج صيانة',
                        style: TextStyle(
                          color: eq.isWorking
                              ? Colors.green[700]
                              : Colors.red[700],
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.edit_note_rounded,
                      color: brandColor,
                    ),
                    onPressed: () => _showEquipmentDialog(equipment: eq),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showEquipmentDialog(),
        label: const Text('إضافة معدة'),
        icon: const Icon(Icons.add_rounded),
      ),
    );
  }

  Widget _buildMainDrawer(BuildContext context, Color brandColor) {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: brandColor),
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 35,
                    backgroundColor: Colors.white24,
                    child: Icon(
                      Icons.business_rounded,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Petra Attendance',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          _buildDrawerItem(
            Icons.people_rounded,
            'الموظفين',
            false,
            () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const EmployeesScreen()),
            ),
            brandColor,
          ),
          _buildDrawerItem(
            Icons.location_on_rounded,
            'مواقع العمل',
            false,
            () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const SitesScreen()),
            ),
            brandColor,
          ),
          _buildDrawerItem(
            Icons.assignment_turned_in_rounded,
            'توزيع الحضور',
            false,
            () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const AttendanceScreen()),
            ),
            brandColor,
          ),
          _buildDrawerItem(
            Icons.handyman_rounded,
            'المعدات',
            true,
            () => Navigator.pop(context),
            brandColor,
          ),
          _buildDrawerItem(
            Icons.settings_suggest_rounded,
            'الخدمات',
            false,
            () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const ServicesScreen()),
            ),
            brandColor,
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(
    IconData icon,
    String title,
    bool selected,
    VoidCallback onTap,
    Color brandColor,
  ) {
    return ListTile(
      leading: Icon(icon, color: selected ? brandColor : Colors.grey[600]),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          color: selected ? brandColor : Colors.black87,
        ),
      ),
      selected: selected,
      selectedTileColor: brandColor.withValues(alpha: 0.05),
      onTap: onTap,
    );
  }
}

class EquipmentFormDialog extends StatefulWidget {
  final Equipment? equipment;
  final VoidCallback onSave;

  const EquipmentFormDialog({super.key, this.equipment, required this.onSave});

  @override
  State<EquipmentFormDialog> createState() => _EquipmentFormDialogState();
}

class _EquipmentFormDialogState extends State<EquipmentFormDialog> {
  final DatabaseService _dbService = DatabaseService();
  final _nameController = TextEditingController();
  bool _isWorking = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.equipment != null) {
      _nameController.text = widget.equipment!.name;
      _isWorking = widget.equipment!.isWorking;
    }
  }

  Future<void> _handleSave() async {
    if (_nameController.text.trim().isEmpty) return;
    setState(() => _isLoading = true);
    try {
      final eq = Equipment(
        id: widget.equipment?.id,
        name: _nameController.text.trim(),
        isWorking: _isWorking,
      );
      if (widget.equipment == null) {
        await _dbService.addEquipment(eq);
      } else {
        await _dbService.updateEquipment(eq);
      }
      if (mounted) {
        widget.onSave();
        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint('Error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.equipment == null ? 'إضافة معدة جديدة' : 'تعديل المعدة',
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'اسم المعدة'),
          ),
          const SizedBox(height: 20),
          SwitchListTile(
            title: const Text(
              'المعدة تعمل وبحالة جيدة',
              style: TextStyle(fontSize: 14),
            ),
            value: _isWorking,
            activeThumbColor: Colors.green,
            onChanged: (val) => setState(() => _isWorking = val),
            contentPadding: EdgeInsets.zero,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _handleSave,
          child: _isLoading
              ? const CircularProgressIndicator(color: Colors.white)
              : const Text('حفظ'),
        ),
      ],
    );
  }
}
