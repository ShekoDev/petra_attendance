import 'package:flutter/material.dart';
import '../../services/database_service.dart';
import '../../models/service_model.dart';
import '../../core/theme/app_theme.dart';
import '../employees/employees_screen.dart';
import '../sites/sites_screen.dart';
import '../home/attendance_screen.dart';
import '../equipment/equipment_screen.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  final DatabaseService _dbService = DatabaseService();

  void _showServiceDialog({ServiceModel? service}) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => ServiceFormDialog(
        service: service,
        onSave: () {
          if (mounted) setState(() {});
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color brandColor = AppTheme.brandColor;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        appBar: AppBar(
          title: const Text('الخدمات'),
          bottom: TabBar(
            indicatorColor: Colors.white,
            indicatorWeight: 4,
            indicatorSize: TabBarIndicatorSize.label,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
            unselectedLabelColor: Colors.white60,
            tabs: [_buildTab('COR / CUT / SCAN'), _buildTab('REPAIR')],
          ),
        ),
        drawer: _buildMainDrawer(context, brandColor),
        body: TabBarView(
          children: [
            _buildServiceList('COR CUT SCAN', brandColor),
            _buildServiceList('REPAIR', brandColor),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showServiceDialog(),
          label: const Text('إضافة خدمة'),
          icon: const Icon(Icons.add_rounded),
          backgroundColor: brandColor,
        ),
      ),
    );
  }

  Widget _buildTab(String label) {
    return Tab(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Text(label),
      ),
    );
  }

  Widget _buildServiceList(String category, Color brandColor) {
    return FutureBuilder<List<ServiceModel>>(
      future: _dbService.fetchServices(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final allServices = snapshot.data ?? [];
        final filteredServices = allServices
            .where((s) => s.category == category)
            .toList();

        if (filteredServices.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.search_off_rounded,
                  size: 64,
                  color: Colors.grey[300],
                ),
                const SizedBox(height: 16),
                Text(
                  'لا توجد خدمات في تصنيف $category',
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: filteredServices.length,
          itemBuilder: (context, index) {
            final service = filteredServices[index];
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
                  vertical: 12,
                ),
                leading: CircleAvatar(
                  backgroundColor: brandColor.withValues(alpha: 0.1),
                  child: Icon(
                    category == 'REPAIR'
                        ? Icons.handyman_rounded
                        : Icons.precision_manufacturing_rounded,
                    color: brandColor,
                    size: 20,
                  ),
                ),
                title: Text(
                  service.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    service.description,
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                trailing: IconButton(
                  icon: Icon(Icons.edit_note_rounded, color: brandColor),
                  onPressed: () => _showServiceDialog(service: service),
                ),
              ),
            );
          },
        );
      },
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
            false,
            () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const EquipmentScreen()),
            ),
            brandColor,
          ),
          _buildDrawerItem(
            Icons.settings_suggest_rounded,
            'الخدمات',
            true,
            () => Navigator.pop(context),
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

class ServiceFormDialog extends StatefulWidget {
  final ServiceModel? service;
  final VoidCallback onSave;

  const ServiceFormDialog({super.key, this.service, required this.onSave});

  @override
  State<ServiceFormDialog> createState() => _ServiceFormDialogState();
}

class _ServiceFormDialogState extends State<ServiceFormDialog> {
  final DatabaseService _dbService = DatabaseService();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  String _selectedCategory = 'COR CUT SCAN';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.service != null) {
      _nameController.text = widget.service!.name;
      _descController.text = widget.service!.description;
      _selectedCategory = widget.service!.category;
    }
  }

  Future<void> _handleSave() async {
    if (_nameController.text.trim().isEmpty) return;
    setState(() => _isLoading = true);
    try {
      final service = ServiceModel(
        id: widget.service?.id,
        name: _nameController.text.trim(),
        description: _descController.text.trim(),
        category: _selectedCategory,
      );
      if (widget.service == null) {
        await _dbService.addService(service);
      } else {
        await _dbService.updateService(service);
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
      title: Text(widget.service == null ? 'إضافة خدمة جديدة' : 'تعديل الخدمة'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'اسم الخدمة'),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: const InputDecoration(labelText: 'التصنيف'),
              items: ['COR CUT SCAN', 'REPAIR']
                  .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                  .toList(),
              onChanged: (val) => setState(() => _selectedCategory = val!),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descController,
              decoration: const InputDecoration(labelText: 'الوصف'),
              maxLines: 3,
            ),
          ],
        ),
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
