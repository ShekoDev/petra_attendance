import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/service_skill_model.dart';
import '../../services/database_service.dart';
import 'services_form.dart';
import 'skill_chip_widget.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  final DatabaseService _dbService = DatabaseService();
  List<ServiceSkill> _allServices = [];
  String _selectedCategory = 'الكل';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final services = await _dbService.fetchServiceSkills();
      setState(() {
        _allServices = services;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في تحميل البيانات: $e')),
        );
      }
    }
  }

  List<String> get _categories {
    final cats = _allServices.map((e) => e.category).toSet().toList();
    return ['الكل', ...cats];
  }

  List<ServiceSkill> get _filteredServices {
    if (_selectedCategory == 'الكل') return _allServices;
    return _allServices.where((s) => s.category == _selectedCategory).toList();
  }

  void _showForm([ServiceSkill? service]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => ServiceForm(
        initialService: service,
        onSave: (savedService) async {
          Navigator.pop(context);
          try {
            if (savedService.id == null) {
              await _dbService.addServiceSkill(savedService);
            } else {
              await _dbService.updateServiceSkill(savedService);
            }
            _loadData();
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('فشل الحفظ: $e')),
              );
            }
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('إدارة الخدمات والمهارات'),
          actions: [
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () => _showForm(),
            ),
          ],
        ),
        body: Column(
          children: [
            // Filter Chips
            if (_allServices.isNotEmpty)
              Container(
                height: 60,
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    return SkillChipWidget(
                      label: cat,
                      isSelected: _selectedCategory == cat,
                      onSelected: () => setState(() => _selectedCategory = cat),
                    );
                  },
                ),
              ),
            
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _filteredServices.isEmpty
                      ? const Center(
                          child: Text(
                            'لا توجد خدمات حالياً.\nاضغط على + لإضافة أول خدمة.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontFamily: 'Amiri', fontSize: 18),
                          ),
                        )
                      : ListView.builder(
                          itemCount: _filteredServices.length,
                          itemBuilder: (context, index) {
                            final item = _filteredServices[index];
                            return Card(
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: AppTheme.primaryGreen.withOpacity(0.1),
                                  child: const Icon(Icons.build, color: AppTheme.primaryGreen),
                                ),
                                title: Text(item.name),
                                subtitle: Text('${item.category} • ${item.skillLevelRequired}'),
                                trailing: IconButton(
                                  icon: const Icon(Icons.edit, color: AppTheme.accentGold),
                                  onPressed: () => _showForm(item),
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
